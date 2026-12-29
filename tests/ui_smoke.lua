-- Headless screen exercise. Mock graphics, not actual LÖVE rendering.
package.path="./?.lua;"..package.path
local files={}
local G={}
local noop=function() end
for _,k in ipairs({"setColor","rectangle","setFont","printf","setLineWidth","line","clear","push","translate","scale","rotate","pop","polygon","circle","ellipse","draw","setDefaultFilter"}) do G[k]=noop end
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
local Actions=require("game.data.actions")
local C=require("game.data.content")
UI.init()
local a={data={version=9,profile=R.profile(),settings={lang="en",fullscreen=false,skin="default",speed=1,sound=true}},screen="menu",classID="warrior",mode="campaign",save=function() end,go=function(self,s) self.screen=s end,fullscreen=noop,
animate=function(self,kind,duration,after) self.anim={kind=kind,t=0,duration=duration,after=after} end}
local checks=0
local function draw(screen)
  a.screen=screen;UI.begin();Screens.draw(a);UI.finish()
  for _,b in ipairs(UI.buttons) do
    assert(b.x>=0 and b.y>=0 and b.x+b.w<=UI.W and b.y+b.h<=UI.H,"out of bounds control on "..screen)
    checks=checks+1
  end
end
local function finishAnimation()
  local anim=a.anim;assert(anim);a.anim=nil
  if anim.after then anim.after() end
end
for _,lang in ipairs({"en","pl"}) do
  a.data.settings.lang=lang
  for _,s in ipairs({"menu","confirm","classselect","settings","collection","skins","cardcatalog","trinketcatalog","bestiary","history"}) do draw(s) end
  for _,tier in ipairs(require("game.core.cards").order) do a.catalogTier=tier;a.cardPage=1;draw("cardcatalog");a.cardPage=2;draw("cardcatalog") end
  a.trinketPage=2;draw("trinketcatalog");a.trinketPage=1
  a.skinPage=2;draw("skins");a.skinPage=1
  a.bestiaryPage=2;draw("bestiary");a.bestiaryPage=1
  a.data.profile.bestChapter=1;draw("skins");UI.key("3");assert(a.data.settings.skin=="ivory")
  local r=R.new("warrior","campaign",a.data.profile);a.data.run=r
  draw("run");Screens.wheel(a,1);draw("run");Screens.wheel(a,-1);draw("run");assert(R.chooseNode(r,1,3,a.data.profile))
  draw("run");UI.key("1");draw("run");UI.key("space");assert(a.anim and r.battle.phase=="rolled")
  a.anim.t=.2;draw("run");a.anim.t=.75;draw("run")
  finishAnimation();if a.anim then a.anim.t=.32;draw("run");a.anim.t=.60;draw("run");finishAnimation() end;assert(r.screen=="reward" or r.battle.turn==2)
  R.startBattle(r,"multi");draw("run");UI.key("f2");assert(r.battle.target==2)
  r.battle.rerolls=1;r.player.defDie=4;r.player.cards={"ember","iron","herb","splinter","flint","bark"}
  draw("run");UI.key("1");draw("run");UI.key("space");assert(a.anim.kind=="dice");finishAnimation();draw("run");UI.key("r");assert(a.anim.kind=="dice")
  a.anim.t=.2;draw("run");finishAnimation();if a.anim then finishAnimation() end;assert(r.battle.rerolls==0)
  r.screen="shop";r.gold=300;r.shop={offers={{kind="item",id="potion"},{kind="card",id="pierce"},{kind="defense",id="def_d6"},{kind="pack",id="sealed_pack"},{kind="card",id="harvest"},{kind="trinket",id="fang"},{kind="item",id="sword"}},sold={}}
  draw("run");UI.key("2");assert(a.replaceOffer==2)
  draw("run");UI.key("6");assert(a.replaceOffer==nil and r.player.cards[6]=="pierce")
  draw("run");UI.key("3");assert(r.player.defDie==6)
  draw("run");UI.key("4");assert(r.screen=="pack" and a.anim.kind=="pack")
  a.anim.t=.1;draw("run");a.anim.t=.6;draw("run");a.anim.t=1.1;draw("run");finishAnimation()
  draw("run");UI.key("1");assert(a.replacePack==1)
  local picked=r.pack.choices[1]
  draw("run");UI.key("4");assert(a.replacePack==nil and r.screen=="shop" and r.player.cards[4]==picked)
  draw("run");UI.key("6");assert(r.player.trinkets[1]=="fang")
  draw("run");UI.key("i");assert(a.inventory);draw("run");UI.key("escape");assert(not a.inventory)
  r.screen="event";r.event={id="altar"};draw("run");UI.key("space");assert(a.anim.kind=="event");draw("run");finishAnimation();draw("run");UI.key("space");assert(r.screen=="map")
  r.screen="event";r.event={id="purifier",roll=12,band=3,outcome={kind="remove",amount=1}};draw("run");UI.key("1");assert(#r.player.trinkets==0 and r.screen=="map")
  r.screen="rest";draw("run")
  R.prepareReward(r,"boss",44,33,1);draw("run");UI.key("1");assert(a.replaceReward==1);draw("run");UI.key("2");assert(r.reward.stage=="level");draw("run");UI.key("1");assert(r.reward.stage=="done");draw("run");assert(R.reward(r))
  R.prepareReward(r,"elite",35,26,0);draw("run");UI.key("1");assert(r.reward.stage=="done");draw("run");assert(R.reward(r))
  r.screen="treasure";r.treasure={gold=20};draw("run");UI.key("space");assert(r.screen=="map")
  r.screen="final_gate";draw("run")
  r.screen="result";r.outcome="won";require("game.core.progress").finish(a.data.profile,r,"won");draw("run");draw("history");UI.key("1");draw("historydetail");draw("bestiary")
end
print("UI mock smoke checks passed: "..checks)
