package.path="./?.lua;"..package.path
local G,labels,files={}, {},{}
local noop=function()end
for _,k in ipairs({"setColor","rectangle","setFont","setLineWidth","line","clear","push","translate","scale","rotate","pop","polygon","circle","ellipse","draw","setDefaultFilter"})do G[k]=noop end
function G.printf(s)labels[#labels+1]=tostring(s)end
function G.getDimensions()return 1280,720 end;function G.newFont()return {}end
function G.newImage(p)return {setFilter=noop,path=p}end
function G.newMesh(vs)return {setTexture=noop,setVertices=noop}end
love={graphics=G,mouse={getPosition=function()return -100,-100 end},filesystem={getInfo=function()return nil end,read=function(p)return files[p]end,write=function(p,v)files[p]=v;return true end},window={setFullscreen=function()return true end},event={quit=noop}}
require("main");love.load()
local Game
for i=1,20 do local k,v=debug.getupvalue(love.update,i);if k=="Game"then Game=v;break end end
local D=require("game.ui.dice3d");local R=require("game.core.run");local E=require("game.core.events");local B=require("game.core.battle");local Replay=require("game.core.replay")
local function has(s)for _,v in ipairs(labels)do if v==s then return true end end return false end
local function draw()labels={};love.draw()end
local n=0
for _,speed in ipairs({1,1.5,2})do
 Game.data.settings.speed=speed
 local r=R.new("monk","campaign",Game.data.profile,42)
 r.screen="event";r.event=E.new(r);Game.data.run=r;Game:go("run")
 draw();love.keypressed("space");assert(Game.anim.kind=="event");local v=r.event.roll;local rng=r.rng
 local result="d100  ·  "..v
 draw();assert(not has(result));love.update((D.land-.01)/speed);draw();assert(not has(result))
 love.update(.02/speed);draw();assert(has(result) and r.event.roll==v and rng==r.rng)
 love.update(D.duration/speed);assert(not Game.anim);draw();assert(has(result) and r.event.roll==v and r.rng==rng)
 love.keypressed("space");assert(r.screen=="map")
 local r=R.new("warrior","campaign",Game.data.profile,42)
 R.startBattle(r,"battle",Game.data.profile);r.player.defDie=6;r.player.hp=999;r.player.maxhp=999;r.battle.enemies[1].hp=999;r.battle.enemies[1].maxhp=999
 Game.data.run=r;Game:go("run");draw();love.keypressed("1");draw();love.keypressed("space")
 local roll=r.battle.roll;local a,b=roll.attack,roll.defense
 assert(Game.anim.duration==D.duration*2);draw();assert(not has("d12  ·  "..a))
 love.update((D.land+.01)/speed);draw();assert(has("d12  ·  "..a));assert(not has("d6  ·  "..b))
 love.update((D.duration-D.land)/speed);draw();assert(not has("d6  ·  "..b))
 love.update(D.land/speed);draw();assert(has("d6  ·  "..b))
 love.update(D.duration/speed);assert(Game.anim and Game.anim.kind=="combat")
 assert(Game.anim.replay.events[1] and Game.anim.replay.events[1].roll)
 local event=Game.anim.replay.events[1];Game.anim.t=Replay.playerDuration+D.land+.02;draw();assert(has("d"..event.die.."  ·  "..event.roll))
 n=n+1
end
print("v0.9 event/hero/guard/enemy face reveal synchronized at ×1/×1.5/×2: "..n.." complete sequences")
