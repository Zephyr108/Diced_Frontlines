package.path="./?.lua;"..package.path
local C=require("game.data.content")
local B=require("game.core.battle")
local R=require("game.core.run")
local Map=require("game.core.map")
local Codec=require("game.core.codec")
local Cards=require("game.core.cards")
local tests=0
local function check(x,msg) assert(x,msg or "test failed"); tests=tests+1 end
math.randomseed(6230)
local profile=R.profile()
local r=R.new("warrior","campaign",profile)
check(r and profile.runs==1 and r.player.die==12 and r.player.defDie==0,"start")
check(not R.new("paladin","campaign",profile),"locked class")
local sides={}
for _,c in ipairs(C.classes) do
  check(not sides[c.die],"unique sides"); sides[c.die]=true
  local p=R.new(c.id,"campaign",{flags={chapter=true,elite=true,campaign=true},runs=0}).player
  for v=1,c.die do
    local plan=B.plan(p,{attack=v,defense=0})
    check(plan.special==(v==c.die),"special only on max")
    check(plan.guard>=p.def and plan.damage>=v+p.atk)
  end
  for _,card in ipairs(C.cards) do
    local rule=Cards.rule(card,p.die)
    local n=0
    for v=1,p.die do
      local active,amount=Cards.triggers(card,p.die,v)
      check(active==(v>=rule.first and v<=rule.last) and amount==rule.amount and amount>=1)
      if active then n=n+1 end
    end
    check(n==rule.last-rule.first+1 and n>=1 and rule.last<=p.die)
  end
end
for k=1,100 do
  local m=Map.generate()
  check(not Map.choose(m,2,1),"non-adjacent")
  for row=1,5 do
    local lanes={}
    for lane=1,3 do if Map.available(m,row,lane) then lanes[#lanes+1]=lane end end
    check(#lanes>0,"dead end")
    check(Map.choose(m,row,lanes[math.random(#lanes)])~=nil,"choose")
  end
  check(m.rows[m.row][m.lane].kind=="boss","last boss")
end
check(R.chooseNode(r,1,2,profile))
local b=r.battle; check(b.turn==1 and b.phase=="ready" and b.roll==nil)
check(not B.commit(b,r.player),"premature attack")
check(B.roll(b,r.player) and b.roll.attack>=1 and b.roll.attack<=12 and b.roll.defense==0)
check(not B.roll(b,r.player),"no double roll")
check(not B.reroll(b,r.player),"no free reroll")
check(not B.selectTarget(b,1),"target frozen after roll")
b.rerolls=1;r.player.defDie=4;b.roll.defense=3
check(B.reroll(b,r.player) and b.rerolls==0 and b.roll.defense==3,"reroll only attack")
check(not B.reroll(b,r.player),"repeat reroll")
local clone=Codec.decode(Codec.encode(r))
check(clone.battle.roll.attack==b.roll.attack and clone.battle.roll.defense==3,"pending roll persistence")
check(Codec.decode("return os.execute('test')")==nil,"not Lua")
check(Codec.decode("DF2:1:t1:s3:foo")==nil,"truncation")
check(R.commit(r,profile))
check(r.screen=="reward" or r.battle.turn==2)
local monk=R.new("monk","campaign",profile)
monk.player.cards={"ember","iron","herb"}
local plan=B.plan(monk.player,{attack=1,defense=0})
check(plan.special and #plan.triggered==3 and plan.heal==2 and plan.damage<15,"d1 scaling")
local shopRun=R.new("warrior","campaign",profile)
shopRun.gold=10000
local defenseCount=0;local n=1500
for i=1,n do
  R.openShop(shopRun,profile)
  local guards,cards,ids=0,0,{}
  for _,offer in ipairs(shopRun.shop.offers) do
    check(not ids[offer.id],"duplicates");ids[offer.id]=true
    if offer.kind=="defense" then guards=guards+1;check(offer.id=="def_d4","locked higher dice") end
    if offer.kind=="card" then cards=cards+1 end
  end
  check(guards<=1 and cards==2)
  defenseCount=defenseCount+guards
end
check(defenseCount/n>.30 and defenseCount/n<.40,"defense stock frequency")
shopRun.shop={offers={{kind="defense",id="def_d4"},{kind="defense",id="def_d6"},{kind="card",id="ember"},{kind="card",id="iron"},{kind="card",id="herb"},{kind="card",id="pierce"}},sold={}}
check(R.buy(shopRun,1) and shopRun.player.defDie==4 and shopRun.player.die==12)
check(not R.buy(shopRun,1),"sold")
check(R.buy(shopRun,2) and shopRun.player.defDie==6,"replace, don't stack")
check(R.buy(shopRun,3) and R.buy(shopRun,4) and R.buy(shopRun,5))
local oldgold=shopRun.gold
check(not R.buy(shopRun,6) and shopRun.gold==oldgold,"requires replacement")
check(not R.buy(shopRun,6,0) and not R.buy(shopRun,6,1.1))
check(R.buy(shopRun,6,2) and #shopRun.player.cards==3 and shopRun.player.cards[2]=="pierce")
check(not R.buy(shopRun,6,1))
local function finishBattle(run,prof)
  run.player.atk=999;run.player.def=999
  local rounds=0
  while run.screen=="battle" do
    rounds=rounds+1;check(rounds<5)
    check(R.roll(run,prof))
    if run.screen=="battle" and run.battle.phase=="rolled" then check(R.commit(run,prof)) end
  end
  check(run.screen=="reward" or run.screen=="result","win")
end
local camp=R.new("warrior","campaign",profile)
for chapter=1,3 do
  check(camp.chapter==chapter)
  for row=1,5 do
    local lane
    for i=1,3 do if Map.available(camp.map,row,i) then
      if not lane or camp.map.rows[row][i].kind=="elite" then lane=i end
    end end
    check(R.chooseNode(camp,row,lane,profile))
    if camp.screen=="battle" then finishBattle(camp,profile);check(R.reward(camp,2))
    elseif camp.screen=="shop" then
      camp.gold=1000;camp.player.hp=1;check(R.buy(camp,1));check(not R.buy(camp,1));check(R.leaveShop(camp))
    elseif camp.screen=="rest" then check(R.rest(camp,1))
    elseif camp.screen=="event" then check(R.event(camp,1)) end
  end
end
check(camp.screen=="final_gate" and profile.flags.chapter)
check(R.enterFinal(camp) and camp.battle.enemies[1].id=="fatebreaker")
finishBattle(camp,profile)
check(camp.outcome=="won" and profile.flags.campaign and profile.wins==1)
local endless=R.new("necromancer","endless",profile)
check(endless and endless.player.die==4 and endless.player.defDie==0)
endless.chapter=3;R.startBattle(endless,"boss");finishBattle(endless,profile);check(R.reward(endless,2))
check(endless.chapter==4 and endless.screen=="map" and profile.bestEndless==3)
local multi=R.new("ranger","campaign",{flags={elite=true},runs=0})
R.startBattle(multi,"multi")
check(#multi.battle.enemies==2)
check(B.selectTarget(multi.battle,2) and B.roll(multi.battle,multi.player))
multi.battle.roll.attack=16
local old1,old2=multi.battle.enemies[1].hp,multi.battle.enemies[2].hp
check(B.commit(multi.battle,multi.player)~=nil)
check(multi.battle.enemies[1].hp<old1 and multi.battle.enemies[2].hp<old2,"ranger max splashes")
local lost=R.new("mage","campaign",profile)
R.startBattle(lost,"boss")
lost.player.hp=1;lost.battle.enemies[1].intent=100
check(R.roll(lost,profile) and lost.screen=="result" and lost.outcome=="lost")
-- Save/load against simulated LÖVE filesystem, legacy profile migration and rollback.
local mem={}
love={filesystem={read=function(path)return mem[path] end,write=function(path,bytes)mem[path]=bytes;return true end}}
local Save=require("game.core.save")
local data={version=2,profile=profile,settings={lang="en",fullscreen=false},run=multi}
mem["progress.df2"]=Codec.encode({version=1,profile=profile,settings={lang="pl",fullscreen=true},run={version=1}})
local migrated=Save.load()
check(migrated.version==2 and migrated.run==nil and migrated.settings.lang=="pl" and migrated.profile.wins==profile.wins)
check(Save.write(data))
check(Save.load().run.player.class=="ranger")
data.run.gold=555;check(Save.write(data));check(Save.load().run.gold==555)
mem["progress_v02.df2"]="bad";check(Save.load().run.gold==20,"backup fallback")
check(mem["progress.df2"]~=nil,"old save unchanged")
print("Core checks passed: "..tests.."; defense offers "..defenseCount.."/"..n)
