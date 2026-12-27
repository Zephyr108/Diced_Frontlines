local U={}
local RNG=require("game.core.rng")
local active
function U.random(a,b)
  if active then return RNG.next(active,a,b) end
  return b and math.random(a,b) or math.random(a)
end
function U.withRun(r,fn,...)
  local prev=active;active=r.rng and r or prev
  local ok,a,b,c=pcall(fn,r,...)
  active=prev
  if not ok then error(a,0) end
  return a,b,c
end
function U.copy(v)
  if type(v)~="table" then return v end
  local t={}
  for k,x in pairs(v) do t[k]=U.copy(x) end
  return t
end
function U.clamp(v,a,b) return math.max(a,math.min(b,v)) end
function U.choice(list) return list[U.random(#list)] end
function U.upgradeDie(dice,n)
  local i=1
  for j=2,#dice do if dice[j]<dice[i] then i=j end end
  dice[i]=math.max(dice[i],n)
end
function U.heal(p,n) local before=p.hp; p.hp=math.min(p.maxhp,p.hp+n); return p.hp-before end
function U.shuffle(list)
  for i=#list,2,-1 do local j=U.random(i); list[i],list[j]=list[j],list[i] end
end
return U
