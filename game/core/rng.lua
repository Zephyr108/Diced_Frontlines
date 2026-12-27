-- Park-Miller PRNG: integer arithmetic exact in both LuaJIT double and Lua 5.4.
local R={mod=2147483647}
function R.seed(value)
  if value==nil or tostring(value)=="" then return math.random(1,R.mod-1) end
  local s=tostring(value)
  local n=tonumber(s)
  if n and n%1==0 and n>=1 and n<R.mod then return n end
  local hash=1
  for i=1,#s do hash=(hash*131+s:byte(i))%(R.mod-1) end
  return hash+1
end
function R.next(state,a,b)
  state.rng=(state.rng*16807)%R.mod
  if not b then b=a;a=1 end
  return a+math.floor((state.rng-1)/(R.mod-1)*(b-a+1))
end
return R
