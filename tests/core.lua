package.path="./?.lua;"..package.path
local C=require("game.data.content")
local B=require("game.core.battle")
local R=require("game.core.run")
local Map=require("game.core.map")
local Codec=require("game.core.codec")
local U=require("game.core.util")
local tests=0
local function check(x,msg) assert(x,msg or "test failed"); tests=tests+1 end
math.randomseed(6230)
local profile=R.profile()
local r=R.new("warrior","campaign","standard",profile)
check(r and profile.runs==1,"start")
check(not R.new("paladin","campaign","standard",profile),"locked class")
check(not R.new("warrior","campaign","veteran",profile),"locked dice")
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
local b=r.battle; check(b.turn==1 and #b.dice==3)
check(not B.commit(b,r.player),"premature turn")
check(B.assign(b,"attack",1))
check(B.assign(b,"skill",1) and not b.slots.attack,"one slot per die")
check(B.assign(b,"attack",2))
check(B.assign(b,"guard",3))
check(B.ready(b))
b.rerolls=1
check(not B.reroll(b,1),"assigned reroll")
check(B.unassign(b,"skill"))
check(B.reroll(b,1) and b.rerolls==0)
check(not B.reroll(b,1),"repeat reroll")
check(B.assign(b,"skill",1))
local clone=Codec.decode(Codec.encode(r))
check(clone.battle.slots.attack.die==2 and clone.battle.dice[1].value==b.dice[1].value,"roundtrip mid battle")
check(Codec.decode("return os.execute('test')")==nil,"not Lua")
check(Codec.decode("DF2:1:t1:s3:foo")==nil,"truncation")
check(Codec.decode(Codec.encode({[2]="sparse",f=false,pl="Łąka"}))[2]=="sparse")
check(R.commit(r,profile))
check(r.screen=="reward" or r.battle.turn==2)
local function finishBattle(run,prof)
  run.player.atk=999; run.player.def=999; run.player.power=999
  local battle=run.battle
  check(B.assign(battle,"attack",1)); check(B.assign(battle,"guard",2)); check(B.assign(battle,"skill",3))
  check(R.commit(run,prof))
  check(run.screen=="reward" or run.screen=="result","win")
end
local camp=R.new("warrior","campaign","standard",profile)
for chapter=1,3 do
  check(camp.chapter==chapter)
  for row=1,5 do
    local lane
    for i=1,3 do if Map.available(camp.map,row,i) then
      if not lane or camp.map.rows[row][i].kind=="elite" then lane=i end
    end end
    check(R.chooseNode(camp,row,lane,profile))
    if camp.screen=="battle" then finishBattle(camp,profile); check(R.reward(camp,3))
    elseif camp.screen=="shop" then
      camp.gold=1000; camp.player.hp=1; check(R.buy(camp,1)); check(not R.buy(camp,1),"double buy"); check(R.leaveShop(camp))
    elseif camp.screen=="rest" then check(R.rest(camp,1))
    elseif camp.screen=="event" then check(R.event(camp,1)) end
  end
end
check(camp.screen=="final_gate" and profile.flags.chapter)
check(R.enterFinal(camp) and camp.battle.enemies[1].id=="fatebreaker")
finishBattle(camp,profile)
check(camp.outcome=="won" and profile.flags.campaign and profile.wins==1)
local endless=R.new("necromancer","endless","ascendant",profile)
check(endless and math.min(endless.player.dice[1],endless.player.dice[2],endless.player.dice[3])>=6)
endless.chapter=3; R.startBattle(endless,"boss"); finishBattle(endless,profile); check(R.reward(endless,2))
check(endless.chapter==4 and endless.screen=="map" and profile.bestEndless==3)
local multi=R.new("ranger","campaign","standard",{flags={elite=true},runs=0})
R.startBattle(multi,"multi")
check(#multi.battle.enemies==2)
check(B.selectTarget(multi.battle,2) and B.assign(multi.battle,"attack",1))
check(B.selectTarget(multi.battle,1) and B.assign(multi.battle,"skill",2))
check(multi.battle.slots.attack.target==2 and multi.battle.slots.skill.target==1)
check(B.assign(multi.battle,"guard",3))
check(B.commit(multi.battle,multi.player)~=nil)
local lost=R.new("mage","campaign","standard",profile)
R.startBattle(lost,"boss")
lost.player.hp=1; lost.battle.enemies[1].intent=100
B.assign(lost.battle,"attack",1); B.assign(lost.battle,"guard",2); B.assign(lost.battle,"skill",3)
check(R.commit(lost,profile) and lost.screen=="result" and lost.outcome=="lost")
-- Save/load against simulated LÖVE filesystem.
local mem={}
love={filesystem={read=function(path)return mem[path] end,write=function(path,bytes)mem[path]=bytes;return true end}}
local Save=require("game.core.save")
local data={version=1,profile=profile,settings={lang="en",fullscreen=false},run=multi}
check(Save.write(data))
check(Save.load().run.player.class=="ranger")
data.run.gold=555; check(Save.write(data)); check(Save.load().run.gold==555)
mem["progress.df2"]="bad"; check(Save.load().run.gold==20,"backup fallback")
print("Core checks passed: "..tests)
