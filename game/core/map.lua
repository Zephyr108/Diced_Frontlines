local U=require("game.core.util")
local M={}
-- Five rows, three lanes. A node links only to adjacent lanes, so choices matter.
function M.generate()
  local choices={{"battle","battle","battle"},{"shop","event","battle"},{"battle","elite","multi"},{"rest","shop","event"},{"boss","boss","boss"}}
  local rows={}
  for r=1,5 do
    local types=U.copy(choices[r]); if r>1 and r<5 then U.shuffle(types) end
    rows[r]={}
    for lane=1,3 do
      if (r~=1 and r~=5) or lane==2 then
        rows[r][lane]={row=r,lane=lane,kind=types[lane]}
      end
    end
  end
  return {rows=rows,row=0,lane=2,path={}}
end
function M.available(map,row,lane)
  local node=map.rows[row] and map.rows[row][lane]
  return node~=nil and row==map.row+1 and math.abs(lane-map.lane)<=1
end
function M.choose(map,row,lane)
  if not M.available(map,row,lane) then return nil end
  map.row,map.lane=row,lane
  map.path[row]=lane
  return map.rows[row][lane]
end
return M
