local C=require("game.data.content")
local U=require("game.core.util")
local Map=require("game.core.map")
local Battle=require("game.core.battle")
local R={}
function R.profile()
  return {version=1,flags={},runs=0,wins=0,battles=0,bestChapter=0,bestEndless=0}
end
function R.unlocked(entry,profile)
  return not entry.unlock or profile.flags[entry.unlock]==true
end
function R.new(classID,mode,diceID,profile)
  local c=C.find(C.classes,classID)
  local d=C.find(C.diceUnlocks,diceID)
  if not c or not d or not R.unlocked(c,profile) or not R.unlocked(d,profile) or (mode~="campaign" and mode~="endless") then return nil end
  local p={class=c.id,hp=c.hp,maxhp=c.hp,dice=U.copy(c.dice),atk=c.atk,def=c.def,power=0,reroll=0,level=1,xp=0,items={}}
  if d.sides then U.upgradeDie(p.dice,d.sides) end
  profile.runs=profile.runs+1
  return {version=1,mode=mode,chapter=1,screen="map",map=Map.generate(),gold=20,wins=0,player=p}
end
function R.startBattle(r,kind)
  r.battle=Battle.new(r,kind); r.screen="battle"
end
local function shop(r,profile)
  local eligible={}
  for _,item in ipairs(C.items) do
    if R.unlocked(item,profile) and (item.stat~="reroll" or r.player.reroll==0) then eligible[#eligible+1]=item.id end
  end
  U.shuffle(eligible)
  r.shop={items={"potion"},sold={}}
  for _,id in ipairs(eligible) do
    if id~="potion" and #r.shop.items<5 then r.shop.items[#r.shop.items+1]=id end
  end
  r.screen="shop"
end
function R.chooseNode(r,row,lane,profile)
  if r.screen~="map" then return false end
  local n=Map.choose(r.map,row,lane); if not n then return false end
  if n.kind=="shop" then shop(r,profile)
  elseif n.kind=="rest" then r.screen="rest"
  elseif n.kind=="event" then r.screen="event"
  else R.startBattle(r,n.kind) end
  return true
end
function R.buy(r,index)
  if r.screen~="shop" or r.shop.sold[index] then return false end
  local item=C.find(C.items,r.shop.items[index]); if not item or r.gold<item.cost then return false end
  local p=r.player
  if item.stat=="heal" and p.hp==p.maxhp then return false end
  if item.stat=="reroll" and p.reroll>0 then return false end
  if item.stat=="die" then
    local low=math.min(p.dice[1],p.dice[2],p.dice[3])
    if low>=item.amount then return false end
    U.upgradeDie(p.dice,item.amount)
  elseif item.stat=="heal" then U.heal(p,item.amount)
  elseif item.stat=="maxhp" then p.maxhp=p.maxhp+item.amount; U.heal(p,item.amount)
  else p[item.stat]=p[item.stat]+item.amount end
  p.items[item.id]=(p.items[item.id] or 0)+1
  r.gold=r.gold-item.cost; r.shop.sold[index]=true
  return true
end
function R.leaveShop(r)
  if r.screen~="shop" then return false end
  r.shop=nil; r.screen="map"; return true
end
function R.rest(r,choice)
  if r.screen~="rest" then return false end
  if choice==1 then U.heal(r.player,math.ceil(r.player.maxhp*.45))
  elseif choice==2 then r.player.maxhp=r.player.maxhp+5; U.heal(r.player,5)
  else return false end
  r.screen="map"; return true
end
function R.event(r,choice)
  if r.screen~="event" then return false end
  if choice==1 then r.gold=r.gold+16
  elseif choice==2 then
    if r.player.hp<=6 then return false end
    r.player.hp=r.player.hp-6; r.player.power=r.player.power+2
  elseif choice==3 then U.heal(r.player,9)
  else return false end
  r.screen="map"; return true
end
local function addXP(p,n)
  p.xp=p.xp+n
  while p.xp>=p.level*20 do
    p.xp=p.xp-p.level*20
    p.level=p.level+1; p.maxhp=p.maxhp+4; U.heal(p,7); p.atk=p.atk+1
  end
end
function R.commit(r,profile)
  if r.screen~="battle" then return false end
  local result=Battle.commit(r.battle,r.player)
  if not result then return false end
  if result=="lost" then r.screen="result"; r.outcome="lost"
  elseif result=="won" then
    local kind=r.battle.kind
    local gold=({battle=15,multi=22,elite=33,boss=48,final=80})[kind]
    local xp=({battle=12,multi=18,elite=26,boss=40,final=60})[kind]
    r.gold=r.gold+gold; r.wins=r.wins+1; profile.battles=profile.battles+1
    addXP(r.player,xp)
    if kind=="elite" then profile.flags.elite=true end
    if kind=="boss" then
      profile.flags.chapter=true
      profile.bestChapter=math.max(profile.bestChapter,r.chapter)
      if r.mode=="endless" then profile.bestEndless=math.max(profile.bestEndless,r.chapter) end
    end
    if kind=="final" then
      profile.flags.campaign=true; profile.wins=profile.wins+1
      r.screen="result"; r.outcome="won"
    else
      r.reward={kind=kind,gold=gold,xp=xp}
      r.screen="reward"
    end
  end
  return true
end
function R.reward(r,choice)
  if r.screen~="reward" then return false end
  if choice==1 then U.heal(r.player,math.ceil(r.player.maxhp*.24))
  elseif choice==2 then r.player.atk=r.player.atk+1
  elseif choice==3 then r.player.def=r.player.def+1
  elseif choice==4 then r.player.power=r.player.power+1
  else return false end
  local kind=r.reward.kind; r.reward=nil; r.battle=nil
  if kind=="boss" then
    if r.mode=="campaign" and r.chapter==3 then r.screen="final_gate"
    else
      r.chapter=r.chapter+1; r.map=Map.generate(); U.heal(r.player,math.ceil(r.player.maxhp*.35)); r.screen="map"
    end
  else r.screen="map" end
  return true
end
function R.enterFinal(r)
  if r.screen~="final_gate" then return false end
  R.startBattle(r,"final"); return true
end
return R
