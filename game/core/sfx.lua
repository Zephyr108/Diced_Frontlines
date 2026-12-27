local S={sources={}}
function S.play(id,settings)
  if not settings.sound or not love.audio then return end
  if not S.sources[id] then
    local ok,src=pcall(love.audio.newSource,"assets/audio/"..id..".wav","static")
    if not ok then return end;S.sources[id]=src
  end
  local s=S.sources[id];s:stop();s:setVolume(.65);s:play()
end
return S
