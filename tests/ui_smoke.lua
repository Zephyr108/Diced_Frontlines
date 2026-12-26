-- Headless screen exercise. Mock graphics, not actual LÖVE rendering.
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
UI.init()
local a={data={version=2,profile=R.profile(),settings={lang="en",fullscreen=false}},screen="menu",classID="warrior",mode="campaign",save=function() end,go=function(self,s) self.screen=s end,fullscreen=noop}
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
  local r=R.new("warrior","campaign",a.data.profile);a.data.run=r
  draw("run"); assert(R.chooseNode(r,1,2,a.data.profile))
  draw("run"); UI.key("space")
  assert(r.screen=="reward" or r.battle.turn==2)
  draw("run")
  R.startBattle(r,"multi"); draw("run")
  UI.key("f2"); assert(r.battle.target==2)
  r.battle.rerolls=1;r.player.defDie=4;r.player.cards={"ember","iron","herb"}
  draw("run");UI.key("space");assert(r.battle.phase=="rolled")
  draw("run");UI.key("r");assert(r.battle.rerolls==0)
  draw("run")
  r.screen="shop";r.gold=300;r.shop={offers={{kind="item",id="potion"},{kind="card",id="pierce"},{kind="defense",id="def_d6"},{kind="item",id="sword"},{kind="card",id="harvest"}},sold={}}
  draw("run");UI.key("2");assert(a.replaceOffer==2)
  draw("run");UI.key("1");assert(a.replaceOffer==nil and r.player.cards[1]=="pierce")
  draw("run");UI.key("3");assert(r.player.defDie==6)
  draw("run");UI.key("5");assert(a.replaceOffer==5)
  draw("run");UI.key("escape");assert(a.replaceOffer==nil)
  r.screen="event";draw("run")
  r.screen="rest";draw("run")
  r.screen="reward";r.reward={kind="boss",gold=44,xp=33};draw("run")
  r.screen="final_gate";draw("run")
  r.screen="result";r.outcome="won";draw("run")
end
print("UI mock smoke checks passed: "..checks)
