local C=require("game.data.content")
local K={}
K.slots=3
K.chances={common=.25,rare=.32,epic=.40}
-- Every card has an explicit, contiguous set of faces, adapted to the fixed class die.
-- Small dice activate more frequently; scale potency down to prevent d1 farming.
function K.rule(card,sides)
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
function K.effects(p,roll)
  local out={damage=0,pierce=0,guard=0,heal=0,triggered={}}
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
