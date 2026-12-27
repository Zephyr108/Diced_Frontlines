local C=require("game.data.content")
local U=require("game.core.util")
local Trinkets=require("game.core.trinkets")
local Cards=require("game.core.cards")
local Map=require("game.core.map")
local E={}
function E.new(r)
  local chapter=C.chapters[((r and r.chapter or 1)-1)%#C.chapters+1].id
  local pool={}
  for _,e in ipairs(C.events) do if not e.chapter or e.chapter==chapter then pool[#pool+1]=e end end
  return {id=U.choice(pool).id}
end
function E.bounds(sides)
  return {{first=1,last=math.floor(sides/3)},{first=math.floor(sides/3)+1,last=math.floor(sides*2/3)},{first=math.floor(sides*2/3)+1,last=sides}}
end
function E.band(sides,roll)
  local bands=E.bounds(sides)
  for i,b in ipairs(bands) do if roll>=b.first and roll<=b.last then return i end end
end
function E.roll(r,profile,maxPower)
  if r.screen~="event" or not r.event or r.event.roll then return false end
  local p,e=r.player,r.event
  local def=C.find(C.events,e.id); if not def then return false end
  e.roll=U.random(p.die); e.band=E.band(p.die,e.roll)
  local outcome=def.outcomes[e.band]; local kind,amount=outcome.kind,outcome.amount
  if kind=="hurt" then amount=math.min(amount,p.hp-1);p.hp=p.hp-amount
  elseif kind=="heal" then amount=U.heal(p,amount)
  elseif kind=="gold" then r.gold=r.gold+amount
  elseif kind=="losegold" then amount=math.min(amount,r.gold);r.gold=r.gold-amount
  elseif kind=="atk" then p.atk=p.atk+amount
  elseif kind=="power" then amount=math.min(amount,maxPower-p.power);p.power=p.power+amount
  elseif kind=="trinket" then
    local options=Trinkets.available(p,true)
    if #p.trinkets<Trinkets.slots and #options>0 then
      local item=U.choice(options); Trinkets.add(p,item.id);e.trinket=item.id
    else kind="gold";amount=18;r.gold=r.gold+amount end
  elseif kind=="reveal" then amount=Map.reveal(r.map,amount)
  elseif kind=="card" or kind=="swapcard" then
    local card=Cards.draw(Cards.pool(p),r.chapter)
    if card and (kind=="swapcard" or #p.cards<Cards.slots) then
      local slot=kind=="swapcard" and #p.cards>0 and U.random(#p.cards) or nil
      if slot then e.oldCard=p.cards[slot];p.cards[slot]=card.id
      else Cards.add(p,card.id) end
      e.card=card.id
    else kind="gold";amount=18;r.gold=r.gold+amount end
  elseif kind=="remove" then
    if #p.trinkets==0 then kind="heal";amount=U.heal(p,12) end
  end
  e.outcome={kind=kind,amount=amount}
  profile.events=(profile.events or 0)+1
  return true
end
function E.finish(r,choice)
  if r.screen~="event" or not r.event or not r.event.roll then return false end
  if r.event.outcome.kind=="remove" then
    if choice~=0 and not Trinkets.remove(r.player,choice) then return false end
  elseif choice~=nil then return false end
  r.event=nil;r.screen="map";return true
end
return E
