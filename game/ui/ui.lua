local UI={W=1280,H=720,buttons={},focus=0,images={}}
local g=love.graphics
UI.colors={
  bg={.023,.024,.027}, trinket={.115,.085,.057}, cardpanel={.050,.066,.081}, panel={.067,.064,.061}, raised={.135,.112,.080}, border={.42,.335,.20},
  white={.93,.91,.85}, muted={.61,.64,.68}, gold={.96,.76,.43}, red={.83,.34,.34},
  green={.38,.71,.56}, blue={.39,.65,.82}, dark={.021,.02,.031}
}
function UI.init()
  UI.fonts={}
  local fonts={xs={10,false},micro={12,false},tiny={14,false},small={16,false},body={19,false},medium={22,true,"serif"},heading={30,true,"serif"},title={44,true,"serif"},hero={62,true,"serif"}}
  for k,v in pairs(fonts) do
    local file="assets/fonts/"..(v[3] and "DejaVuSerif-Bold.ttf" or (v[2] and "DejaVuSans-Bold.ttf" or "DejaVuSans.ttf"))
    UI.fonts[k]=love.filesystem.getInfo(file) and g.newFont(file,v[1]) or g.newFont(v[1])
  end
  g.setDefaultFilter("nearest","nearest")
end
function UI.color(c,a)
  local v=type(c)=="table" and c or UI.colors[c] or UI.colors.white
  g.setColor(v[1],v[2],v[3],a or v[4] or 1)
end
function UI.rect(x,y,w,h,c,mode)
  UI.color(c); g.rectangle(mode or "fill",x,y,w,h,2,2)
end
function UI.text(s,x,y,w,font,c,align)
  g.setFont(UI.fonts[font or "body"]); UI.color(c or "white")
  g.printf(tostring(s),x,y,w,align or "left")
end
function UI.line(x,y,x2,y2,c,thickness)
  UI.color(c or "border"); g.setLineWidth(thickness or 1); g.line(x,y,x2,y2); g.setLineWidth(1)
end
-- Nine-slice texture skins; preserve corners even on wide panels or thin buttons.
local quadCache={}
function UI.skin(id,x,y,w,h,tint,alpha)
  local img=UI.image("assets/hud/"..id..".png")
  if not img or not g.newQuad then return false end
  local iw,ih=img:getWidth(),img:getHeight()
  if iw<8 or ih<8 then return false end
  local sx,sy=math.floor(iw*.16),math.floor(ih*.24)
  local bx,by=math.min(12,w*.25),math.min(12,h*.25)
  local xs,ys={0,sx,iw-sx,iw},{0,sy,ih-sy,ih}
  local dx,dy={x,x+bx,x+w-bx,x+w},{y,y+by,y+h-by,y+h}
  local key=id..":"..iw..":"..ih
  if not quadCache[key] then
    local q={}
    for j=1,3 do for i=1,3 do q[(j-1)*3+i]=g.newQuad(xs[i],ys[j],xs[i+1]-xs[i],ys[j+1]-ys[j],iw,ih) end end
    quadCache[key]=q
  end
  UI.color(tint or "white",alpha or 1)
  for j=1,3 do for i=1,3 do
    g.draw(img,quadCache[key][(j-1)*3+i],dx[i],dy[j],0,(dx[i+1]-dx[i])/(xs[i+1]-xs[i]),(dy[j+1]-dy[j])/(ys[j+1]-ys[j]))
  end end
  UI.color("white")
  return true
end
function UI.panel(x,y,w,h,c)
  UI.rect(x,y,w,h,c or "panel")
  if w>=35 and h>=23 and UI.skin("panel",x,y,w,h,nil,.89) then
    if c=="raised" then UI.color("gold",.07);g.rectangle("fill",x+5,y+5,w-10,h-10) end
    return
  end
  UI.rect(x,y,w,h,"border","line")
  UI.color({.68,.54,.32},.32);g.rectangle("fill",x+2,y+2,math.max(0,w-4),2)
  if w>40 and h>28 then
    UI.color({.72,.55,.31},.65)
    for _,a in ipairs({{x+3,y+3,1,1},{x+w-3,y+3,-1,1},{x+3,y+h-3,1,-1},{x+w-3,y+h-3,-1,-1}}) do
      g.line(a[1]+a[3]*8,a[2],a[1],a[2],a[1],a[2]+a[4]*8)
    end
  end
end
function UI.fitted(s,x,y,w,font,c,align)
  local order={hero="title",title="heading",heading="medium",medium="body",body="small",small="tiny",tiny="micro",micro="xs"}
  local k=font or "body";local f=UI.fonts[k]
  while f and f.getWidth and f:getWidth(tostring(s))>w and order[k] do k=order[k];f=UI.fonts[k] end
  s=tostring(s)
  if f and f.getWidth and f:getWidth(s)>w then
    local clipped=s
    while #clipped>0 and f:getWidth(clipped.."…")>w do local nextText=clipped:gsub("[\1-\127\194-\244][\128-\191]*$","");if nextText==clipped then break end;clipped=nextText end
    s=clipped.."…"
  end
  UI.text(s,x,y,w,k,c,align)
end
function UI.hover(x,y,w,h)
  local mx,my=UI.coords(love.mouse.getPosition());return mx>=x and mx<=x+w and my>=y and my<=y+h
end
function UI.bar(x,y,w,h,value,max,c)
  UI.rect(x,y,w,h,"dark")
  if value>0 then
    local barW=w*math.max(0,math.min(1,value/max))
    UI.rect(x,y,barW,h,c or "green")
    UI.color("white",.14);g.rectangle("fill",x+1,y+1,math.max(0,barW-2),math.min(3,h-1))
  end
  UI.rect(x,y,w,h,"border","line")
end
function UI.transform()
  local w,h=g.getDimensions()
  local scale=math.min(w/UI.W,h/UI.H)
  return scale,(w-UI.W*scale)/2,(h-UI.H*scale)/2
end
function UI.coords(x,y)
  local s,ox,oy=UI.transform(); return (x-ox)/s,(y-oy)/s
end
function UI.begin()
  UI.buttons={}
  g.clear(.018,.021,.03)
  local s,ox,oy=UI.transform()
  if g.setScissor then g.setScissor(ox,oy,UI.W*s,UI.H*s) end
  g.push(); g.translate(ox,oy); g.scale(s)
  UI.rect(0,0,UI.W,UI.H,"bg")
end
function UI.finish() g.pop();if g.setScissor then g.setScissor() end; UI.color("white") end
function UI.image(path)
  if UI.images[path]==nil then
    if love.filesystem.getInfo(path) then
      local ok,img=pcall(g.newImage,path)
      UI.images[path]=ok and img or false
      if ok and img.setFilter then local filter=path:find("assets/hud/",1,true) and "linear" or "nearest";img:setFilter(filter,filter) end
    else UI.images[path]=false end
  end
  return UI.images[path]
end
function UI.background(id)
  local image=UI.image("assets/backgrounds/"..id..".png")
  if image then
    UI.color("white"); g.draw(image,0,0,0,UI.W/image:getWidth(),UI.H/image:getHeight())
    UI.color("bg",.75); g.rectangle("fill",0,0,UI.W,UI.H)
  else
    for i=0,8 do
      UI.color({.10,.13,.20},.12)
      g.polygon("fill",i*180-210,0,i*180-50,0,i*180+230,UI.H,i*180+70,UI.H)
    end
  end
end
function UI.art(path,x,y,w,h,accent)
  local image=UI.image(path)
  if image then
    UI.color("white")
    local scale=math.min(w/image:getWidth(),h/image:getHeight())
    g.draw(image,x+(w-image:getWidth()*scale)/2,y+(h-image:getHeight()*scale)/2,0,scale,scale)
  else
    -- Intentionally neutral, pixel-style replacement marker; no texture is required.
    local s=math.min(w,h)/9; local ox=x+w/2; local oy=y+h/2
    UI.color(accent or "gold",.2); g.rectangle("fill",ox-3*s,oy-3*s,6*s,6*s)
    UI.color(accent or "gold",.85)
    g.rectangle("fill",ox-s,oy-3*s,2*s,2*s)
    g.rectangle("fill",ox-2*s,oy-s,4*s,3*s)
    g.rectangle("fill",ox-3*s,oy-s,s,2*s); g.rectangle("fill",ox+2*s,oy-s,s,2*s)
    g.rectangle("fill",ox-2*s,oy+2*s,s,2*s); g.rectangle("fill",ox+s,oy+2*s,s,2*s)
  end
end
function UI.hit(x,y,w,h,action,key,disabled)
  local idx=#UI.buttons+1
  UI.buttons[idx]={x=x,y=y,w=w,h=h,action=action,key=key,disabled=disabled}
  local mx,my=UI.coords(love.mouse.getPosition())
  local hover=mx>=x and mx<=x+w and my>=y and my<=y+h
  return not disabled and (hover or UI.focus==idx)
end
function UI.button(label,x,y,w,h,action,key,opts)
  opts=opts or {}
  local hover=UI.hit(x,y,w,h,action,key,opts.disabled)
  UI.rect(x,y,w,h,opts.disabled and "panel" or (hover and "raised" or (opts.selected and "raised" or opts.primary and {.19,.12,.075} or "panel")))
  if not UI.skin("button",x,y,w,h,opts.disabled and {.48,.48,.48} or (hover or opts.selected or opts.primary) and {1,.94,.77} or {.75,.75,.73}) then
    UI.panel(x,y,w,h,hover and "raised" or "panel")
  end
  UI.rect(x+1,y+1,w-2,h-2,opts.disabled and "border" or ((hover or opts.selected or opts.primary) and "gold" or "border"),"line")
  if opts.primary and not opts.disabled then UI.color("gold",.08+.04*math.sin((love.timer and love.timer.getTime and love.timer.getTime() or 0)*3));g.rectangle("fill",x+5,y+5,w-10,h-10) end
  local font=opts.font or "body"
  local fh=UI.fonts[font] and UI.fonts[font].getHeight and UI.fonts[font]:getHeight() or (font=="small" and 19 or 24)
  UI.fitted(label,x+5,y+math.max(1,(h-fh)/2),w-10,font,opts.disabled and "muted" or (opts.primary and "gold" or "white"),"center")

end
function UI.click(x,y)
  x,y=UI.coords(x,y)
  for i=#UI.buttons,1,-1 do
    local b=UI.buttons[i]
    if not b.disabled and x>=b.x and x<=b.x+b.w and y>=b.y and y<=b.y+b.h then b.action(); return true end
  end
  return false
end
function UI.key(key)
  if key=="tab" or key=="left" or key=="right" or key=="up" or key=="down" then
    local step=(key=="left" or key=="up") and -1 or 1
    if #UI.buttons==0 then return end
    for _=1,#UI.buttons do
      UI.focus=(UI.focus-1+step)%#UI.buttons+1
      if not UI.buttons[UI.focus].disabled then break end
    end
    return true
  end
  if key=="return" or key=="kpenter" then
    local b=UI.buttons[UI.focus]; if b and not b.disabled then b.action(); return true end
    key="return"
  end
  for _,b in ipairs(UI.buttons) do
    if b.key==key and not b.disabled then b.action(); return true end
  end
end
return UI
