local C=require("game.data.content")
local U=require("game.core.util")
local B={}
local function add(b,key,args)
  b.log[#b.log+1]={key=key,args=args or {}}
  if #b.log>40 then table.remove(b.log,1) end
end
local function spawn(template,scale,small)
  local e=U.copy(template)
  e.maxhp=math.floor(e.hp*scale*(small and .72 or 1))
  e.hp=e.maxhp
  e.die=math.max(1,math.floor(e.die*(1+(scale-1)*.65)*(small and .75 or 1)))
  e.armor=e.armor+math.floor((scale-1)*2)
  e.intent=0; e.armorBonus=0
  return e
end
local function nextTurn(b,p)
  b.turn=b.turn+1
  b.dice={}; b.slots={}; b.guard=0; b.phase="assign"
  for i,sides in ipairs(p.dice) do
    b.dice[i]={sides=sides,value=math.random(sides)}
  end
  for _,e in ipairs(b.enemies) do
    if e.hp>0 then
      e.intent=math.random(e.die)+1
      if e.trait=="burn" and b.turn%3==0 then e.intent=e.intent+4 end
      if e.trait=="fate" and b.turn%2==0 then e.intent=e.intent+5 end
      e.armorBonus=(e.trait=="fortify" and b.turn%2==0) and 3 or 0
    else e.intent=0 end
  end
  add(b,"turn",{b.turn})
end
function B.new(run,kind)
  local data=C.chapters[(run.chapter-1)%#C.chapters+1]
  local scale=1+math.max(0,run.chapter-3)*.23
  local b={kind=kind,turn=0,enemies={},log={},rerolls=run.player.reroll or 0,target=1}
  if kind=="final" then b.enemies[1]=spawn(C.final,scale,false)
  elseif kind=="boss" then b.enemies[1]=spawn(data.boss,scale,false)
  elseif kind=="elite" then b.enemies[1]=spawn(data.elite,scale,false)
  elseif kind=="multi" then
    b.enemies[1]=spawn(U.choice(data.normal),scale,true)
    b.enemies[2]=spawn(U.choice(data.normal),scale,true)
  else b.enemies[1]=spawn(U.choice(data.normal),scale,false) end
  nextTurn(b,run.player)
  return b
end
function B.selectTarget(b,i)
  if b.phase~="assign" or not b.enemies[i] or b.enemies[i].hp<=0 then return false end
  b.target=i; return true
end
function B.assign(b,slot,die)
  if b.phase~="assign" or not b.dice[die] or not (slot=="attack" or slot=="guard" or slot=="skill") then return false end
  for k,s in pairs(b.slots) do if s.die==die then b.slots[k]=nil end end
  b.slots[slot]={die=die,target=b.target}
  return true
end
function B.unassign(b,slot)
  if b.phase~="assign" or not b.slots[slot] then return false end
  b.slots[slot]=nil; return true
end
function B.reroll(b,i)
  if b.phase~="assign" or b.rerolls<1 or not b.dice[i] then return false end
  for _,s in pairs(b.slots) do if s.die==i then return false end end
  local d=b.dice[i]; d.value=math.random(d.sides); b.rerolls=b.rerolls-1
  return true
end
local function alive(b) for _,e in ipairs(b.enemies) do if e.hp>0 then return true end end return false end
local function target(b,i)
  if b.enemies[i] and b.enemies[i].hp>0 then return b.enemies[i] end
  for _,e in ipairs(b.enemies) do if e.hp>0 then return e end end
end
local function hit(b,e,n,pierce)
  if not e then return 0 end
  local dmg=math.min(e.hp,math.max(0,n-(pierce and 0 or e.armor+e.armorBonus)))
  e.hp=e.hp-dmg
  add(b,"hit",{e.id,dmg})
  return dmg
end
local function skill(b,p,v,e)
  local id=p.class
  local n=v+p.power
  if id=="warrior" then hit(b,e,n+3,false)
  elseif id=="mage" then hit(b,e,n+4,true)
  elseif id=="rogue" then hit(b,e,(v>=5 and v*2 or v)+p.power,false)
  elseif id=="barb" then hit(b,e,(v>=10 and v*2 or v+2)+p.power,false)
  elseif id=="monk" then U.heal(p,math.ceil(n/2)); hit(b,e,n+1,false)
  elseif id=="paladin" then hit(b,e,n+1,false); b.guard=b.guard+3
  elseif id=="ranger" then for _,foe in ipairs(b.enemies) do if foe.hp>0 then hit(b,foe,n,false) end end
  elseif id=="necromancer" then U.heal(p,math.ceil(hit(b,e,n,true)/2))
  end
end
function B.ready(b)
  return b.phase=="assign" and b.slots.attack~=nil and b.slots.guard~=nil and b.slots.skill~=nil
end
function B.commit(b,p)
  if not B.ready(b) then return nil end
  b.phase="resolve"
  local a,g,s=b.slots.attack,b.slots.guard,b.slots.skill
  b.guard=b.dice[g.die].value+p.def
  hit(b,target(b,a.target),b.dice[a.die].value+p.atk,false)
  if alive(b) then skill(b,p,b.dice[s.die].value,target(b,s.target)) end
  if not alive(b) then b.phase="won"; return "won" end
  for _,e in ipairs(b.enemies) do
    if e.hp>0 then
      local blocked=math.min(b.guard,e.intent)
      b.guard=b.guard-blocked
      local dmg=e.intent-blocked; p.hp=math.max(0,p.hp-dmg)
      add(b,"enemyHit",{e.id,dmg,blocked})
      if e.trait=="drain" and dmg>0 then e.hp=math.min(e.maxhp,e.hp+2) end
      if p.hp<=0 then b.phase="lost"; return "lost" end
    end
  end
  nextTurn(b,p)
  if b.enemies[b.target].hp<=0 then for i,e in ipairs(b.enemies) do if e.hp>0 then b.target=i; break end end end
  return "next"
end
return B
