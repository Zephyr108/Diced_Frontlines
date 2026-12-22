local U={}
function U.copy(v)
  if type(v)~="table" then return v end
  local t={}
  for k,x in pairs(v) do t[k]=U.copy(x) end
  return t
end
function U.clamp(v,a,b) return math.max(a,math.min(b,v)) end
function U.choice(list) return list[math.random(#list)] end
function U.upgradeDie(dice,n)
  local i=1
  for j=2,#dice do if dice[j]<dice[i] then i=j end end
  dice[i]=math.max(dice[i],n)
end
function U.heal(p,n) local before=p.hp; p.hp=math.min(p.maxhp,p.hp+n); return p.hp-before end
function U.shuffle(list)
  for i=#list,2,-1 do local j=math.random(i); list[i],list[j]=list[j],list[i] end
end
return U
