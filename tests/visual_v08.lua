-- Real PNG header/coverage and actual asset draw-branch tests with mock LÖVE.
-- Does not claim native LÖVE rendering or audio playback.
package.path="./?.lua;"..package.path
local G,draws,checks={}, {},0
local function noop()end
for _,k in ipairs({"setColor","rectangle","setFont","printf","setLineWidth","line","clear","push","translate","scale","rotate","pop","polygon","circle","ellipse","setDefaultFilter"}) do G[k]=noop end
function G.getDimensions()return 1280,720 end;function G.newFont()return {} end
local function exists(path)local f=io.open(path,"rb");if f then f:close();return {} end end
local function dimensions(path)
 local f=assert(io.open(path,"rb"),"missing "..path);local h=f:read(24);f:close()
 assert(h and #h==24 and h:sub(1,8)=="\137PNG\r\n\26\n","bad PNG "..path)
 local w,hh=string.unpack(">I4I4",h,17);assert(w>0 and hh>0);checks=checks+1;return w,hh
end
function G.newImage(path)
 local w,h=dimensions(path)
 return {path=path,w=w,h=h,getWidth=function(s)return s.w end,getHeight=function(s)return s.h end,setFilter=noop}
end
function G.newQuad(x,y,w,h,iw,ih)
 assert(x>=-.001 and y>=-.001 and w>0 and h>0 and x+w<=iw+.001 and y+h<=ih+.001,"invalid quad")
 checks=checks+1;return {x=x,y=y,w=w,h=h,iw=iw,ih=ih}
end
function G.draw(img,q,...)
 if type(q)=="table" then assert(q.iw==img.w and q.ih==img.h,"quad mismatch") end
 draws[img.path]=(draws[img.path] or 0)+1;checks=checks+1
end
love={graphics=G,mouse={getPosition=function()return -100,-100 end},filesystem={getInfo=exists,read=function()end,write=function()return true end},event={quit=noop},window={setFullscreen=function()return true end}}
local C=require("game.data.content");local EC=require("game.data.enemy_combat");local Actions=require("game.data.actions");local R=require("game.core.run");local B=require("game.core.battle");local Replay=require("game.core.replay");local U=require("game.core.util");local Codec=require("game.core.codec")
local UI=require("game.ui.ui");local V=require("game.ui.visual");local Screens=require("game.ui.screens")
local function png(path,w,h)local x,y=dimensions("assets/"..path..".png");if w then assert(x==w and y==h,path.." incorrect dimensions")end end
local function sheet(folder,id)
 png(folder.."/"..id,192,192);png(folder.."/"..id.."_sheet",768,1152)
 for _,pose in ipairs({"attack","defend","special"})do png(folder.."/"..id.."_"..pose,192,192)end
 for _,pose in ipairs({"idle","attack","defend","hurt","special","death"}) do
  for i=0,3 do V.sprite(folder,id,pose,10,10,192,192,"gold",i/4+.01,1,1) end
 end
end
UI.init()
for _,c in ipairs(C.classes)do sheet("characters",c.id);png("characters/portraits/"..c.id,128,128) end
for id in pairs(EC.types)do sheet("enemies",id) end
for _,id in ipairs({"lich","infernal_overlord","mechanical_titan","fatebreaker"})do
 for phase=2,id=="fatebreaker" and 3 or 2 do
  png("enemies/"..id.."_phase"..phase,192,192);png("enemies/"..id.."_phase"..phase.."_sheet",768,1152)
  V.sprite("enemies",id,"special",10,10,192,192,"red",.4,phase,1)
  assert(draws["assets/enemies/"..id.."_phase"..phase.."_sheet.png"])
 end
end
for _,c in ipairs(C.cards)do png("cards/"..c.id,192,192)end
for _,t in ipairs(C.trinkets)do png("trinkets/"..t.id,128,128)end
for _,t in ipairs(C.items)do png("items/"..t.id,128,128)end
for _,e in ipairs(C.events)do png("events/"..e.id,300,300)end
for _,id in ipairs({"crypt","inferno","forge","final"})do png("backgrounds/"..id);png("backgrounds/"..id.."_foreground");V.arena(id,.4) end
for _,id in ipairs({"map_crypt","map_inferno","map_forge","menu","shop"})do png("backgrounds/"..id)end
for _,d in pairs(EC.types)do png("dice/enemies/d"..d.die,128,128);png("dice/d"..d.die,128,128)
 for _,skin in ipairs(C.skins)do png("dice/skins/"..skin.id.."/d"..d.die,128,128) end
end
for _,id in ipairs(require("game.core.status").all)do png("ui/status_"..id)end
for _,e in ipairs(R.levelUpgrades)do png("ui/"..e.id)end
local profile=R.profile();profile.flags.chapter=true;profile.flags.campaign=true;profile.flags.elite=true
local app={data={version=9,profile=profile,settings={lang="en",fullscreen=false,skin="default",speed=1,sound=true}},screen="menu",classID="warrior",mode="campaign",visualTime=2.2,save=noop,go=function(s,x)s.screen=x end,fullscreen=noop,animate=function(s,k,d,f)s.anim={kind=k,t=0,duration=d,after=f}end}
local function show(screen)
 app.screen=screen or "run";local r=app.data.run
 local before=r and Codec.encode(r)
 UI.begin();Screens.draw(app);UI.finish()
 if r then assert(Codec.encode(r)==before,"render changed gameplay") end
 for _,b in ipairs(UI.buttons)do assert(b.x>=0 and b.y>=0 and b.x+b.w<=1280 and b.y+b.h<=720,"out-of-bounds button") end
 checks=checks+1
end
for _,lang in ipairs({"en","pl"})do
 app.data.settings.lang=lang
 for _,s in ipairs({"menu","classselect","settings","collection","skins","cardcatalog","trinketcatalog","bestiary","history"})do show(s)end
 for _,c in ipairs(C.classes)do
  local r
  for seed=1,100 do r=R.new(c.id,"campaign",profile,seed);R.startBattle(r,"multi",profile);if #r.battle.enemies==3 then break end end
  assert(#r.battle.enemies==3)
  app.data.run=r;app.data.settings.skin=C.skins[((c.die+#lang)%#C.skins)+1].id
  r.player.cards={"ember","iron","herb","splinter","flint","bark"};r.player.trinkets={"fang","turtle","phoenix","coin","fate_prism"}
  r.player.skills={Actions.classes[c.id].learn[1].id,Actions.classes[c.id].learn[2].id};r.player.level=5;r.player.defDie=6
  r.player.hp=999;r.player.maxhp=999
  for _,e in ipairs(r.battle.enemies)do e.hp=999;e.maxhp=999 end
  B.selectAction(r.battle,r.player,Actions.classes[c.id].basic[1].id);show()
  assert(R.beginRoll(r));r.battle.roll.attack=r.player.die -- chosen face for visual exercise, not game logic
  show()
  local old=U.copy(r.battle);local op=U.copy(r.player);local ok,replay=R.commit(r,profile,true);assert(ok)
  app.anim={kind="combat",t=.23,duration=Replay.duration(replay),before=old,playerBefore=op,replay=replay,stages=Replay.stages(replay)}
  show();local time=Replay.playerDuration
  for _,evt in ipairs(replay.events)do app.anim.t=time+.10;show();app.anim.t=time+(evt.roll and .55 or .20);show();time=time+(evt.roll and Replay.enemyDuration or Replay.skipDuration) end
  app.anim=nil;show()
 end
 local r=app.data.run
 r.screen="map";show()
 r.screen="shop";r.gold=300;r.shop={offers={{kind="item",id="potion"},{kind="card",id="pierce"},{kind="defense",id="def_d6"},{kind="pack",id="sealed_pack"},{kind="trinket",id="fang"}},sold={}};show()
 r.screen="pack";r.pack={choices={"pierce","harvest","worldbreaker"}};app.anim={kind="pack",t=.19,duration=1.25};show();app.anim.t=.65;show();app.anim=nil;show()
 r.screen="event";for _,e in ipairs(C.events)do r.event={id=e.id};show() end
end
assert(draws["assets/backgrounds/menu.png"] and draws["assets/characters/warrior_sheet.png"] and draws["assets/cards/ember.png"] and draws["assets/events/altar.png"] and draws["assets/events/merchant.png"])
print("v0.8 visual asset and draw-branch checks: "..checks)
