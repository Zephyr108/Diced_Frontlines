local C=require("game.data.content")
local U=require("game.core.util")
local T={slots=5}
function T.owns(p,id)
  for _,v in ipairs(p.trinkets or {}) do if v==id then return true end end
  return false
end
function T.bonus(p,stat)
  local total=0
  for _,id in ipairs(p.trinkets or {}) do
    local entry=C.find(C.trinkets,id)
    if entry then
      if entry.stat==stat then total=total+entry.amount end
      if entry.curseStat==stat then total=total+entry.curseAmount end
    end
  end
  return total
end
function T.available(p,excludeCursed)
  local list={}
  for _,t in ipairs(C.trinkets) do if not T.owns(p,t.id) and (not t.unlock or (p.unlocks or {})[t.unlock]) and not (excludeCursed and t.cursed) then list[#list+1]=t end end
  return list
end
function T.add(p,id)
  local t=C.find(C.trinkets,id)
  if not t or (t.unlock and not (p.unlocks or {})[t.unlock]) or #p.trinkets>=T.slots or T.owns(p,id) then return false end
  p.trinkets[#p.trinkets+1]=id
  local delta=(t.stat=="maxhp" and t.amount or 0)+(t.curseStat=="maxhp" and t.curseAmount or 0)
  p.maxhp=math.max(1,p.maxhp+delta)
  if delta>0 then U.heal(p,delta) else p.hp=math.min(p.hp,p.maxhp) end
  return true
end
-- Called only by the explicit purification event.
function T.remove(p,index)
  local id=p.trinkets[index]; if not id then return nil end
  local t=C.find(C.trinkets,id)
  table.remove(p.trinkets,index)
  local delta=(t.stat=="maxhp" and t.amount or 0)+(t.curseStat=="maxhp" and t.curseAmount or 0)
  p.maxhp=math.max(1,p.maxhp-delta);p.hp=math.min(p.hp,p.maxhp)
  return id
end
return T
