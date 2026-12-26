local C=require("game.data.content")
local U=require("game.core.util")
local Map=require("game.core.map")
local Battle=require("game.core.battle")
local Cards=require("game.core.cards")
local Trinkets=require("game.core.trinkets")
local Events=require("game.core.events")
local R={}
R.maxGuard=4; R.maxPower=6
function R.profile()
  return {version=1,flags={},runs=0,wins=0,battles=0,bestChapter=0,bestEndless=0,specials=0,packs=0,events=0}
end
function R.unlocked(entry,profile)
  return not entry.unlock or profile.flags[entry.unlock]==true
end
function R.new(classID,mode,profile)
  local c=C.find(C.classes,classID)
  if not c or not R.unlocked(c,profile) or (mode~="campaign" and mode~="endless") then return nil end
  local p={class=c.id,hp=c.hp,maxhp=c.hp,die=c.die,defDie=0,atk=c.atk,def=c.def,power=0,reroll=0,level=1,xp=0,items={},cards={},trinkets={}}
  profile.runs=profile.runs+1
  return {version=3,mode=mode,chapter=1,screen="map",map=Map.generate(),gold=20,wins=0,player=p}
end
function R.startBattle(r,kind)
  r.battle=Battle.new(r,kind); r.screen="battle"
end
function R.offerEntry(offer)
  if not offer then return nil end
  local lists={card=C.cards,defense=C.defenseDice,item=C.items,pack=C.packs,trinket=C.trinkets}
  return lists[offer.kind] and C.find(lists[offer.kind],offer.id) or nil
end
function R.openShop(r,profile)
  local p=r.player
  local gear={}
  for _,item in ipairs(C.items) do
    if item.id~="potion" and R.unlocked(item,profile)
      and (item.stat~="reroll" or (p.reroll==0 and p.die>1))
      and (item.stat~="def" or p.def<R.maxGuard)
      and (item.stat~="power" or p.power<R.maxPower) then gear[#gear+1]=item.id end
  end
  U.shuffle(gear)
  local offers={{kind="item",id="potion"},{kind="pack",id="sealed_pack"}}
  local function add(kind,id) offers[#offers+1]={kind=kind,id=id} end
  local defense={}
  for _,d in ipairs(C.defenseDice) do if d.sides>p.defDie and R.unlocked(d,profile) then defense[#defense+1]=d end end
  -- Exactly one optional defense offer; even if all tiers are unlocked, the chance remains 35%.
  local stocked= #defense>0 and math.random(100)<=35
  if stocked then
    local weights={4,2,1}
    local weighted={}
    for _,d in ipairs(defense) do for _=1,weights[(d.sides-2)/2] do weighted[#weighted+1]=d end end
    add("defense",U.choice(weighted).id)
  end
  local cardPool=Cards.pool(p)
  for _=1,math.min(2,#cardPool) do add("card",Cards.draw(cardPool,r.chapter).id) end
  local trinkets=Trinkets.available(p)
  if #p.trinkets<Trinkets.slots and #trinkets>0 and math.random(100)<=45 then add("trinket",U.choice(trinkets).id) end
  for _,id in ipairs(gear) do if #offers<7 then add("item",id) end end
  r.shop={offers=offers,sold={}}
  r.screen="shop"
end
function R.chooseNode(r,row,lane,profile)
  if r.screen~="map" then return false end
  local n=Map.choose(r.map,row,lane); if not n then return false end
  if n.kind=="shop" then R.openShop(r,profile)
  elseif n.kind=="rest" then r.screen="rest"
  elseif n.kind=="event" then r.event=Events.new();r.screen="event"
  else R.startBattle(r,n.kind) end
  return true
end
function R.canBuy(r,index)
  if r.screen~="shop" or r.shop.sold[index] then return false end
  local offer=r.shop.offers[index]
  local item=R.offerEntry(offer)
  if not item or r.gold<item.cost then return false end
  local p=r.player
  if offer.kind=="card" then return not Cards.owns(p,item.id) end
  if offer.kind=="defense" then return item.sides>p.defDie end
  if offer.kind=="pack" then return #Cards.pool(p)>=3 end
  if offer.kind=="trinket" then return #p.trinkets<Trinkets.slots and not Trinkets.owns(p,item.id) end
  if item.stat=="heal" then return p.hp<p.maxhp end
  if item.stat=="reroll" then return p.reroll==0 and p.die>1 end
  if item.stat=="def" then return p.def<R.maxGuard end
  if item.stat=="power" then return p.power<R.maxPower end
  return true
end
function R.buy(r,index,replaceIndex,profile)
  if not R.canBuy(r,index) then return false end
  local offer=r.shop.offers[index]
  local item=R.offerEntry(offer)
  local p=r.player
  if offer.kind=="card" then
    if not Cards.add(p,item.id,replaceIndex) then return false end
  elseif offer.kind=="pack" then
    if not profile then return false end
    local pool=Cards.pool(p);local choices={}
    for i=1,3 do choices[i]=Cards.draw(pool,r.chapter).id end
    r.pack={choices=choices};r.screen="pack";profile.packs=(profile.packs or 0)+1
  elseif offer.kind=="trinket" then
    if not Trinkets.add(p,item.id) then return false end
  elseif offer.kind=="defense" then
    p.defDie=item.sides
  else
    if item.stat=="heal" then U.heal(p,item.amount)
    elseif item.stat=="maxhp" then p.maxhp=p.maxhp+item.amount; U.heal(p,item.amount)
    elseif item.stat=="def" then p.def=math.min(R.maxGuard,p.def+item.amount)
    elseif item.stat=="power" then p.power=math.min(R.maxPower,p.power+item.amount)
    else p[item.stat]=p[item.stat]+item.amount end
    p.items[item.id]=(p.items[item.id] or 0)+1
  end
  r.gold=r.gold-item.cost; r.shop.sold[index]=true
  return true
end
function R.pickPack(r,choice,replaceIndex)
  if r.screen~="pack" or not r.pack or not r.pack.choices[choice] then return false end
  if not Cards.add(r.player,r.pack.choices[choice],replaceIndex) then return false end
  r.pack=nil;r.screen="shop";return true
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
function R.rollEvent(r,profile) return Events.roll(r,profile,R.maxPower) end
function R.finishEvent(r,choice) return Events.finish(r,choice) end
local function addXP(p,n)
  p.xp=p.xp+n
  while p.xp>=p.level*20 do
    p.xp=p.xp-p.level*20
    p.level=p.level+1; p.maxhp=p.maxhp+4; U.heal(p,7); p.atk=p.atk+1
  end
end
-- One click normally rolls and resolves; an available Relic pauses for a keep/reroll choice.
function R.roll(r,profile)
  if r.screen~="battle" or not Battle.roll(r.battle,r.player) then return false end
  if r.battle.rerolls==0 or r.player.die==1 then return R.commit(r,profile) end
  return true
end
function R.reroll(r,profile)
  if r.screen~="battle" or not Battle.reroll(r.battle,r.player) then return false end
  return R.commit(r,profile)
end
function R.commit(r,profile)
  if r.screen~="battle" then return false end
  local result=Battle.commit(r.battle,r.player)
  if not result then return false end
  if r.battle.last and r.battle.last.special then profile.specials=(profile.specials or 0)+1 end
  if result=="lost" then r.screen="result"; r.outcome="lost"
  elseif result=="won" then
    local kind=r.battle.kind
    local gold=({battle=18,multi=27,elite=35,boss=50,final=80})[kind]+Trinkets.bonus(r.player,"gold")
    local xp=({battle=12,multi=18,elite=26,boss=40,final=60})[kind]+Trinkets.bonus(r.player,"xp")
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
  if choice==1 then U.heal(r.player,math.ceil(r.player.maxhp*.20))
  elseif choice==2 then r.player.atk=r.player.atk+1
  elseif choice==3 then if r.player.def>=R.maxGuard then return false end; r.player.def=r.player.def+1
  elseif choice==4 then if r.player.power>=R.maxPower then return false end; r.player.power=r.player.power+1
  else return false end
  local kind=r.reward.kind; r.reward=nil; r.battle=nil
  if kind=="boss" then
    if r.mode=="campaign" and r.chapter==3 then r.screen="final_gate"
    else
      r.chapter=r.chapter+1; r.map=Map.generate(); U.heal(r.player,math.ceil(r.player.maxhp*.25)); r.screen="map"
    end
  else r.screen="map" end
  return true
end
function R.enterFinal(r)
  if r.screen~="final_gate" then return false end
  R.startBattle(r,"final"); return true
end
return R
