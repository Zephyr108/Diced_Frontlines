-- Headless screen exercise. Uses mocked graphics: not a real LÖVE rendering test.
package.path="./?.lua;"..package.path
local files={}
local G={}
local noop=function() end
for _,k in ipairs({"setColor","rectangle","setFont","printf","setLineWidth","line","clear","push","translate","scale","pop","polygon","draw","setDefaultFilter"}) do G[k]=noop end
function G.getDimensions() return 1280,720 end
function G.newFont() return {} end
love={
 graphics=G,mouse={getPosition=function()return -100,-100 end},
 filesystem={getInfo=function()return nil end,read=function(p)return files[p]end,write=function(p,v)files[p]=v;return true end},
 window={setFullscreen=function()return true end},event={quit=noop}
}
local UI=require("game.ui.ui")
local Screens=require("game.ui.screens")
local R=require("game.core.run")
local B=require("game.core.battle")
local C=require("game.data.content")
UI.init()
local a={data={version=1,profile=R.profile(),settings={lang="en",fullscreen=false}},screen="menu",classID="warrior",mode="campaign",diceID="standard",save=function() end,go=function(self,s) self.screen=s end,fullscreen=noop}
local checks=0
local function draw(screen)
  a.screen=screen
  UI.begin(); Screens.draw(a); UI.finish()
  for _,b in ipairs(UI.buttons) do
    assert(b.x>=0 and b.y>=0 and b.x+b.w<=UI.W and b.y+b.h<=UI.H,"out of bounds control on "..screen)
    checks=checks+1
  end
end
for _,lang in ipairs({"en","pl"}) do
  a.data.settings.lang=lang
  for _,s in ipairs({"menu","confirm","classselect","settings","collection"}) do draw(s) end
  local r=R.new("warrior","campaign","standard",a.data.profile);a.data.run=r
  draw("run"); assert(R.chooseNode(r,1,2,a.data.profile))
  draw("run")
  UI.key("1"); draw("run"); UI.key("a"); draw("run")
  UI.key("2"); draw("run"); UI.key("d"); draw("run")
  UI.key("3"); draw("run"); UI.key("s"); draw("run")
  assert(B.ready(r.battle)); UI.key("space")
  draw("run")
  R.startBattle(r,"multi"); draw("run")
  UI.key("f2"); assert(r.battle.target==2)
  r.battle.rerolls=1; UI.key("1");draw("run");UI.key("r");assert(r.battle.rerolls==0)
  r.screen="shop";r.shop={items={"potion","sword","shield","staff","heart"},sold={}};draw("run")
  r.screen="event";draw("run")
  r.screen="rest";draw("run")
  r.screen="reward";r.reward={kind="boss",gold=44,xp=33};draw("run")
  r.screen="final_gate";draw("run")
  r.screen="result";r.outcome="won";draw("run")
end
print("UI mock smoke checks passed: "..checks)
