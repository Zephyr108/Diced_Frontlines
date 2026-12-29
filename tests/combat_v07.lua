package.path="./?.lua;"..package.path
local B=require("game.core.battle")
local R=require("game.core.run")
local C=require("game.data.content")
local EC=require("game.data.enemy_combat")
local A=require("game.data.actions")
local U=require("game.core.util")
local Replay=require("game.core.replay")
local Save=require("game.core.save")
local Codec=require("game.core.codec")
local count=0
local function check(x,msg) assert(x,msg or "v07 assertion");count=count+1 end
local function fresh(id,kind,chapter,seed)
 local profile=R.profile();profile.flags.chapter=true;profile.flags.elite=true;profile.flags.campaign=true
 local r=R.new(id or "warrior","campaign",profile,seed or 99);r.chapter=chapter or 1
 R.startBattle(r,kind or "battle",profile);return r,profile
end
local dice,types={},0
for id,d in pairs(EC.types) do check(not dice[d.die],"distinct enemy die");dice[d.die]=true;types=types+1;check(d.en and d.pl and d.desc and d.descPL) end
check(types==16)
-- Exhaustively check each enemy face and range, statuses, support and card triggers.
for ch=1,3 do
 for _,kind in ipairs({"battle","multi","elite","boss","final"}) do
  for seed=1,8 do
   local r=fresh("warrior",kind,ch,seed);local b=r.battle;local rng=r.rng
   for _,e in ipairs(b.enemies) do
    check(e.die==EC.types[e.id].die and e.force>=1)
    for _,intent in ipairs({"attack","heavy","special","heal","guard","buff","charge"}) do
     e.intentKind=intent;e.intent=12;e.intentAmount=4
     local lo,hi=B.enemyRange(e)
     for v=1,e.die do
      local p=B.enemyPlan(e,v)
      check(p.special==(v==e.die) and p.weak==(v==1))
      local val=(intent=="attack" or intent=="heavy" or intent=="special") and p.damage or p.amount
      check(val>=lo and val<=hi,"range inaccurate "..e.id..":"..intent..":"..v)
      for _,card in ipairs(p.cards) do check(EC.cardActive(EC.cards[card],e.die,v)) end
     end
    end
   end
   check(r.rng==rng,"pure preview cannot advance RNG")
  end
 end
end
-- Explicit deterministic forced rolls for unit tests; real runs use serialized RNG.
local function force(f,fn)
 local old=U.random;local rolls=0
 U.random=function(n) rolls=rolls+1;return f(n) end
 local ok,a,b=pcall(fn);U.random=old;if not ok then error(a) end;return a,b,rolls
end
local function prepare(r,action,face)
 local b,p=r.battle,r.player
 b.selected=action;b.phase="rolled";b.roll={attack=face,defense=0,target=b.target,action=action}
end
-- All classes get a different action family, and a real high-roll reaction.
for _,d in ipairs(C.classes) do
 local r=fresh(d.id);local b,p=r.battle,r.player;local e=b.enemies[1]
 local actions=A.list(p);check(actions[1].family=="attack" and actions[2].family=="defend" and actions[3].family=="break")
 e.hp=999;e.maxhp=999;e.intentKind="attack";e.intent=20;e.stagger=0
 local low,hi=B.actionRange(b,p,actions[2].id,1);check(low.guard<=hi.guard)
 local plan=B.plan(p,{attack=p.die,defense=0,target=1,action=actions[2].id},e,b)
 check(plan.perfect and plan.special)
 prepare(r,actions[2].id,p.die);p.hp=p.maxhp
 local result,rep,n=force(function(die)return math.ceil(die/2)end,function() return B.commit(b,p,true) end)
 check(rep and rep.player and #rep.events==1 and rep.events[1].reaction==p.class)
 check(n==1,"one enemy roll per action, no pre-roll")
 check(rep.events[1].before.hp==rep.player.hp)
 check(rep.events[1].after.hp==p.hp)
 check(rep.events[1].roll==math.ceil(e.die/2))
 if d.id=="rogue" then check(rep.events[1].damage==0 and rep.events[1].evaded>0) end
 check(Replay.duration(rep)>Replay.playerDuration)
end
-- Broken foe never rolls; exposure boosts next hit and ignores armor.
local r=fresh();local b,p=r.battle,r.player;local e=b.enemies[1]
e.hp=999;e.maxhp=999;e.intent=30;e.intentKind="attack";e.stagger=95;e.armor=8
prepare(r,"cleave",6)
local res,rep,rolls=force(function(d)return d end,function()return B.commit(b,p,true)end)
check(res=="next" and rep.events[1].skip=="broken" and not rep.events[1].roll and rolls==0)
check(e.exposed and not e.broken and p.hp==p.maxhp)
local plan=B.plan(p,{attack=6,defense=0,target=1,action="slash"},e,b)
check(B.damageAgainst(plan,e)==plan.damage+plan.pierce)
-- Killed foes cannot roll.
p.atk=999;prepare(r,"slash",12)
res,rep,rolls=force(function(d)return d end,function()return B.commit(b,p,true)end)
check(res=="won" and #rep.events==0 and rolls==0)
-- Multi enemy rolls happen sequentially: snapshots cannot contain future damage.
r=fresh("warrior","multi",1,101);b=r.battle;p=r.player
for _,f in ipairs(b.enemies) do f.hp=999;f.maxhp=999;f.intentKind="attack";f.intent=5 end
prepare(r,"slash",1)
res,rep,rolls=force(function(d)return d end,function()return B.commit(b,p,true)end)
check(#rep.events==#b.enemies and rolls==#b.enemies)
for i,event in ipairs(rep.events) do
 check(event.i==i and event.roll==event.die and event.special)
 if i>1 then check(event.before.hp==rep.events[i-1].after.hp) end
end
-- Momentum rewards different families, not repeating buttons.
r=fresh();b=r.battle;p=r.player;e=b.enemies[1];e.hp=999;e.maxhp=999
local function turn(id)
 e.intentKind="wait";e.intent=0;prepare(r,id,6);return B.commit(b,p)
end
check(turn("slash")=="next" and b.momentum==0)
check(turn("brace")=="next" and b.momentum==1)
check(turn("cleave")=="next" and b.momentum==2)
b.energy=0;check(turn("slash")=="next" and b.momentum==0 and b.energy==3)
check(turn("slash")=="next" and b.momentum==0)
-- Force support action, previewed ally target and active elite card.
r=fresh("warrior","multi");b=r.battle;p=r.player
local f1,f2=b.enemies[1],b.enemies[2];f1.hp=999;f1.maxhp=999;f2.maxhp=999;f2.hp=100
f1.intentKind="heal";f1.intentTarget=2;f1.intentAmount=5;f2.intentKind="wait"
prepare(r,"brace",2)
res,rep=force(function(d)return math.ceil(d/2)end,function()return B.commit(b,p,true)end)
check(rep.events[1].target==2 and rep.events[1].heal>0 and f2.hp>100)
r=fresh("warrior","elite");b=r.battle;p=r.player;e=b.enemies[1]
e.hp=999;e.maxhp=999;e.intentKind="attack";e.intent=10;prepare(r,"brace",3)
res,rep=force(function(d)return 1 end,function()return B.commit(b,p,true)end)
check(#rep.events[1].cards>0 and rep.events[1].weak)
-- Serializable state, deterministic after reload, replay isn't in save.
r,profile=fresh("warrior","multi",2,1234);b=r.battle;p=r.player
check(B.selectAction(b,p,"cleave"));check(R.beginRoll(r));local clone=Codec.decode(Codec.encode(r))
local prof=Codec.decode(Codec.encode(profile));local ok,rep1=R.commit(r,profile,true);local ok2,rep2=R.commit(clone,prof,true)
check(ok and ok2 and r.rng==clone.rng and r.player.hp==clone.player.hp and #rep1.events==#rep2.events)
for i,event in ipairs(rep1.events) do check(event.roll==rep2.events[i].roll and event.damage==rep2.events[i].damage) end
check(Save.valid({version=9,profile=profile,run=r,settings={lang="en",fullscreen=false,skin="default",speed=1,sound=true}}))
print("Enemy dice, action ranges, stagger, reactions, momentum, support, replay & save: "..count.." checks")
