local C=require("game.data.content")
local A={}
function A.metric(profile,key) return profile[key] or 0 end
function A.unlocked(profile,skin)
  return not skin.metric or A.metric(profile,skin.metric)>=skin.goal
end
function A.skin(data)
  local skin=C.find(C.skins,data.settings.skin or "default")
  if skin and A.unlocked(data.profile,skin) then return skin end
  return C.skins[1]
end
function A.equip(data,id)
  local skin=C.find(C.skins,id)
  if not skin or not A.unlocked(data.profile,skin) then return false end
  data.settings.skin=id; return true
end
return A
