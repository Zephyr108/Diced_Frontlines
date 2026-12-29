-- Real file-backed mock: validate v0.10 HUD layout, stable asset names, hotkeys and no render-side state changes.
package.path="./?.lua;"..package.path
local G,draws,files={}, {},{}
local W,H,mx,my=1280,720,-100,-100
local function noop()end
for _,k in ipairs({"setColor","rectangle","setFont","printf","setLineWidth","line","clear","push","translate","scale","rotate","pop","polygon","circle","ellipse","setDefaultFilter","setScissor"})do G[k]=noop end
function G.getDimensions()return W,H end
function G.newFont(a,b)
 local size=b or a
 return {getHeight=function()return size end,getWidth=function(_,s)return (utf8.len(s) or #s)*size*.54 end}
end
function G.stencil(f)f()end;G.setStencilTest=noop
local function exists(path)local f=io.open(path,"rb");if f then f:close();return {} end end
function G.newImage(path)
 local f=assert(io.open(path,"rb"),path);local hdr=f:read(24);f:close()
 assert(hdr:sub(1,8)=="\137PNG\r\n\26\n",path)
 local w,h=string.unpack(">I4I4",hdr,17)
 return {path=path,w=w,h=h,getWidth=function(s)return s.w end,getHeight=function(s)return s.h end,setFilter=noop}
end
function G.newQuad(x,y,w,h,iw,ih)
 assert(x>=-.001 and y>=-.001 and w>0 and h>0 and x+w<=iw+.001 and y+h<=ih+.001)
 return {x=x,y=y,w=w,h=h}
end
function G.draw(img,q,x,y,r,sx,sy)
 if type(q)~="table" then q,x,y,r,sx,sy=nil,q,x,y,r,sx end
 if img.path then
  draws[img.path]=(draws[img.path] or 0)+1
  if img.path:find("assets/dice/trays/") then
   assert(x>420 and x<645 and y>462 and y<578,"tray not in lower center")
  end
 end
end
love={graphics=G,mouse={getPosition=function()return mx,my end},filesystem={getInfo=exists,read=function(p)return files[p]end,write=function(p,v)files[p]=v;return true end},event={quit=noop},window={setFullscreen=function()return true end}}
local C=require("game.data.content");local Actions=require("game.data.actions");local R=require("game.core.run");local B=require("game.core.battle");local Codec=require("game.core.codec");local Cards=require("game.core.cards")
local S=require("game.ui.screens");local UI=require("game.ui.ui")
UI.init()
local profile=R.profile();profile.flags.chapter=true;profile.flags.elite=true;profile.flags.campaign=true
local app={data={version=9,profile=profile,settings={lang="en",skin="default",speed=1,sound=true}},screen="run",visualTime=2,save=noop,go=function(s,x)s.screen=x end,animate=function(s,k,d,f)s.anim={kind=k,t=0,duration=d,after=f}end}
local checks=0
for _,tier in ipairs(Cards.order)do assert(exists("assets/hud/card_"..tier..".png"));checks=checks+1 end
for _,id in ipairs({"crypt","inferno","forge","final"})do assert(exists("assets/dice/trays/"..id..".png"));checks=checks+1 end
for _,class in ipairs(C.classes)do
 for _,group in ipairs({"basic","skills","learn"})do for _,a in ipairs(Actions.classes[class.id][group] or {})do assert(exists("assets/hud/actions/"..a.id..".png"),a.id);checks=checks+1 end end
end
local function render()
 local r=app.data.run;local before=Codec.encode(r);UI.begin();S.draw(app);UI.finish();assert(Codec.encode(r)==before,"UI changed run")
 for _,b in ipairs(UI.buttons)do assert(b.x>=0 and b.y>=0 and b.x+b.w<=1280 and b.y+b.h<=720,"out-of-bounds control") end
 checks=checks+1
end
for _,res in ipairs({{1280,720},{1920,1080},{960,540},{1600,1000}})do
 W,H=res[1],res[2]
 for _,lang in ipairs({"en","pl"})do
 app.data.settings.lang=lang
 for _,class in ipairs(C.classes)do
  local r=R.new(class.id,"campaign",profile,42);R.startBattle(r,"battle",profile);app.data.run=r;app.anim=nil
  r.player.cards={"ember","steel","execution","viper","kindling","worldbreaker"}
  r.player.trinkets={"fang","turtle","phoenix","coin","fate_prism"}
  r.player.level=5;r.player.skills={Actions.classes[class.id].learn[1].id,Actions.classes[class.id].learn[2].id}
  render()
  local s,ox,oy=UI.transform();mx,my=ox+s*94,oy+s*505;render();assert(app.cardTip and app.cardTip.id=="ember");mx,my=-100,-100
  local act=Actions.classes[class.id].basic[1].id
  assert(UI.click(ox+s*914,oy+s*503));assert(r.battle.selected==act)
  render();assert(UI.key("2"));assert(r.battle.selected==Actions.classes[class.id].basic[2].id)
  render();assert(UI.key("1"));render();assert(UI.key("space"));assert(app.anim and app.anim.kind=="dice")
  app.anim.t=app.anim.duration;render()
  app.anim=nil;r.player.cards={};render()
 end end
end
for _,id in ipairs({"ember","steel","execution","viper","kindling","worldbreaker"})do assert(draws["assets/cards/"..id..".png"]) end
assert(draws["assets/hud/medallion.png"] and draws["assets/hud/panel.png"] and draws["assets/dice/trays/crypt.png"])
print("v0.10 HUD checks passed: "..checks.." (8 classes, PL/EN, four resolutions)")
