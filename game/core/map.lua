local M={}
-- A compulsory central mini-boss makes every legal route include exactly one.
-- First battle is guaranteed, but displayed as unknown until visited.
local function mystery()
  return {kind="unknown"}
end
function M.generate()
  local rows={{[2]={kind="battle"}},{mystery(),mystery(),mystery()},{mystery(),mystery(),mystery()},{[2]={kind="elite"}},{mystery(),mystery(),mystery()},{mystery(),mystery(),mystery()},{[2]={kind="boss"}}}
  for _,row in ipairs({3,6}) do rows[row][2]={kind="shop"} end
  for r,row in ipairs(rows) do for lane,n in pairs(row) do n.row=r;n.lane=lane end end
  return {rows=rows,row=0,lane=2,path={},fightStreak=0}
end
function M.available(map,row,lane)
  local node=map.rows[row] and map.rows[row][lane]
  return node~=nil and row==map.row+1 and math.abs(lane-map.lane)<=1
end
function M.visible(map,row,lane)
  local n=map.rows[row][lane]
  if map.path[row]==lane or n.kind=="shop" or n.kind=="elite" or n.kind=="boss" then return n.kind end
  return "unknown"
end
function M.choose(map,row,lane)
  if not M.available(map,row,lane) then return nil end
  local n=map.rows[row][lane]
  if n.kind=="unknown" then
    local roll=math.random(100)
    -- Avoid a third consecutive regular encounter; mini-bosses are explicit.
    if (map.fightStreak or 0)>=2 then
      n.kind=roll<=62 and "event" or roll<=87 and "rest" or "treasure"
    else
      n.kind=roll<=45 and "battle" or roll<=60 and "multi" or roll<=85 and "event" or roll<=95 and "rest" or "treasure"
    end
  end
  if n.kind=="battle" or n.kind=="multi" then map.fightStreak=(map.fightStreak or 0)+1 else map.fightStreak=0 end
  map.row,map.lane=row,lane;map.path[row]=lane
  return n
end
return M
