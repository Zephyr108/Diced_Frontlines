package.path="./?.lua;"..package.path
local G={};local noop=function() end
local labels={}
for _,k in ipairs({"setColor","rectangle","setFont","setLineWidth","line","clear","push","translate","scale","rotate","pop","polygon","circle","ellipse","draw","setDefaultFilter"}) do G[k]=noop end
function G.printf(s) labels[#labels+1]=tostring(s) end
function G.getDimensions()return 1280,720 end;function G.newFont()return {} end
local files={}
love={graphics=G,mouse={getPosition=function()return -100,-100 end},filesystem={getInfo=function()return nil end,read=function(p)return files[p]end,write=function(p,v)files[p]=v;return true end},window={setFullscreen=function()return true end},event={quit=noop}}
require("main");love.load()
local Game
for i=1,20 do local k,v=debug.getupvalue(love.update,i);if k=="Game" then Game=v;break end end
assert(Game)
local R=require("game.core.run");local B=require("game.core.battle");local Replay=require("game.core.replay");local C=require("game.data.content");local A=require("game.data.actions")
local function has(s) for _,v in ipairs(labels) do if v:find(s,1,true) then return true end end return false end
local function draw() labels={};love.draw() end
local checks=0
for _,lang in ipairs({"en","pl"}) do
 Game.data.settings.lang=lang
 for _,cls in ipairs(C.classes) do
  local p=Game.data.profile;p.flags.chapter=true;p.flags.elite=true;p.flags.campaign=true
  local r
  -- find deterministic 3 enemy encounter
  for seed=1,100 do
   r=R.new(cls.id,"campaign",p,seed);R.startBattle(r,"multi",p)
   if #r.battle.enemies==3 then break end
  end
  assert(#r.battle.enemies==3)
  r.player.skills={A.classes[cls.id].learn[1].id,A.classes[cls.id].learn[2].id}
  r.player.level=5;r.player.defDie=4;r.player.hp=999;r.player.maxhp=999
  for i,e in ipairs(r.battle.enemies) do
   e.hp=999;e.maxhp=999;e.intentKind=i==1 and "attack" or i==2 and "guard" or "heal";e.intent=8;e.intentAmount=4;e.intentTarget=1
  end
  Game.data.run=r;Game:go("run")
  draw();love.keypressed("2");draw();assert(has(lang=="pl" and "Przełamanie +" or "Stagger +"))
  love.keypressed("space");assert(Game.anim and Game.anim.kind=="dice");love.update(2.11)
  assert(Game.anim and Game.anim.kind=="combat" and #Game.anim.replay.events==3)
  Game.anim.t=.24;draw();assert(has(lang=="pl" and A.classes[cls.id].basic[2].pl or A.classes[cls.id].basic[2].en))
  local time=Replay.playerDuration
  for i,event in ipairs(Game.anim.replay.events) do
   Game.anim.t=time+.1;draw();assert(has(lang=="pl" and "Rzut przeciwnika" or "Enemy rolls"));assert(not has(lang=="pl" and "Wzmocnienie +" or "Buff +"))
   local s,j=Replay.current(Game.anim);assert(s.event.i==i and j==i+1)
   Game.anim.t=time+Replay.rollDuration+.04;draw();assert(has("d"..event.die))
   time=time+Replay.enemyDuration;checks=checks+1
  end
  Game.anim.t=Game.anim.duration-.001;love.update(.01);assert(not Game.anim and r.battle.phase=="ready" and not Game.saveError)
 end
end
print("Three-enemy replay UI (8 classes, 2 languages): "..checks.." enemy stages")
