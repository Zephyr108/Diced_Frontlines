-- Status values are integral, bounded and do not stack across turns.
-- A new application refreshes duration and retains the stronger potency.
local S={order={"poison","burn","bleed"},duration={poison=3,burn=2,bleed=2}}
function S.apply(e,id,amount)
  if amount<=0 or e.hp<=0 then return end
  e.status=e.status or {}
  local old=e.status[id]
  e.status[id]={amount=math.max(amount,old and old.amount or 0),turns=S.duration[id]}
end
function S.tick(e,id)
  local s=e.status and e.status[id]
  if not s or e.hp<=0 then return 0 end
  local dmg=math.min(e.hp,s.amount)
  e.hp=e.hp-dmg;s.turns=s.turns-1
  if s.turns<=0 then e.status[id]=nil end
  return dmg
end
return S
