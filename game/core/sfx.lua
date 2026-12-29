local S={sources={}}
function S.play(id,settings)
  if not settings.sound or not love.audio then return end
  if not S.sources[id] then
    local ok,src=pcall(love.audio.newSource,"assets/audio/"..id..".wav","static")
    if not ok then return end;S.sources[id]=src
  end
  local s=S.sources[id];s:stop();s:setVolume(.65);if s.setPitch then s:setPitch(settings.speed or 1) end;s:play()
end
local material={default="metal",ember="stone",ivory="bone",violet="crystal",obsidian="obsidian",aurora="crystal",jade="stone",crimson="obsidian",storm="metal",guard="metal",enemy="stone"}
function S.dice(mat,settings) S.play("dice_"..(material[mat] or "stone"),settings) end
return S
