local S={order={"poison","burn","bleed"},control={"stun","weakness","vulnerability","freeze"},all={"poison","burn","bleed","stun","weakness","vulnerability","freeze"},duration={poison=3,burn=2,bleed=2,stun=1,weakness=2,vulnerability=2,freeze=1}}
function S.apply(e,id,amount)
  if amount<=0 or e.hp<=0 or not S.duration[id] then return false end
  -- Bosses cannot be repeatedly hard-disabled. One turn immunity after a hard control.
  if (id=="stun" or id=="freeze") and (e.controlResist or 0)>0 then return false end
  e.status=e.status or {};local old=e.status[id]
  e.status[id]={amount=math.max(amount,old and old.amount or 0),turns=S.duration[id]}
  if (id=="stun" or id=="freeze") and e.isBoss then e.controlResist=3 end
  return true
end
function S.tick(e,id)
  local s=e.status and e.status[id]
  if not s or e.hp<=0 or not ({poison=true,burn=true,bleed=true})[id] then return 0 end
  local dmg=math.min(e.hp,s.amount);e.hp=e.hp-dmg;s.turns=s.turns-1
  if s.turns<=0 then e.status[id]=nil end
  return dmg
end
function S.finishAction(e)
  for _,id in ipairs(S.control) do local s=e.status[id];if s then s.turns=s.turns-1;if s.turns<=0 then e.status[id]=nil end end end
  e.controlResist=math.max(0,(e.controlResist or 0)-1)
end
function S.incoming(e,n)
  if e.status.stun then return 0 end
  if e.status.weakness then n=math.floor(n*.70) end
  if e.status.freeze then n=math.floor(n*.50) end
  return n
end
return S
