local Codec=require("game.core.codec")
local R=require("game.core.run")
local C=require("game.data.content")
local S={}
local function valid(data)
  if type(data)~="table" or data.version~=1 or type(data.profile)~="table" or type(data.profile.flags)~="table" or data.profile.version~=1 or type(data.settings)~="table" then return false end
  for _,k in ipairs({"runs","wins","battles","bestChapter","bestEndless"}) do if type(data.profile[k])~="number" then return false end end
  if data.settings.lang~="pl" and data.settings.lang~="en" then return false end
  if type(data.settings.fullscreen)~="boolean" then return false end
  local r=data.run
  if r then
    if type(r)~="table" or r.version~=1 or type(r.player)~="table" or not C.find(C.classes,r.player.class) or type(r.map)~="table" or type(r.map.rows)~="table" or type(r.map.path)~="table" or type(r.map.row)~="number" or type(r.map.lane)~="number" then return false end
    if r.mode~="campaign" and r.mode~="endless" then return false end
    for _,k in ipairs({"gold","chapter","wins"}) do if type(r[k])~="number" then return false end end
    for _,k in ipairs({"hp","maxhp","atk","def","power","reroll","level","xp"}) do if type(r.player[k])~="number" then return false end end
    if type(r.player.items)~="table" or type(r.player.dice)~="table" or #r.player.dice~=3 then return false end
    for _,die in ipairs(r.player.dice) do if type(die)~="number" or die<1 or die%1~=0 then return false end end
    local screens={map=true,battle=true,shop=true,event=true,rest=true,reward=true,final_gate=true,result=true}
    if not screens[r.screen] then return false end
    if r.screen=="battle" and (type(r.battle)~="table" or type(r.battle.enemies)~="table" or type(r.battle.dice)~="table" or type(r.battle.slots)~="table" or type(r.battle.log)~="table" or r.battle.phase~="assign") then return false end
    if r.screen=="shop" and (type(r.shop)~="table" or type(r.shop.items)~="table" or type(r.shop.sold)~="table") then return false end
    if r.screen=="reward" and type(r.reward)~="table" then return false end
  end
  return true
end
S.valid=valid
local function read(path)
  local bytes=love.filesystem.read(path); local d=Codec.decode(bytes)
  if valid(d) then return d,bytes end
end
function S.load()
  return read("progress.df2") or read("progress.backup.df2") or {version=1,profile=R.profile(),settings={lang="en",fullscreen=false}}
end
function S.write(data)
  local ok,encoded=pcall(Codec.encode,data)
  if not ok or not valid(data) then return false end
  local _,old=read("progress.df2")
  if old and not love.filesystem.write("progress.backup.df2",old) then return false end
  return love.filesystem.write("progress.df2",encoded)==true
end
return S
