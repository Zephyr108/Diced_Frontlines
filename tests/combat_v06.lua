package.path="./?.lua;"..package.path
local B=require("game.core.battle")
local R=require("game.core.run")
local A=require("game.data.actions")
local S=require("game.core.status")
local C=require("game.data.content")
local Save=require("game.core.save")
local Codec=require("game.core.codec")
local U=require("game.core.util")
local n=0
local function check(x,msg) assert(x,msg or ("combat check failed at "..debug.getinfo(2,"l").currentline));n=n+1 end
local function fresh(id,kind)
 local p=R.profile();p.flags.chapter=true;p.flags.elite=true;p.flags.campaign=true
 local r=R.new(id,"campaign",p,12345);R.startBattle(r,kind or "battle",p)
 return r,p
end
for _,c in ipairs(C.classes) do
 local r=fresh(c.id);local b,p=r.battle,r.player
 local options=A.list(p);check(#options==5)
 check(not B.roll(b,p),"roll without action")
 for _,a in ipairs(options) do
   for v=1,p.die do
     local plan=B.plan(p,{attack=v,defense=0,target=1,action=a.id},b.enemies[1],b)
     check(plan.special==(v==p.die),"max must trigger for every action")
     check(plan.damage>=0 and plan.guard>=0)
   end
 end
 local e=b.enemies[1];e.hp=999;e.maxhp=999;e.intent=0;e.intentKind="charge";e.intentAmount=25
 check(not B.canAction(b,p,options[5].id),"not enough energy")
 local skill=options[4]
 b.energy=skill.cost;check(B.selectAction(b,p,skill.id));check(B.roll(b,p))
 check(not B.selectAction(b,p,options[1].id),"cannot change after roll");check(not B.selectTarget(b,1))
 b.roll.attack=1
 check(B.commit(b,p)=="next");check(b.energy<=1 and (b.cooldowns[skill.id] or 0)==skill.cd)
 check(not e.charging and not B.canAction(b,p,skill.id),"charge must be interrupted")
 for i=1,math.max(2,skill.cd) do
   e.intent=0;e.intentKind="wait";check(B.selectAction(b,p,options[1].id));check(B.roll(b,p));check(B.commit(b,p)=="next")
 end
 check((b.cooldowns[skill.id] or 0)==0 and b.energy>=2,"cooldown and energy recover")
end
local r,profile=fresh("warrior");local b,p=r.battle,r.player;local e=b.enemies[1]
e.hp=999;e.maxhp=999;e.intentKind="attack";e.intent=20
local base=B.enemyPlan(e,math.ceil(e.die/2)).damage
S.apply(e,"weakness",1);check(B.intent(e)==math.floor(base*.7))
S.apply(e,"freeze",1);check(B.intent(e)==math.floor(math.floor(base*.7)*.5))
S.apply(e,"stun",1);check(B.intent(e)==0)
S.finishAction(e);check(not e.status.stun and not e.status.freeze and e.status.weakness)
S.finishAction(e);check(not e.status.weakness)
local plain=B.plan(p,{attack=6,defense=0,target=1,action="slash"},e,b)
S.apply(e,"vulnerability",1);check(B.plan(p,{attack=6,defense=0,target=1,action="slash"},e,b).damage==math.floor(plain.damage*1.3+.5))
check(B.selectAction(b,p,"brace"));check(B.roll(b,p))
local copy=Codec.decode(Codec.encode(r))
local data={version=9,profile=profile,run=copy,settings={lang="en",fullscreen=false,skin="default",speed=1.5,sound=true}}
check(Save.valid(data));check(copy.battle.roll.action=="brace")
check(B.commit(b,p)=="next");check(b.guard==0,"block expires")
local m,s=fresh("monk");m.battle.energy=6
check(B.selectAction(m.battle,m.player,"innerheal"));check(B.roll(m.battle,m.player));check(m.battle.rerolls==1 and m.battle.rerollGrant)
check(B.reroll(m.battle,m.player));check(m.battle.rerolls==0 and not B.reroll(m.battle,m.player))
-- Level 3 and 5 offer skill learning; no duplicate.
r.player.level=3;R.prepareReward(r,"battle",18,12,1)
if r.reward.stage=="drop" then check(R.pickReward(r,0)) end
check(R.pickLevel(r,1));check(r.reward.stage=="skill" and #r.reward.skillOptions==3)
local id=r.reward.skillOptions[1];check(R.pickSkill(r,1));check(A.find(r.player,id) and #A.list(r.player)==6);check(r.reward.stage=="done");check(R.reward(r))
r.player.level=5;R.prepareReward(r,"battle",18,12,1)
if r.reward.stage=="drop" then check(R.pickReward(r,0)) end
check(R.pickLevel(r,1));check(r.reward.stage=="skill" and #r.reward.skillOptions==2);check(R.pickSkill(r,1));check(#A.list(r.player)==7)
local triples=0
for i=1,100 do local x=R.new("warrior","campaign",R.profile(),i);R.startBattle(x,"multi");check(#x.battle.enemies>=2 and #x.battle.enemies<=3);if #x.battle.enemies==3 then triples=triples+1 end end
check(triples>10 and triples<50)
-- Previous version profile migrates, active run discarded.
local mem={};love={filesystem={read=function(k)return mem[k] end,write=function(k,v)mem[k]=v;return true end}}
local old={version=6,profile=profile,settings={lang="pl",fullscreen=false,skin="default",speed=1.5,sound=false},run={version=6}}
mem["progress_v06.df2"]=Codec.encode(old);local bytes=mem["progress_v06.df2"]
local migrated=Save.load();check(migrated.version==9 and not migrated.run and migrated.settings.lang=="pl" and migrated.settings.speed==1.5 and migrated.settings.sound==false);check(Save.write(migrated) and mem["progress_v06.df2"]==bytes)
print("Combat-specific checks: "..n.."; 3-enemy encounters: "..triples.."/100")
