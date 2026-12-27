local U=require("game.core.util")
local M={}
local function lanes(row)
  local list={} for l=1,5 do if row[l] then list[#list+1]=l end end
  return list
end
local function mystery(safe)
  local n=U.random(100)
  if safe then return n<=62 and "event" or n<=87 and "rest" or "treasure" end
  return n<=48 and "battle" or n<=61 and "multi" or n<=85 and "event" or n<=95 and "rest" or "treasure"
end
local function edge(n,to)
  for _,e in ipairs(n.next) do if e.row==to.row and e.lane==to.lane then return end end
  n.next[#n.next+1]={row=to.row,lane=to.lane}
end
function M.generate()
  local depth=U.random(11,12);local middle=6
  local rows={};local total=3
  -- Every path visits start, the single mini-boss and the final chapter boss.
  for r=1,depth do
    rows[r]={}
    if r==1 or r==middle or r==depth then
      rows[r][3]={row=r,lane=3,kind=r==1 and "battle" or r==middle and "elite" or "boss",next={}}
    else
      local count=U.random(3,4)
      -- Occasional wider branches, while keeping total nodes in the 25–40 range.
      if U.random(100)<=20 and depth==11 then count=5 end
      local remaining=(depth-r)-((r<middle) and 1 or 0)-1
      count=math.min(count,40-total-math.max(0,remaining)*3);total=total+count
      local ls={1,2,3,4,5};U.shuffle(ls)
      for i=1,count do
        local lane=ls[i]
        rows[r][lane]={row=r,lane=lane,kind=mystery(r==3 or r==8),next={}}
      end
    end
  end
  -- Always one shop on each half; optional extra stores.
  local shopRows={4,9};if U.random(100)<=50 then shopRows[#shopRows+1]=2 end
  if depth==12 and U.random(100)<=45 then shopRows[#shopRows+1]=10 end
  for _,r in ipairs(shopRows) do local ls=lanes(rows[r]);rows[r][U.choice(ls)].kind="shop" end
  for r=1,depth-1 do
    local current,nextLanes=lanes(rows[r]),lanes(rows[r+1])
    -- Each source has >=1 outgoing and every destination has >=1 incoming.
    for _,l in ipairs(current) do
      local candidates=U.copy(nextLanes)
      table.sort(candidates,function(a,b) local da,db=math.abs(a-l),math.abs(b-l);return da==db and a<b or da<db end)
      edge(rows[r][l],rows[r+1][candidates[1]])
      if #candidates>1 and U.random(100)<=75 then edge(rows[r][l],rows[r+1][candidates[2]]) end
    end
    for _,l in ipairs(nextLanes) do
      local nearest=current[1]
      for _,j in ipairs(current) do if math.abs(j-l)<math.abs(nearest-l) then nearest=j end end
      edge(rows[r][nearest],rows[r+1][l])
    end
  end
  -- Each marked shop is reachable from any node in the preceding column.
  -- Players may still choose a different connected node or take a bypass.
  for _,r in ipairs(shopRows) do
    for _,l in ipairs(lanes(rows[r])) do
      if rows[r][l].kind=="shop" then for _,from in ipairs(lanes(rows[r-1])) do edge(rows[r-1][from],rows[r][l]) end end
    end
  end
  -- Two or three optional forward jumps, never bypass mandatory nodes.
  local shortcuts={2,4,7,9};U.shuffle(shortcuts)
  for i=1,U.random(2,3) do
    local r=shortcuts[i];local a,b=lanes(rows[r]),lanes(rows[r+2])
    edge(rows[r][U.choice(a)],rows[r+2][U.choice(b)])
  end
  return {rows=rows,row=0,lane=3,path={},route={},fightStreak=0,depth=depth,middle=middle}
end
function M.options(map)
  if map.row==0 then return {{row=1,lane=3}} end
  local n=map.rows[map.row] and map.rows[map.row][map.lane]
  return n and n.next or {}
end
function M.available(map,row,lane)
  for _,e in ipairs(M.options(map)) do if e.row==row and e.lane==lane then return true end end
  return false
end
function M.visible(map,row,lane)
  local n=map.rows[row][lane]
  if map.path[row]==lane or n.revealed or n.kind=="shop" or n.kind=="elite" or n.kind=="boss" then return n.kind end
  return "unknown"
end
function M.choose(map,row,lane)
  if not M.available(map,row,lane) then return nil end
  local n=map.rows[row][lane]
  -- Hidden rooms can protect against a third regular fight; revealed rooms never change.
  if not n.revealed and (map.fightStreak or 0)>=2 and (n.kind=="battle" or n.kind=="multi") then n.kind=mystery(true) end
  if n.kind=="battle" or n.kind=="multi" then map.fightStreak=(map.fightStreak or 0)+1 else map.fightStreak=0 end
  map.row,map.lane=row,lane;map.path[row]=lane;map.route[#map.route+1]={row=row,lane=lane}
  return n
end
function M.reveal(map,count)
  local pool={}
  local reachable={}
  local function visit(r,l)
    local key=r..":"..l
    if reachable[key] then return end
    reachable[key]=true
    for _,e in ipairs(map.rows[r][l].next) do visit(e.row,e.lane) end
  end
  for _,e in ipairs(M.options(map)) do visit(e.row,e.lane) end
  for r=map.row+1,#map.rows do for l=1,5 do local n=map.rows[r][l];if n and reachable[r..":"..l] and M.visible(map,r,l)=="unknown" then pool[#pool+1]=n end end end
  U.shuffle(pool);local revealed=math.min(count,#pool)
  for i=1,revealed do pool[i].revealed=true end
  return revealed
end
return M
