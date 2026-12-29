-- Visual-only presentation helpers. No calls to the combat PRNG or rules.
local UI=require("game.ui.ui")
local V={}
local g=love.graphics
local pi=math.pi
local function col(c) return type(c)=="table" and c or UI.colors[c] or UI.colors.gold end
local function rect(x,y,w,h,c,a) UI.color(c,a);g.rectangle("fill",x,y,w,h) end
function V.image(path,x,y,w,h,alpha,cover,anchorY)
  local img=UI.image(path)
  if not img then return false end
  UI.color("white",alpha or 1)
  local iw,ih=img:getWidth(),img:getHeight()
  if cover and g.newQuad then
    local scale=math.max(w/iw,h/ih)
    local cw,ch=w/scale,h/scale
    local q=g.newQuad((iw-cw)/2,(ih-ch)*(anchorY or .5),cw,ch,iw,ih)
    g.draw(img,q,x,y,0,scale,scale)
  else
    g.draw(img,x,y,0,w/iw,h/ih)
  end
  UI.color("white")
  return true
end
function V.bg(id,dim)
  if not V.image("assets/backgrounds/"..id..".png",0,0,1280,720,1,true,.52) then UI.background(id) end
  rect(0,0,1280,720,"dark",dim or .43)
end
function V.arena(id,time)
  local x,y,w,h=0,64,1280,398
  if not V.image("assets/backgrounds/"..id..".png",x,y,w,h,1,true,.83+.022*math.sin((time or 0)*.32)) then
    UI.color({.09,.11,.15});g.rectangle("fill",x,y,w,h)
    UI.color({.19,.18,.23});g.rectangle("fill",x,y+h-46,w,46)
  end
  -- An independently moving, feathered foreground strip creates shallow parallax.
  V.image("assets/backgrounds/"..id.."_foreground.png",x-5+math.sin((time or 0)*.42)*4,y+h-78,w+10,78,1,false)
  rect(x,y,w,h,"dark",.12)
  local c=({crypt={.40,.77,.72},inferno={.98,.37,.14},forge={.98,.68,.32},final={.70,.52,.98}})[id] or UI.colors.gold
  time=time or 0
  -- Two atmospheric planes moving at different speeds; no random game state.
  for i=1,36 do
    local z=i%3+1
    local px=(i*173.7+time*(4+z*9))%w
    local py=y+10+((i*71.3-time*(id=="inferno" and 16 or 5)*z)%(h-16))
    local a=(.12+.10*z)*(.64+.36*math.sin(time*1.8+i))
    rect(px,py,z,z,c,a)
  end
  if id=="crypt" or id=="forge" or id=="final" then
    for i=1,6 do
      local px=((i*251+time*(8+i%2*4))%(w+300))-150
      UI.color(c,.025);g.circle("fill",px,y+h-80+(i%3)*16,78+i%3*12)
    end
  end
  UI.line(0,461,1280,461,"gold",2)
end
function V.shadow(cx,foot,w,opacity)
  -- Pixel-ground contact under sprites, using concentric translucent strips.
  for i=1,3 do rect(cx-w*(.5-i*.055),foot-4+i, w*(1-i*.11),7-i,"dark",(opacity or .30)*i/3) end
end
local sheetQuads={}
V.poses={idle=0,attack=1,defend=2,guard=2,hurt=3,special=4,heal=4,buff=4,charge=4,death=5}
function V.sprite(folder,id,pose,x,y,w,h,color,clock,phase,alpha)
  local base="assets/"..folder.."/"..id
  local index=V.poses[pose] or 0
  local phaseBase=base..((phase or 1)>1 and "_phase"..phase or "")
  local img=UI.image(phaseBase.."_sheet.png") or UI.image(base.."_sheet.png")
  local s=math.min(w,h)
  local dx,dy=x+(w-s)/2,y+h-s
  alpha=alpha or 1
  if img and g.newQuad and img:getWidth()==768 and img:getHeight()==1152 then
    local t=clock or 0
    local frame=index==0 and math.floor(t*4)%4 or math.min(3,math.max(0,math.floor(t*4)))
    local key=index*4+frame;local q=sheetQuads[key]
    if not q then q=g.newQuad(frame*192,index*192,192,192,768,1152);sheetQuads[key]=q end
    UI.color("white",alpha);g.draw(img,q,dx,dy,0,s/192,s/192);UI.color("white")
  else
    local path=phaseBase.."_"..pose..".png"
    if not UI.image(path) then path=base.."_"..pose..".png" end
    if not UI.image(path) then path=phaseBase..".png" end
    if not UI.image(path) then path=base..".png" end
    local im=UI.image(path)
    if im then
      local scale=math.min(w/im:getWidth(),h/im:getHeight())
      UI.color("white",alpha);g.draw(im,x+(w-im:getWidth()*scale)/2,y+h-im:getHeight()*scale,0,scale,scale);UI.color("white")
    else UI.art(path,x,y,w,h,color) end
  end
end
function V.icon(id,x,y,w,h,accent)
  UI.art("assets/ui/"..id..".png",x,y,w,h,accent)
end
function V.badge(icon,x,y,w,h,label,accent)
  UI.panel(x,y,w,h,"panel")
  V.icon(icon,x+4,y+3,h-6,h-6,accent)
  UI.text(label,x+h+1,y+math.max(2,(h-18)/2),w-h-4,"tiny",accent or "white")
end
local rarities={common=1,uncommon=2,rare=3,epic=4,legendary=5,mythic=6}
function V.rarityFrame(x,y,w,h,tier,tone,glow)
  local c=col(tone);local level=rarities[tier] or 1
  if w<h*1.1 and V.image("assets/hud/card_"..tier..".png",x,y,w,h,glow and 1 or .94) then
    if glow then UI.color(c,.30);g.setLineWidth(2);g.rectangle("line",x-1,y-1,w+2,h+2);g.setLineWidth(1) end
    return
  end
  UI.color(c,glow and 1 or .72);g.rectangle("line",x+.5,y+.5,w-1,h-1)
  if level>=2 then UI.color(c,.48);g.rectangle("line",x+3.5,y+3.5,w-7,h-7) end
  local len=5+level*3
  for _,corner in ipairs({{x,y,1,1},{x+w,y,-1,1},{x,y+h,1,-1},{x+w,y+h,-1,-1}}) do
    local xx,yy,sx,sy=corner[1],corner[2],corner[3],corner[4]
    UI.color(c,.93);g.setLineWidth(level>=5 and 3 or 2)
    g.line(xx+sx*2,yy+sy*len,xx+sx*2,yy+sy*2,xx+sx*len,yy+sy*2)
    g.setLineWidth(1)
    if level>=4 then
      UI.color(c,.7)
      local ax,ay=xx+sx*7,yy+sy*7
      g.polygon("fill",ax,ay-3,ax+3,ay,ax,ay+3,ax-3,ay)
    end
  end
  if level>=5 and glow then UI.color(c,.18);g.setLineWidth(3);g.rectangle("line",x-1,y-1,w+2,h+2);g.setLineWidth(1) end
end
-- Portrait cards shared by HUD, inventory, catalog, packs and reward choice.
function V.card(x,y,w,h,c,opt)
  opt=opt or {};local tone=opt.tone or "muted";local compact=h<145
  UI.panel(x,y,w,h,c and "cardpanel" or "dark")
  if not c then
    V.image("assets/hud/card_common.png",x,y,w,h,.28)
    if not V.image("assets/hud/card_back.png",x+4,y+4,w-8,h-8,.65) then
      local cx,cy=x+w/2,y+h/2;UI.color("gold",.26);g.polygon("line",cx,cy-15,cx+11,cy,cx,cy+15,cx-11,cy)
      g.circle("line",cx,cy,7)
    end
    return
  end
  local small=h<210;local pad=compact and 5 or 10;local ah=h*(small and .47 or .54)
  V.image("assets/cards/"..c.id..".png",x+pad,y+pad,w-pad*2,ah-pad,opt.locked and .42 or 1,true,.48)
  UI.color("dark",.91);g.rectangle("fill",x+pad,y+ah,w-pad*2,h-ah-pad)
  V.rarityFrame(x,y,w,h,c.tier,tone,opt.glow)
  local titleFont=compact and "micro" or h>270 and "medium" or "small"
  UI.fitted(opt.name or c.id,x+pad+2,y+ah+2,w-pad*2-4,titleFont,tone,"center")
  local line1=compact and (y+ah+17) or small and y+ah+22 or y+ah+32
  if opt.rule then UI.fitted(opt.rule,x+pad+1,line1,w-pad*2-2,compact and "xs" or "tiny","white","center") end
  if opt.effect then
    if compact or small then UI.fitted(opt.effect,x+pad+1,line1+(compact and 12 or 16),w-pad*2-2,compact and "xs" or "micro","white","center")
    else UI.text(opt.effect,x+pad+2,line1+19,w-pad*2-4,"tiny","white","center") end
  end
  if opt.footer then UI.fitted(opt.footer,x+pad,y+h-(compact and 13 or 25),w-pad*2,compact and "xs" or "tiny","gold","center") end
  if opt.glow then UI.color(tone,.14);g.rectangle("fill",x+4,y+4,w-8,h-8) end
end
function V.medallion(path,x,y,size,accent,dim,selected)
  UI.color("dark");g.circle("fill",x+size/2,y+size/2,size/2)
  if g.stencil and g.setStencilTest then
    g.stencil(function() g.circle("fill",x+size/2,y+size/2,size*.40) end,"replace",1)
    g.setStencilTest("greater",0)
    V.image(path,x+4,y+4,size-8,size-8,dim and .31 or 1,true)
    g.setStencilTest()
  else V.image(path,x+5,y+5,size-10,size-10,dim and .31 or 1,true) end
  if not V.image("assets/hud/medallion.png",x,y,size,size,dim and .56 or 1) then
    UI.color(accent or "gold",dim and .4 or 1);g.setLineWidth(2);g.circle("line",x+size/2,y+size/2,size/2-1);g.setLineWidth(1)
  end
  if selected then UI.color(accent or "gold",.9);g.setLineWidth(2);g.circle("line",x+size/2,y+size/2,size/2+1);g.setLineWidth(1) end
end
function V.crystal(x,y,w,h,on,tone,phase)
  local cx=x+w/2
  local c=on and (tone or "blue") or "muted"
  UI.color("dark",.85);g.polygon("fill",cx,y-1,x+w+1,y+h*.32,x+w*.75,y+h*.85,cx,y+h+1,x+w*.24,y+h*.85,x-1,y+h*.32)
  UI.color(c,on and .88 or .18);g.polygon("fill",cx,y,x+w,y+h*.30,x+w*.73,y+h*.83,cx,y+h,x+w*.27,y+h*.83,x,y+h*.30)
  UI.color("white",on and (.32+.13*math.sin(phase or 0)) or .08);g.polygon("fill",cx,y,x+w*.45,y+h*.31,x+w*.27,y+h*.83,x,y+h*.30)
  UI.color(c,on and .98 or .37);g.polygon("line",cx,y,x+w,y+h*.30,x+w*.73,y+h*.83,cx,y+h,x+w*.27,y+h*.83,x,y+h*.30)
end
function V.dieShadow(x,y,r,alpha)
  V.shadow(x,y,r*1.7,alpha)
end
function V.sparks(cx,cy,t,duration,c,count,large)
  local f=math.max(0,math.min(1,t/duration))
  if f>=1 then return end
  local n=count or 14
  for i=1,n do
    local angle=i*2*pi/n+.17*(i%3)
    local dist=(20+(i*17)%40)*f*(large and 2.4 or 1.4)
    local px=cx+math.cos(angle)*dist;local py=cy+math.sin(angle)*dist+30*f*f
    UI.color(c,(1-f)*.9)
    g.rectangle("fill",px,py,i%4+2,i%4+2)
  end
end
function V.packTear(x,y,w,h,f)
  local img=UI.image("assets/packs/sealed_pack.png")
  f=math.min(1,math.max(0,f))
  if img and g.newQuad then
    local iw,ih=img:getWidth(),img:getHeight()
    local left=g.newQuad(0,0,iw/2,ih,iw,ih);local right=g.newQuad(iw/2,0,iw/2,ih,iw,ih)
    local a=1-f*.9
    UI.color("white",a);g.draw(img,left,x-f*95,y+f*35,-f*.40,w/iw,h/ih)
    g.draw(img,right,x+w/2+f*95,y+f*35,f*.40,w/iw,h/ih)
  else UI.art("assets/packs/sealed_pack.png",x,y,w,h,"gold") end
  V.sparks(x+w/2,y+h/2,f,1,"gold",26,true)
end
return V
