-- Test the actual LÖVE callback scheduler with a mock backend.
package.path="./?.lua;"..package.path
local G={};local noop=function() end
for _,k in ipairs({"setColor","rectangle","setFont","printf","setLineWidth","line","clear","push","translate","scale","rotate","pop","polygon","circle","ellipse","draw","setDefaultFilter"}) do G[k]=noop end
function G.getDimensions()return 1280,720 end;function G.newFont()return {} end
local files={}
love={graphics=G,mouse={getPosition=function()return -100,-100 end},filesystem={getInfo=function()return nil end,read=function(p)return files[p]end,write=function(p,v)files[p]=v;return true end},window={setFullscreen=function()return true end},event={quit=noop}}
require("main");love.load()
local Game
for i=1,20 do local k,v=debug.getupvalue(love.update,i);if k=="Game" then Game=v;break end end
assert(Game)
local R=require("game.core.run")
local r=R.new("warrior","campaign",Game.data.profile,42);R.startBattle(r,"battle",Game.data.profile)
r.player.atk=999;Game.data.run=r;Game:go("run")
love.draw();love.keypressed("space");assert(r.battle.phase=="ready" and not Game.anim)
love.keypressed("1");love.draw();love.keypressed("space");assert(Game.anim.kind=="dice" and r.battle.phase=="rolled")
love.update(1.06);assert(Game.anim.kind=="combat" and r.screen=="reward")
love.update(.2);love.draw();love.update(.4);love.draw();love.update(.3);assert(not Game.anim)
while r.reward and r.reward.stage~="done" do if r.reward.stage=="drop" then assert(R.pickReward(r,0)) elseif r.reward.stage=="level" then assert(R.pickLevel(r,1)) else assert(R.pickSkill(r,1)) end end
love.draw()
local UI=require("game.ui.ui")
assert(#UI.buttons==0,"no redundant reward button")
Game.data.settings.speed=2
love.update(.30);assert(r.screen=="reward");love.update(.30);assert(r.screen=="map" and not r.reward and not r.battle)
assert(not Game.saveError and require("game.core.save").load().run.screen=="map")
print("Main callbacks: action selection, roll, hit, automatic reward and save passed")
