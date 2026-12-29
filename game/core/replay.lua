-- Visual-only replay of one atomically resolved turn. Saved state never includes
-- animation timing or cosmetic RNG; closing the game cannot duplicate an action.
local R={playerDuration=.48,rollDuration=1.05,enemyDuration=1.48,impactTime=1.19,skipDuration=.32,burnDuration=.27}
function R.stages(replay)
 local out={{kind="player",duration=R.playerDuration}}
 for _,e in ipairs(replay.events or {}) do out[#out+1]={kind="enemy",event=e,duration=e.roll and R.enemyDuration or R.skipDuration} end
 if replay.burn then out[#out+1]={kind="burn",duration=R.burnDuration} end
 return out
end
function R.duration(replay)
 local d=0;for _,s in ipairs(R.stages(replay)) do d=d+s.duration end;return d
end
function R.current(anim)
 if not anim or not anim.replay then return nil end
 local t=anim.t
 local stages=anim.stages or R.stages(anim.replay)
 for i,s in ipairs(stages) do
  if t<s.duration or i==#stages then
   return s,i,math.max(0,math.min(s.duration,t))
  end
  t=t-s.duration
 end
end
return R
