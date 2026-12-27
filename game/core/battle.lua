local C=require("game.data.content")
local U=require("game.core.util")
local Cards=require("game.core.cards")
local Trinkets=require("game.core.trinkets")
local Status=require("game.core.status")
local Progress=require("game.core.progress")
local B={}
local function add(b,key,args)
  b.log[#b.log+1]={key=key,args=args or {}}
  if #b.log>40 then table.remove(b.log,1) end
end
local function spawn(template,scale,small)
  local e=U.copy(template)
  e.maxhp=math.floor(e.hp*scale*(small and .70 or 1))
  e.hp=e.maxhp
  e.die=math.max(1,math.floor(e.die*(1+(scale-1)*.65)*(small and .68 or 1)))
  e.armor=math.max(0,e.armor+math.floor((scale-1)*2))
  e.intent=0; e.armorBonus=0;e.status={};e.bossPhase=1
  return e
end
local function nextTurn(b)
  b.turn=b.turn+1
  b.roll=nil; b.guard=0; b.phase="ready"
  for _,e in ipairs(b.enemies) do
    if e.hp>0 then
      e.intent=U.random(e.die)+1+(e.pressure or 0)
      if e.trait=="burn" and b.turn%3==0 then e.intent=e.intent+4 end
      if e.trait=="fate" and b.turn%2==0 then e.intent=e.intent+5 end
      if e.bossPhase>=2 and e.id=="mechanical_titan" and b.turn%2==1 then e.intent=e.intent+4 end
      if e.bossPhase>=2 and e.id=="fatebreaker" then e.intent=e.intent+2 end
      e.armorBonus=(e.trait=="fortify" and b.turn%2==0) and (e.bossPhase>=2 and 5 or 3) or 0
    else e.intent=0 end
  end
  add(b,"turn",{b.turn})
end
function B.new(run,kind)
  local data=C.chapters[(run.chapter-1)%#C.chapters+1]
  local scale=1+math.min(2,run.chapter-1)*.32+math.max(0,run.chapter-3)*.25
  if kind=="final" then scale=1.78+math.max(0,run.chapter-3)*.25 end
  scale=scale*(Progress.difficulties[run.difficulty or 1].scale or 1)
  local b={kind=kind,turn=0,enemies={},log={},rerolls=math.min(2,(run.player.reroll or 0)+Trinkets.bonus(run.player,"reroll")),target=1,scale=scale,bonusGold=0}
  if kind=="final" then b.enemies[1]=spawn(C.final,scale,false)
  elseif kind=="boss" then b.enemies[1]=spawn(data.boss,scale,false)
  elseif kind=="elite" then b.enemies[1]=spawn(data.elite,scale,false)
  elseif kind=="multi" then
    b.enemies[1]=spawn(U.choice(data.normal),scale,true)
    b.enemies[2]=spawn(U.choice(data.normal),scale,true)
  else b.enemies[1]=spawn(U.choice(data.normal),scale,false) end
  if kind=="boss" or kind=="elite" or kind=="final" then
    for _,e in ipairs(b.enemies) do e.pressure=kind=="final" and 2 or math.max(0,run.chapter-1)*2 end
  end
  nextTurn(b)
  return b
end
function B.selectTarget(b,i)
  if b.phase~="ready" or not b.enemies[i] or b.enemies[i].hp<=0 then return false end
  b.target=i; return true
end
function B.roll(b,p)
  if b.phase~="ready" then return false end
  b.roll={attack=U.random(p.die),defense=p.defDie>0 and U.random(p.defDie) or 0,target=b.target}
  b.phase="rolled"
  return true
end
function B.reroll(b,p)
  if b.phase~="rolled" or b.rerolls<1 or p.die==1 then return false end
  b.roll.attack=U.random(p.die)
  b.rerolls=b.rerolls-1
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
-- Damage previews use exactly the same computation as resolution.
function B.plan(p,roll,enemy)
  local v=roll.attack
  local cards=Cards.effects(p,v)
  local raw=p.die==100 and math.ceil(v/10) or v
  local plan={damage=math.max(0,raw+p.atk+Trinkets.bonus(p,"atk")+cards.damage),pierce=cards.pierce,guard=math.max(0,p.def+Trinkets.bonus(p,"def")+roll.defense+cards.guard),
    heal=cards.heal,lifesteal=cards.lifesteal,status={poison=cards.poison,burn=cards.burn,bleed=cards.bleed},special=v==p.die,triggered=cards.triggered,ignoreArmor=false,splash=0}
  if plan.special then
    local id=p.class
    plan.damage=plan.damage+math.max(0,p.power+Trinkets.bonus(p,"power"))+cards.special
    plan.guard=plan.guard+Trinkets.bonus(p,"specialGuard")
    if id=="warrior" then plan.damage=plan.damage+8; plan.guard=plan.guard+2
    elseif id=="mage" then plan.damage=plan.damage+5; plan.ignoreArmor=true;plan.status.burn=plan.status.burn+2
    elseif id=="rogue" then plan.damage=plan.damage+7; plan.ignoreArmor=true;plan.status.bleed=plan.status.bleed+2
    elseif id=="barb" then plan.damage=plan.damage+12
    elseif id=="monk" then plan.damage=plan.damage+20; plan.heal=plan.heal+8; plan.guard=plan.guard+4
    elseif id=="paladin" then plan.damage=plan.damage+5; plan.guard=plan.guard+5
    elseif id=="ranger" then plan.damage=plan.damage+4; plan.splash=math.ceil(v/2)+math.floor(p.power/2)
    elseif id=="necromancer" then plan.damage=plan.damage+4; plan.ignoreArmor=true; plan.heal=plan.heal+2;plan.status.poison=plan.status.poison+2 end
  end
  for _,id in ipairs(Status.order) do
    local amp=cards[id.."Amp"] or 0
    local existing=enemy and enemy.status and enemy.status[id]
    if plan.status[id]>0 then plan.status[id]=plan.status[id]+amp+Trinkets.bonus(p,id.."Boost")
    elseif existing and amp>0 then plan.status[id]=amp+Trinkets.bonus(p,id.."Boost") end
  end
  if plan.lifesteal>0 then plan.lifesteal=plan.lifesteal+Trinkets.bonus(p,"lifestealBoost") end
  plan.damage=plan.damage+math.min(plan.guard,cards.guardstrike+Trinkets.bonus(p,"guardStrike"))
  return plan
end
-- Cosmetic preview: identify survivors that will counter after the same attack plan.
function B.counterTargets(b,p)
  if not b.roll then return {} end
  local primary=target(b,b.roll.target)
  local plan=B.plan(p,b.roll,primary);local survivors={}
  for i,e in ipairs(b.enemies) do
    if e.hp>0 then
      local dealt=0
      if e==primary then dealt=math.max(0,plan.damage-(plan.ignoreArmor and 0 or e.armor+e.armorBonus))+plan.pierce
      elseif plan.splash>0 then dealt=math.max(0,plan.splash-e.armor-e.armorBonus) end
      local clone=U.copy(e);clone.hp=math.max(0,clone.hp-dealt)
      if e==primary then for _,id in ipairs(Status.order) do Status.apply(clone,id,plan.status[id]) end end
      Status.tick(clone,"poison");Status.tick(clone,"burn")
      if clone.hp>0 then survivors[i]=true end
    end
  end
  return survivors
end
function B.ready(b) return b.phase=="rolled" and b.roll~=nil end
function B.commit(b,p)
  if not B.ready(b) then return nil end
  b.phase="resolve"
  local roll=b.roll
  local plan=B.plan(p,roll,target(b,roll.target))
  b.last={attack=roll.attack,defense=roll.defense,special=plan.special,triggered=U.copy(plan.triggered),guard=plan.guard,heal=0,damage=0}
  b.guard=plan.guard
  if plan.special then add(b,"special",{p.class,roll.attack});b.bonusGold=math.min(18,(b.bonusGold or 0)+Trinkets.bonus(p,"critGold")) end
  for _,card in ipairs(plan.triggered) do add(b,"card",{card.id,card.amount,card.effect}) end
  b.last.heal=U.heal(p,plan.heal)
  local e=target(b,roll.target)
  if e then
    -- Apply armor once to damage; card piercing damage bypasses it.
    local raw=math.max(0,plan.damage-(plan.ignoreArmor and 0 or e.armor+e.armorBonus))+plan.pierce
    b.last.damage=hit(b,e,raw,true)
    for _,id in ipairs(Status.order) do
      if plan.status[id]>0 and e.hp>0 then Status.apply(e,id,plan.status[id]);add(b,"statusApply",{e.id,id,plan.status[id]}) end
    end
  end
  if plan.splash>0 then
    for _,foe in ipairs(b.enemies) do
      if foe~=e and foe.hp>0 then b.last.damage=b.last.damage+hit(b,foe,plan.splash,false) end
    end
  end
  b.last.heal=b.last.heal+U.heal(p,math.min(plan.lifesteal,b.last.damage))
  local function tick(foe,id)
    local damage=Status.tick(foe,id)
    if damage>0 then add(b,"statusHit",{foe.id,id,damage});b.last.damage=b.last.damage+damage end
  end
  for _,foe in ipairs(b.enemies) do tick(foe,"poison");tick(foe,"burn") end
  local boss=b.enemies[1]
  if b.kind=="boss" or b.kind=="final" then
    local phase=boss.hp>0 and (boss.hp/boss.maxhp<=.30 and b.kind=="final" and 3 or boss.hp/boss.maxhp<=.55 and 2 or 1) or boss.bossPhase
    if phase>boss.bossPhase then
      local old=boss.bossPhase;boss.bossPhase=phase;add(b,"bossPhase",{boss.id,phase})
      if boss.id=="lich" and old==1 and #b.enemies==1 then
        local minion=spawn(C.chapters[1].normal[1],b.scale or 1,true);minion.summoned=true;b.enemies[2]=minion
        add(b,"summon",{minion.id})
      end
    end
  end
  if not alive(b) then b.phase="won"; return "won" end
  local function survive()
    if p.hp>0 then return true end
    if not p.revived and Trinkets.bonus(p,"revive")>0 then
      p.revived=true;p.hp=math.max(1,math.ceil(p.maxhp*.30));add(b,"revive",{});return true
    end
    return false
  end
  for _,foe in ipairs(b.enemies) do
    if foe.hp>0 and foe.intent>0 then
      local intent=foe.intent
      if foe.id=="fatebreaker" and foe.bossPhase>=3 and roll.attack>=math.ceil(p.die*.75) then intent=intent+4 end
      local blocked=math.min(b.guard,intent)
      b.guard=b.guard-blocked
      local dmg=intent-blocked; p.hp=math.max(0,p.hp-dmg)
      add(b,"enemyHit",{foe.id,dmg,blocked})
      if foe.trait=="drain" and dmg>0 then foe.hp=math.min(foe.maxhp,foe.hp+2) end
      if foe.id=="infernal_overlord" and foe.bossPhase>=2 and dmg>0 then b.playerBurn={amount=2,turns=2} end
      if not survive() then b.phase="lost"; return "lost" end
      tick(foe,"bleed")
    end
  end
  if not alive(b) then b.phase="won";return "won" end
  if b.playerBurn then
    local n=b.playerBurn.amount;p.hp=math.max(0,p.hp-n);b.playerBurn.turns=b.playerBurn.turns-1;add(b,"playerBurn",{n})
    if b.playerBurn.turns<=0 then b.playerBurn=nil end
    if not survive() then b.phase="lost";return "lost" end
  end
  nextTurn(b)
  if b.enemies[b.target].hp<=0 then for i,foe in ipairs(b.enemies) do if foe.hp>0 then b.target=i; break end end end
  return "next"
end
return B
