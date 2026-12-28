local C=require("game.data.content")
local U=require("game.core.util")
local Map=require("game.core.map")
local Battle=require("game.core.battle")
local Cards=require("game.core.cards")
local Trinkets=require("game.core.trinkets")
local Events=require("game.core.events")
local RNG=require("game.core.rng")
local Progress=require("game.core.progress")
local A=require("game.data.actions")
local R={}
R.maxGuard=4; R.maxPower=6
function R.profile()
  return Progress.normalize({version=1,flags={},runs=0,wins=0,battles=0,bestChapter=0,bestEndless=0,specials=0,packs=0,events=0})
end
function R.unlocked(entry,profile)
  return not entry.unlock or profile.flags[entry.unlock]==true
end
function R.chapterMap(seed,chapter)
  local state={rng=RNG.seed(tostring(seed)..":"..chapter..":map")}
  return U.withRun(state,function() return Map.generate() end)
end
function R.new(classID,mode,profile,seed,difficulty)
  Progress.normalize(profile);difficulty=difficulty or 1
  if type(difficulty)~="number" or difficulty%1~=0 or difficulty<1 or difficulty>profile.difficulty then return nil end
  local c=C.find(C.classes,classID)
  if not c or not R.unlocked(c,profile) or (mode~="campaign" and mode~="endless") then return nil end
  local p={class=c.id,hp=c.hp,maxhp=c.hp,die=c.die,defDie=0,atk=c.atk,def=c.def,power=0,reroll=0,level=1,xp=0,goldBonus=0,items={},cards={},trinkets={},unlocks=U.copy(profile.flags),revived=false,skills={}}
  profile.runs=profile.runs+1
  local n=RNG.seed(seed)
  local r={version=7,mode=mode,chapter=1,screen="map",gold=20,wins=0,player=p,seed=n,rng=n,difficulty=difficulty,rooms=0,turns=0,specials=0,damage=0}
  r.map=R.chapterMap(r.seed,r.chapter)
  return r
end
function R.startBattle(r,kind,profile)
  r.battle=Battle.new(r,kind); r.screen="battle"
  if profile then Progress.discover(profile,r.battle) end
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
    if item.id~="potion" and R.unlocked(item,{flags=p.unlocks})
      and (item.stat~="reroll" or (p.reroll==0 and p.die>1))
      and (item.stat~="def" or p.def<R.maxGuard)
      and (item.stat~="power" or p.power<R.maxPower) then gear[#gear+1]=item.id end
  end
  U.shuffle(gear)
  local offers={{kind="item",id="potion"},{kind="pack",id="sealed_pack"}}
  local function add(kind,id) offers[#offers+1]={kind=kind,id=id} end
  local defense={}
  for _,d in ipairs(C.defenseDice) do if d.sides>p.defDie and R.unlocked(d,{flags=p.unlocks}) then defense[#defense+1]=d end end
  -- Exactly one optional defense offer; even if all tiers are unlocked, the chance remains 35%.
  local stocked= #defense>0 and U.random(100)<=35
  if stocked then
    local weights={4,2,1}
    local weighted={}
    for _,d in ipairs(defense) do for _=1,weights[(d.sides-2)/2] do weighted[#weighted+1]=d end end
    add("defense",U.choice(weighted).id)
  end
  local cardPool=Cards.pool(p)
  for _=1,math.min(2,#cardPool) do add("card",Cards.draw(cardPool,r.chapter).id) end
  local trinkets=Trinkets.available(p)
  if #p.trinkets<Trinkets.slots and #trinkets>0 and U.random(100)<=45 then add("trinket",U.choice(trinkets).id) end
  for _,id in ipairs(gear) do if #offers<7 then add("item",id) end end
  r.shop={offers=offers,sold={}}
  r.screen="shop"
end
function R.chooseNode(r,row,lane,profile)
  if r.screen~="map" then return false end
  local n=Map.choose(r.map,row,lane); if not n then return false end
  r.rooms=r.rooms+1
  if n.kind=="shop" then R.openShop(r,profile)
  elseif n.kind=="rest" then r.screen="rest"
  elseif n.kind=="treasure" then r.treasure={gold=U.random(16,25)};r.gold=r.gold+r.treasure.gold;r.screen="treasure"
  elseif n.kind=="event" then r.event=Events.new(r);r.screen="event"
  else R.startBattle(r,n.kind,profile) end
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
    r.pack={choices=choices};r.screen="pack";profile.packs=(profile.packs or 0)+1;Progress.normalize(profile)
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
function R.rollEvent(r,profile) local ok=Events.roll(r,profile,R.maxPower);if ok then Progress.normalize(profile) end;return ok end
function R.skipEvent(r) if r.screen~="event" or r.event.roll then return false end;r.event=nil;r.screen="map";return true end
function R.finishEvent(r,choice) return Events.finish(r,choice) end
local function addXP(p,n)
  local levels=0
  p.xp=p.xp+n
  while p.xp>=p.level*20 do
    p.xp=p.xp-p.level*20
    p.level=p.level+1;levels=levels+1
  end
  return levels
end
-- One click normally rolls and resolves; an available Relic pauses for a keep/reroll choice.
function R.roll(r,profile)
  if r.screen~="battle" then return false end
  if not r.battle.selected then Battle.selectAction(r.battle,r.player,A.list(r.player)[1].id) end
  if not Battle.roll(r.battle,r.player) then return false end
  if r.battle.rerolls==0 or r.player.die==1 then return R.commit(r,profile) end
  return true
end
function R.reroll(r,profile)
  if r.screen~="battle" or not Battle.reroll(r.battle,r.player) then return false end
  return R.commit(r,profile)
end
function R.beginRoll(r) return r.screen=="battle" and Battle.roll(r.battle,r.player) end
function R.beginReroll(r) return r.screen=="battle" and Battle.reroll(r.battle,r.player) end
function R.commit(r,profile,capture)
  if r.screen~="battle" then return false end
  local result,replay=Battle.commit(r.battle,r.player,capture)
  if not result then return false end
  Progress.discover(profile,r.battle)
  r.turns=r.turns+1;r.damage=r.damage+(r.battle.last.damage or 0)
  if r.battle.last and r.battle.last.special then profile.specials=(profile.specials or 0)+1;r.specials=r.specials+1 end
  if result=="lost" then r.screen="result"; Progress.finish(profile,r,"lost")
  elseif result=="won" then
    local kind=r.battle.kind;r.lastEnemy=r.battle.enemies[1].id
    local gold=math.max(0,({battle=18,multi=27,elite=35,boss=50,final=80})[kind]+Trinkets.bonus(r.player,"gold")+(r.player.goldBonus or 0)+(r.battle.bonusGold or 0))
    local xp=math.max(0,({battle=12,multi=18,elite=26,boss=40,final=60})[kind]+Trinkets.bonus(r.player,"xp"))
    r.gold=r.gold+gold; r.wins=r.wins+1; profile.battles=profile.battles+1
    local levels=addXP(r.player,xp)
    if kind=="elite" then profile.flags.elite=true end
    if kind=="boss" then
      profile.flags.chapter=true;r.player.unlocks.chapter=true
      profile.bestChapter=math.max(profile.bestChapter,r.chapter)
      if r.mode=="endless" then profile.bestEndless=math.max(profile.bestEndless,r.chapter) end
    end
    if kind=="final" then r.lastEnemy=r.battle.enemies[1].id;Progress.finish(profile,r,"won") end
    Progress.normalize(profile)
    R.prepareReward(r,kind,gold,xp,levels)
  end
  return true,replay
end
R.levelUpgrades={
  {id="strength",en="Strength",pl="Siła",desc="+2 attack",descPL="+2 ataku",stat="atk",amount=2},
  {id="vitality",en="Vitality",pl="Witalność",desc="+8 max HP and heal 8",descPL="+8 maks. PŻ i leczenie 8",stat="maxhp",amount=8},
  {id="guard",en="Aegis",pl="Egida",desc="+1 passive guard",descPL="+1 stałej osłony",stat="def",amount=1},
  {id="focus",en="Focus",pl="Skupienie",desc="+2 special power",descPL="+2 mocy specjalnej",stat="power",amount=2},
  {id="fortune",en="Fortune",pl="Fortuna",desc="+3 gold per victory",descPL="+3 złota za zwycięstwo",stat="goldBonus",amount=3}
}
local function nextRewardStage(r)
  local q=r.reward
  q.levelOptions=nil
  if q.levels>0 then
    local pool={}
    for _,v in ipairs(R.levelUpgrades) do
      if (v.stat~="def" or r.player.def<R.maxGuard) and (v.stat~="power" or r.player.power<R.maxPower) then pool[#pool+1]=v.id end
    end
    U.shuffle(pool);q.levelOptions={pool[1],pool[2],pool[3]};q.stage="level"
  else q.stage="done" end
end
function R.prepareReward(r,kind,gold,xp,levels)
  local p=r.player
  local q={kind=kind,gold=gold,xp=xp,levels=levels,stage="drop",choices={}}
  r.reward=q;r.screen="reward"
  if kind=="elite" then
    local pool=Trinkets.available(p)
    if #p.trinkets<Trinkets.slots and #pool>0 then
      q.drop="trinket";U.shuffle(pool)
      for i=1,math.min(3,#pool) do q.choices[i]=pool[i].id end
    else q.bonusGold=20;r.gold=r.gold+20 end
  elseif kind=="boss" then
    q.drop="card";local pool=Cards.pool(p,3)
    for i=1,math.min(3,#pool) do q.choices[i]=Cards.draw(pool,r.chapter).id end
    q.healed=U.heal(p,p.maxhp)
  elseif (kind=="battle" or kind=="multi") and U.random(100)<=25 then
    local card=Cards.draw(Cards.pool(p),r.chapter)
    if card then q.drop="card";q.choices[1]=card.id end
  end
  if #q.choices==0 then nextRewardStage(r) end
end
function R.pickReward(r,choice,replaceIndex)
  if r.screen~="reward" or r.reward.stage~="drop" then return false end
  local q=r.reward
  if choice~=0 then
    local id=q.choices[choice];if not id then return false end
    if q.drop=="card" then if not Cards.add(r.player,id,replaceIndex) then return false end
    elseif q.drop=="trinket" then if not Trinkets.add(r.player,id) then return false end
    else return false end
  end
  q.selected=choice==0 and "skipped" or q.choices[choice]
  q.choices={};nextRewardStage(r);return true
end
function R.pickLevel(r,choice)
  if r.screen~="reward" or r.reward.stage~="level" then return false end
  local q,p=r.reward,r.player
  local option=C.find(R.levelUpgrades,q.levelOptions[choice]);if not option then return false end
  local stat=option.stat
  if stat=="maxhp" then p.maxhp=p.maxhp+option.amount;U.heal(p,option.amount)
  elseif stat=="def" then p.def=math.min(R.maxGuard,p.def+option.amount)
  elseif stat=="power" then p.power=math.min(R.maxPower,p.power+option.amount)
  else p[stat]=(p[stat] or 0)+option.amount end
  local earned=p.level-q.levels+1
  q.levels=q.levels-1
  if A.learnLevels[earned] then local pool=A.learnOptions(p);if #pool>0 then q.stage="skill";q.skillOptions=pool;q.levelOptions=nil;return true end end
  nextRewardStage(r);return true
end
function R.pickSkill(r,i)
  if r.screen~="reward" or r.reward.stage~="skill" then return false end
  local q=r.reward;local id=q.skillOptions[i];if not id or not A.learnEntry(r.player,id) or A.find(r.player,id) then return false end
  r.player.skills[#r.player.skills+1]=id;q.skillOptions=nil;nextRewardStage(r);return true
end
function R.reward(r)
  if r.screen~="reward" or r.reward.stage~="done" then return false end
  local kind=r.reward.kind;r.reward=nil;r.battle=nil
  if kind=="boss" then
    r.player.hp=r.player.maxhp
    if r.mode=="campaign" and r.chapter==3 then r.screen="final_gate"
    else r.chapter=r.chapter+1;r.map=R.chapterMap(r.seed,r.chapter);r.screen="map" end
  elseif kind=="final" then r.screen="result";r.outcome="won"
  else r.screen="map" end
  return true
end
function R.finishTreasure(r)
  if r.screen~="treasure" or not r.treasure then return false end
  r.treasure=nil;r.screen="map";return true
end
function R.enterFinal(r,profile)
  if r.screen~="final_gate" then return false end
  R.startBattle(r,"final",profile); return true
end
function R.abandon(r,profile)
  if r and not r.recorded then Progress.finish(profile,r,"abandoned") end
end
-- All gameplay rolls are scoped to this run's serialized RNG.
for _,key in ipairs({"startBattle","openShop","chooseNode","buy","rollEvent","roll","reroll","beginRoll","beginReroll","commit","prepareReward","pickReward","pickLevel","pickSkill","reward","enterFinal"}) do
  local fn=R[key]
  R[key]=function(r,...) return U.withRun(r,fn,...) end
end
return R
