local C=require("game.data.content")
local U=require("game.core.util")
local K={}
K.slots=6
K.chances={common=.20,uncommon=.24,rare=.28,epic=.33,legendary=.37,mythic=.40}
K.order={"common","uncommon","rare","epic","legendary","mythic"}
K.weights={{45,28,15,8,3,1},{35,27,19,12,6,1},{25,25,22,17,8,3}}
-- Every card has an explicit, contiguous set of faces, adapted to the fixed class die.
-- Small dice activate more frequently; scale potency down to compensate rounding.
function K.rule(card,sides)
  if card.effect=="special" then return {first=sides,last=sides,amount=card.amount} end
  local rate=K.chances[card.tier]
  local count=math.max(1,math.floor(sides*rate+.5))
  local first=1
  if card.band=="mid" then first=math.floor((sides-count)/2)+1
  elseif card.band=="high" then first=sides-count+1 end
  local amount=math.max(1,math.floor(card.amount*math.min(1,rate/(count/sides))+.5))
  return {first=first,last=first+count-1,amount=amount}
end
function K.triggers(card,sides,value)
  local r=K.rule(card,sides)
  return value>=r.first and value<=r.last,r.amount
end
function K.owns(p,id)
  for _,v in ipairs(p.cards) do if v==id then return true end end
  return false
end
function K.faces(rule)
  if rule.first==rule.last then return tostring(rule.first) end
  return tostring(rule.first).."–"..rule.last
end
function K.pool(p,minTier)
  local pool={}
  for _,card in ipairs(C.cards) do if not K.owns(p,card.id) and (not card.unlock or (p.unlocks or {})[card.unlock]) then
    local rank=1;for i,tier in ipairs(K.order) do if card.tier==tier then rank=i;break end end
    if rank>=(minTier or 1) then pool[#pool+1]=card end
  end end
  return pool
end
function K.draw(pool,chapter)
  if #pool==0 then return nil end
  local weights=K.weights[math.min(3,chapter)]
  local buckets,total={},0
  for i,tier in ipairs(K.order) do
    local candidates={}
    for j,c in ipairs(pool) do if c.tier==tier then candidates[#candidates+1]=j end end
    if #candidates>0 then buckets[#buckets+1]={indices=candidates,weight=weights[i]};total=total+weights[i] end
  end
  local n=U.random(total)
  for _,bucket in ipairs(buckets) do
    n=n-bucket.weight
    if n<=0 then return table.remove(pool,bucket.indices[U.random(#bucket.indices)]) end
  end
end
function K.add(p,id,replaceIndex)
  local c=C.find(C.cards,id)
  if not c or (c.unlock and not (p.unlocks or {})[c.unlock]) or K.owns(p,id) then return false end
  if #p.cards>=K.slots then
    if type(replaceIndex)~="number" or replaceIndex%1~=0 or not p.cards[replaceIndex] then return false end
    p.cards[replaceIndex]=id
  else p.cards[#p.cards+1]=id end
  return true
end
function K.effects(p,roll)
  local out={damage=0,pierce=0,guard=0,heal=0,poison=0,burn=0,bleed=0,lifesteal=0,poisonAmp=0,burnAmp=0,bleedAmp=0,guardstrike=0,special=0,triggered={}}
  for _,id in ipairs(p.cards) do
    local card=C.find(C.cards,id)
    if card then
      local active,amount=K.triggers(card,p.die,roll)
      if active then
        out[card.effect]=out[card.effect]+amount
        out.triggered[#out.triggered+1]={id=id,effect=card.effect,amount=amount}
      end
    end
  end
  return out
end
return K
