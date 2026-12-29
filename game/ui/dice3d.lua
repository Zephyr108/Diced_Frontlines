-- Convex 3D models with engraved UV textures; immutable logical result.
-- Camera looks at +Z, plane Y up. Animation never uses gameplay RNG.
local models=require("game.data.dice_geometry")
local D={duration=1.05,land=.89,models=models}
local images,meshes,trays={},{},{}
local pi=math.pi
local function dot(a,b) return a[1]*b[1]+a[2]*b[2]+a[3]*b[3] end
local function clamp(x) return math.max(0,math.min(1,x)) end
local function rot(x,y,z,a,b)
 local c,s=math.cos(a),math.sin(a);x,z=x*c+z*s,-x*s+z*c
 c,s=math.cos(b),math.sin(b);return x,y*c-z*s,y*s+z*c
end
function D.pose(sides,value,t,enemy)
 local model=assert(models[sides],"unsupported die "..tostring(sides))
 local f=assert(model.faces[value],"invalid die face")
 local a=1-clamp(t/D.land);local ang=a^1.65*pi*(7.4+(value%5)*.24)
 local dir=enemy and -1 or 1
 local function transform(v)
  local x,y,z=dot(v,f.u),dot(v,f.v),dot(v,f.n)
  -- Chosen face points toward camera and upward; digits upright.
  y,z=.82*y+.57236352*z,-.57236352*y+.82*z
  return rot(x,y,z,ang*dir,ang*.69)
 end
 local bounce=math.abs(math.sin(a*pi*3.1))*a*49
 return model,transform,a*dir*91,bounce,t>=D.land
end
local palettes={
 crypt={{.17,.20,.20},{.37,.42,.36},{.095,.12,.12},{.46,.52,.39}},
 inferno={{.23,.105,.07},{.55,.20,.09},{.11,.06,.045},{.91,.37,.09}},
 forge={{.22,.25,.28},{.45,.49,.52},{.12,.15,.18},{.68,.54,.32}},
 final={{.19,.12,.28},{.39,.24,.55},{.075,.05,.13},{.66,.47,.95}}
}
function D.tray(x,y,w,h,biome)
 local g=love.graphics;local p=palettes[biome] or palettes.crypt
 local l,r,top,bot=x-w/2,x+w/2,y-h/2,y+h/2
 -- Optional transparent replacement art from the artist, stable paths.
 local key=biome or "crypt"
 if trays[key]==nil then
  local path="assets/dice/trays/"..key..".png"
  trays[key]=love.filesystem and love.filesystem.getInfo and love.filesystem.getInfo(path) and g.newImage(path) or false
 end
 if trays[key] then
  local tex=trays[key];g.setColor(1,1,1,1);g.draw(tex,l,top,0,w/tex:getWidth(),h/tex:getHeight());return
 end
 g.setColor(0,0,0,.40);g.ellipse("fill",x,y+h*.42,w*.55,h*.29)
 local outer={l+20,top,r-20,top,r,bot-14,r-8,bot,l+8,bot,l,bot-14}
 g.setColor(p[3]);g.polygon("fill",outer);g.setColor(p[2]);g.polygon("fill",l+20,top,r-20,top,r-5,bot-15,l+5,bot-15)
 local inner={l+27,top+8,r-27,top+8,r-22,bot-24,l+22,bot-24}
 g.setColor(p[1]);g.polygon("fill",inner)
 g.setColor(p[3]);g.setLineWidth(2);g.polygon("line",inner)
 -- Inner bevel and lower lip create the depth of a shallow dice bowl.
 g.setColor(p[2][1]*.70,p[2][2]*.70,p[2][3]*.70,1)
 g.polygon("fill",l+20,top+2,l+27,top+8,r-27,top+8,r-20,top+2)
 g.polygon("fill",l+5,bot-15,l+22,bot-24,r-22,bot-24,r-5,bot-15)
 for i=1,36 do
  local sx=l+32+((i*73)%199)/199*(w-64)
  local sy=top+13+((i*37)%71)/71*(h-45)
  g.setColor(p[4][1],p[4][2],p[4][3],.09+(i%3)*.035)
  g.line(sx,sy,sx+(i%4+1)*1.6,sy+(i%5-2)*.55)
 end
 g.setColor(p[4][1],p[4][2],p[4][3],.38)
 -- Deterministic engraved seams, distinct by chapter, not random decoration.
 for i=1,7 do
  local q=l+28+(w-56)*i/8
  if biome=="forge" then g.line(q,top+10,q,bot-25);g.circle("fill",q,bot-8,2.4)
  elseif biome=="inferno" then g.line(q,top+9,q-7,top+25,q+4,top+36)
  elseif biome=="final" then g.line(q-9,y,q,y-8,q+9,y,q,y+8,q-9,y)
  else g.line(q,top+8,q+5,top+18,q-4,top+28) end
 end
 g.setColor(p[4]);g.line(l+8,bot-13,r-8,bot-13);g.line(l+20,top,r-20,top)
 g.setLineWidth(1)
end
local function image(mat)
 if not images[mat] then
  images[mat]=love.graphics.newImage("assets/dice/3d/"..mat..".png")
  if images[mat].setFilter then images[mat]:setFilter("linear","linear") end
 end
 return images[mat]
end
function D.draw(sides,value,x,y,t,material,enemy,scale)
 if not value then return end
 local g=love.graphics;local model,transform,drift,bounce,landed=D.pose(sides,value,t,enemy)
 local radius=(sides==100 and 64 or 54)*(scale or 1)
 local cy=y-bounce*(scale or 1);local cx=x+drift*(scale or 1)
 g.setColor(0,0,0,.35+(landed and .16 or 0));g.ellipse("fill",cx,y+radius*.59,radius*.82,radius*.23)
 local points={};for i,v in ipairs(model.vertices) do local a,b,c=transform(v);local persp=3.9/(3.9-c);points[i]={cx+a*radius*persp,cy-b*radius*persp,c} end
 local visible={}
 for k,f in ipairs(model.faces) do
  local nx,ny,nz=transform(f.n)
  if nz*3.9>dot(model.vertices[f.ids[1]],f.n) then
   local z=0;for _,i in ipairs(f.ids) do z=z+points[i][3] end
   visible[#visible+1]={index=k,face=f,z=z/#f.ids,shade=math.max(.29,math.min(1.13,.53+.44*nz+.27*ny-.15*nx))}
  end
 end
 table.sort(visible,function(a,b)return a.z<b.z end)
 local vs={};local function vertex(k,f,j,shade)
  local p=points[f.ids[j]];local uv=f.uv[j];local ix=(k-1)%10;local iy=math.floor((k-1)/10)
  return {p[1],p[2],(ix+uv[1])/10,(iy+uv[2])/10,math.min(1,shade),math.min(1,shade),math.min(1,shade),1}
 end
 for _,d in ipairs(visible) do
  local f,k=d.face,d.index;local shade=d.shade
  if landed and k==value then shade=math.min(1,shade+.20) end
  for j=2,#f.ids-1 do vs[#vs+1]=vertex(k,f,1,shade);vs[#vs+1]=vertex(k,f,j,shade);vs[#vs+1]=vertex(k,f,j+1,shade) end
 end
 if g.newMesh and #vs>0 then
  -- One textured draw call per die; resize only when visible topology changes.
  local mesh=meshes[#vs]
  if not mesh then mesh=g.newMesh(vs,"triangles","dynamic");meshes[#vs]=mesh else mesh:setVertices(vs) end
  mesh:setTexture(image(material or "default"));g.setColor(1,1,1,1);g.draw(mesh)
 end
 for _,d in ipairs(visible) do
  local f=d.face;local line={}
  for _,i in ipairs(f.ids) do local p=points[i];line[#line+1]=p[1];line[#line+1]=p[2] end
  local selected=landed and d.index==value
  if selected then g.setColor(1,.82,.39,value==sides and .95 or .46);g.setLineWidth(value==sides and 2 or 1.2)
  else g.setColor(.10,.08,.08,.50);g.setLineWidth(.7) end
  g.polygon("line",line)
 end
 g.setLineWidth(1);g.setColor(1,1,1,1)
 return landed
end
return D
