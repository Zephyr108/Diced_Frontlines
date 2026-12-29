-- Real model geometry plus recorded native-style UV mesh API calls.
package.path="./?.lua;"..package.path
local D=require("game.ui.dice3d")
local A=require("game.data.actions")
local R=require("game.core.run")
local B=require("game.core.battle")
local C=require("game.data.content")
local S=require("game.core.save")
local Codec=require("game.core.codec")
local Replay=require("game.core.replay")
local U=require("game.core.util")
local n,meshes,drawn=0,0,0
local function check(x,m) assert(x,m or ("line "..debug.getinfo(2,"l").currentline));n=n+1 end
local function noop()end
local g={}
for _,k in ipairs({"setColor","ellipse","polygon","line","setLineWidth","circle"}) do g[k]=noop end
function g.newImage(path)
 local f=assert(io.open(path,"rb"));local h=f:read(24);f:close()
 check(h:sub(1,8)=="\137PNG\r\n\26\n");check(string.unpack(">I4",h,17)==1120)
 return {path=path,setFilter=noop}
end
local function verify(vs)
 for _,v in ipairs(vs) do
  check(#v==8 and v[1]==v[1] and v[2]==v[2]);check(v[3]>=0 and v[3]<=1 and v[4]>=0 and v[4]<=1)
 end
end
function g.newMesh(vs,mode,usage)
 check(mode=="triangles" and usage=="dynamic");meshes=meshes+1;verify(vs)
 return {vs=vs,setVertices=function(self,new)check(#self.vs==#new);verify(new);self.vs=new end,setTexture=function(self,tex)self.tex=tex end}
end
function g.draw(mesh)check(mesh.tex~=nil);drawn=drawn+1 end
local mem={};love={graphics=g,filesystem={read=function(k)return mem[k]end,write=function(k,v)mem[k]=v;return true end}}
local function dot(a,b)return a[1]*b[1]+a[2]*b[2]+a[3]*b[3]end
local faces=0
for sides,model in pairs(D.models) do
 check(#model.faces==sides);faces=faces+sides
 for value,f in ipairs(model.faces) do
  check(#f.ids>=3 and #f.uv==#f.ids)
  local plane=dot(model.vertices[f.ids[1]],f.n)
  for _,v in ipairs(model.vertices)do check(dot(v,f.n)<plane+1e-6) end
  for i,k in ipairs(f.ids)do check(math.abs(dot(model.vertices[k],f.n)-plane)<1e-6);check(f.uv[i][1]>=0 and f.uv[i][1]<=1 and f.uv[i][2]>=0 and f.uv[i][2]<=1)end
  local _,tf,dx,h,land=D.pose(sides,value,D.land,false);local x,y,z=tf(f.n)
  check(land and dx==0 and h==0 and z>.81 and math.abs(x)<1e-6 and y>.57)
  local _,tf2,dx2,h2=D.pose(sides,value,D.duration,true)
  local x2,y2,z2=tf2(f.n);check(math.abs(x-x2)+math.abs(y-y2)+math.abs(z-z2)<1e-8 and dx2==0 and h2==0)
  for i,other in ipairs(model.faces)do if i~=value then check(dot(f.n,other.n)<.999999)end end
  check(D.draw(sides,value,500,270,D.land,"default",false))
 end
 for _,t in ipairs({0,.15,.4,.7,D.land,D.duration})do
  check(D.draw(sides,sides,500,270,t,"enemy",true)==(t>=D.land))
 end
end
for _,skin in ipairs(C.skins)do D.draw(12,6,0,0,D.duration,skin.id,false) end
D.draw(6,4,0,0,D.duration,"guard",false)
for _,biome in ipairs({"crypt","inferno","forge","final"})do D.tray(500,270,284,112,biome) end
check(D.duration>=.8 and D.duration<=1.2 and Replay.rollDuration==D.duration and Replay.impactTime>Replay.rollDuration)
local caps={};local prof=R.profile();prof.flags.chapter=true;prof.flags.elite=true;prof.flags.campaign=true
local settings={lang="en",fullscreen=false,skin="default",speed=1,sound=true}
for _,c in ipairs(C.classes)do
 local p,r; r=R.new(c.id,"campaign",prof,31);p=r.player;R.startBattle(r,"battle",prof)
 local b=r.battle;local cap=A.energyLimit(c.id);check(not caps[cap]);caps[cap]=true;check(b.energy==0)
 b.enemies[1].hp=9999;b.enemies[1].maxhp=9999;p.hp=9999;p.maxhp=9999
 for _,list in ipairs({A.classes[c.id].skills,A.classes[c.id].learn}) do for _,a in ipairs(list)do check(a.cost>0 and a.cost<=cap) end end
 for i=1,cap+1 do
  local id=A.classes[c.id].basic[1].id
  check(B.selectAction(b,p,id));check(B.roll(b,p));b.roll.attack=math.ceil(p.die/2);b.enemies[1].intentKind="wait";b.enemies[1].intent=0
  check(B.commit(b,p)=="next");check(b.energy==math.min(cap,i*2))
 end
 local free;for _,a in ipairs(A.classes[c.id].skills)do if a.cd==0 then free=a end end
 if not free then for _,a in ipairs(A.classes[c.id].learn)do if a.cd==0 then free=a;p.skills={a.id};break end end end
 check(free~=nil and B.selectAction(b,p,free.id));check(B.roll(b,p));b.roll.attack=math.ceil(p.die/2);b.enemies[1].intentKind="wait";check(B.commit(b,p)=="next");check((b.cooldowns[free.id] or 0)==0)
 R.startBattle(r,"battle",prof);check(r.battle.energy==0)
end
-- Migrate an in-progress v0.8 pending roll with old cooldown values.
local r=R.new("rogue","campaign",prof,91);R.startBattle(r,"battle",prof)
r.battle.energy=3;check(B.selectAction(r.battle,r.player,"flurry"));check(R.beginRoll(r));local value=r.battle.roll.attack
r.version=7;r.battle.cooldowns.flurry=0
mem["progress_v07.df2"]=Codec.encode({version=7,profile=prof,settings=settings,run=r})
local old=mem["progress_v07.df2"];local migrated=S.load()
check(migrated.version==9 and migrated.run.battle.roll.attack==value and migrated.run.version==9)
check(S.write(migrated) and mem["progress_v07.df2"]==old)
check(S.load().run.battle.roll.attack==value)
print("v0.9: "..n.." checks, "..faces.." numbered faces, "..drawn.." mesh draws, "..meshes.." mesh sizes; all class caps and migration validated")
