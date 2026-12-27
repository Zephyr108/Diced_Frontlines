local C=require("game.data.content")
local U=require("game.core.util")
local Cards=require("game.core.cards")
local Trinkets=require("game.core.trinkets")
local Status=require("game.core.status")
local Progress=require("game.core.progress")
local A=require("game.data.actions")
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
  e.intent=0; e.armorBonus=0;e.status={};e.bossPhase=1;e.isBoss=not small and (template.id=="lich" or template.id=="mechanical_titan" or template.id=="infernal_overlord" or template.id=="fatebreaker")
  return e
end
local function nextTurn(b)
  b.turn=b.turn+1
  b.roll=nil;b.guard=0;b.phase="ready";b.selected=nil
  for id,n in pairs(b.cooldowns) do b.cooldowns[id]=math.max(0,n-1) end
  for i,e in ipairs(b.enemies) do
    e.armorBonus=e.nextArmor or 0;e.nextArmor=0
    e.intent=0;e.intentKind="wait";e.intentAmount=0
    if e.hp>0 then
      local t=b.turn+i-1;local base=U.random(e.die)+3+(e.pressure or 0)
      local cycle=e.isBoss and (e.bossPhase>=2 and 4 or 5) or 6
      if e.charging then e.intentKind="heavy";e.intent=e.chargedDamage or math.ceil(base*1.65)+2
      elseif e.id=="mechanical_titan" and t%2==0 then e.armorBonus=math.max(e.armorBonus,e.bossPhase>=2 and 5 or 3);e.intentKind="special";e.intent=base+e.bossPhase*2
      elseif e.id=="lich" and t%4==3 and e.hp<e.maxhp*.70 then e.intentKind="heal";e.intentAmount=math.min(e.maxhp-e.hp,math.ceil(e.maxhp*.10))
      elseif e.id=="fatebreaker" and e.bossPhase==3 and t%2==0 then e.intentKind="special";e.intent=base+6
      elseif e.id=="infernal_overlord" and e.bossPhase>=2 and t%3==0 then e.intentKind="special";e.intent=base+5
      elseif t%cycle==0 then e.intentKind="charge";e.intentAmount=math.ceil(base*1.65)+2
      elseif t%6==3 and e.trait=="drain" and e.hp<e.maxhp*.65 then e.intentKind="heal";e.intentAmount=math.min(e.maxhp-e.hp,math.ceil(e.maxhp*.12))
      elseif t%7==4 and not e.isBoss then e.intentKind="guard";e.intentAmount=3
      elseif (e.isBoss and t%3==0) or (e.trait=="burn" and t%3==0) then
        e.intentKind="special";e.intent=base+2+(e.bossPhase-1)*2
      else e.intentKind="attack";e.intent=base end
    end
  end
  add(b,"turn",{b.turn})
end
function B.intent(e) return Status.incoming(e,e.intent or 0) end
function B.canAction(b,p,id)
  local a=A.find(p,id)
  return b.phase=="ready" and a and b.energy>=a.cost and (b.cooldowns[id] or 0)==0
end
function B.selectAction(b,p,id)
  if not B.canAction(b,p,id) then return false end
  b.selected=id;return true
end
function B.new(run,kind)
  local data=C.chapters[(run.chapter-1)%#C.chapters+1]
  local scale=1.10+math.min(2,run.chapter-1)*.43+math.max(0,run.chapter-3)*.28
  if kind=="final" then scale=2.15+math.max(0,run.chapter-3)*.28 end
  scale=scale*(Progress.difficulties[run.difficulty or 1].scale or 1)
  local b={kind=kind,turn=0,enemies={},log={},rerolls=math.min(2,(run.player.reroll or 0)+Trinkets.bonus(run.player,"reroll")),rerollUses=0,rerollGrant=false,target=1,scale=scale,bonusGold=0,energy=2,cooldowns={},state={combo=0,rage=0,focus=0,souls=0,servant=0}}
  if kind=="final" then b.enemies[1]=spawn(C.final,scale,false)
  elseif kind=="boss" then b.enemies[1]=spawn(data.boss,scale,false)
  elseif kind=="elite" then b.enemies[1]=spawn(data.elite,scale,false)
  elseif kind=="multi" then
    b.enemies[1]=spawn(U.choice(data.normal),scale,true)
    b.enemies[2]=spawn(U.choice(data.normal),scale,true)
    if U.random(100)<=28 then b.enemies[3]=spawn(U.choice(data.normal),scale,true);for _,e in ipairs(b.enemies) do e.hp=math.ceil(e.hp*.79);e.maxhp=e.hp;e.die=math.max(1,math.floor(e.die*.76)) end end
  else b.enemies[1]=spawn(U.choice(data.normal),scale,false) end
  if kind=="boss" or kind=="elite" or kind=="final" then
    for _,e in ipairs(b.enemies) do e.pressure=kind=="final" and 6 or math.max(0,run.chapter-1)*3+1 end
  end
  nextTurn(b)
  return b
end
function B.selectTarget(b,i)
  if b.phase~="ready" or not b.enemies[i] or b.enemies[i].hp<=0 then return false end
  b.target=i; return true
end
local function grantReroll(b,p)
  if b.rerollGrant or b.rerollUses+b.rerolls>=2 then return end
  local a=A.find(p,b.roll.action);local source=a and a.reroll and a.id
  if not source then
    for _,id in ipairs(p.cards) do local c=C.find(C.cards,id);if c and c.reroll and Cards.triggers(c,p.die,b.roll.attack) then source=id;break end end
  end
  if source then b.rerollGrant=true;b.rerolls=b.rerolls+1;add(b,"rerollGrant",{source}) end
end
function B.roll(b,p)
  if not b.selected or not B.canAction(b,p,b.selected) then return false end
  b.roll={attack=U.random(p.die),defense=p.defDie>0 and U.random(p.defDie) or 0,target=b.target,action=b.selected}
  b.phase="rolled";grantReroll(b,p)
  return true
end
function B.reroll(b,p)
  if b.phase~="rolled" or b.rerolls<1 or p.die==1 then return false end
  b.roll.attack=U.random(p.die)
  b.rerolls=b.rerolls-1;b.rerollUses=b.rerollUses+1;grantReroll(b,p)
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
function B.plan(p,roll,enemy,b)
  local v=roll.attack
  local cards=Cards.effects(p,v)
  local raw=p.die==100 and math.ceil(v/10) or v
  local plan={damage=math.max(0,raw+p.atk+Trinkets.bonus(p,"atk")+cards.damage),pierce=cards.pierce,guard=math.max(0,p.def+Trinkets.bonus(p,"def")+roll.defense+cards.guard),
    heal=cards.heal,lifesteal=cards.lifesteal,status={poison=cards.poison,burn=cards.burn,bleed=cards.bleed},special=v==p.die,triggered=cards.triggered,ignoreArmor=false,splash=0}
  local action=A.find(p,roll.action)
  local low=v<=math.max(1,math.floor(p.die*.30));local high=v>=math.ceil(p.die*.70)
  plan.low=low;plan.high=high;plan.action=action
  if action then
    plan.damage=math.floor(plan.damage*action.mult+.5);plan.guard=math.max(0,plan.guard+action.guard)
    plan.heal=plan.heal+(action.heal or 0);plan.pierce=plan.pierce+(action.pierce or 0)
    plan.lifesteal=plan.lifesteal+(action.lifesteal or 0);plan.splash=action.splash or 0
    for _,id in ipairs(Status.all) do plan.status[id]=(plan.status[id] or 0)+(action[id] or 0) end
  end
  if b then
    local st=b.state;local id=p.class
    if id=="warrior" and low then plan.guard=plan.guard+2
    elseif id=="mage" and low then plan.status.burn=plan.status.burn+1
    elseif id=="rogue" then if st.combo>=2 then plan.damage=plan.damage+3 end;if low then plan.guard=plan.guard+3 end
    elseif id=="barb" then plan.damage=plan.damage+st.rage+(low and 1 or 0)
    elseif id=="monk" then if low then plan.heal=plan.heal+2 end;if high then plan.damage=plan.damage+2*st.focus end
    elseif id=="paladin" then if low then plan.guard=plan.guard+2 end;plan.damage=plan.damage+math.min(4,plan.guard)
    elseif id=="ranger" then if st.mark==roll.target then plan.pierce=plan.pierce+3 end;if low then plan.guard=plan.guard+1 end
    elseif id=="necromancer" and (st.servant>0 or (action and action.summon)) then plan.damage=plan.damage+2+((st.souls>0) and 3 or 0) end
  end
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
    elseif id=="ranger" then plan.damage=plan.damage+4; plan.splash=plan.splash+math.ceil(v/2)+math.floor(p.power/2)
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
  if enemy and enemy.status and enemy.status.vulnerability then plan.damage=math.floor(plan.damage*1.30+.5);plan.pierce=math.floor(plan.pierce*1.30+.5) end
  return plan
end
-- Cosmetic preview: identify survivors that will counter after the same attack plan.
function B.counterTargets(b,p)
  if not b.roll then return {} end
  local primary=target(b,b.roll.target)
  local plan=B.plan(p,b.roll,primary,b);local survivors={}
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
  local plan=B.plan(p,roll,target(b,roll.target),b)
  b.last={attack=roll.attack,defense=roll.defense,special=plan.special,triggered=U.copy(plan.triggered),guard=plan.guard,heal=0,damage=0}
  b.last.hits={};b.last.incoming={};b.last.action=roll.action
  local a=plan.action;local st=b.state
  if a then b.energy=math.min(A.energyMax,b.energy-a.cost+(a.cost==0 and 1 or 0));if a.cd>0 then b.cooldowns[a.id]=a.cd+1 end end
  if plan.low and (p.class=="mage" or p.class=="ranger") then b.energy=math.min(A.energyMax,b.energy+1) end
  if p.class=="barb" and plan.low then st.rage=math.min(4,st.rage+1) end
  if p.class=="monk" then st.focus=plan.high and 0 or math.min(4,st.focus+1) end
  if p.class=="ranger" then st.mark=roll.target end
  if p.class=="necromancer" then
    if plan.low then st.souls=math.min(4,st.souls+1) end
    if a and a.summon then st.servant=a.summon end
    if st.servant>0 then st.souls=math.max(0,st.souls-1);st.servant=st.servant-1 end
  end
  local before={};for i,foe in ipairs(b.enemies) do before[i]=foe.hp end
  b.guard=plan.guard
  if plan.special then add(b,"special",{p.class,roll.attack});b.bonusGold=math.min(18,(b.bonusGold or 0)+Trinkets.bonus(p,"critGold")) end
  for _,card in ipairs(plan.triggered) do add(b,"card",{card.id,card.amount,card.effect}) end
  b.last.heal=U.heal(p,plan.heal)
  local e=target(b,roll.target)
  if e then
    -- Apply armor once to damage; card piercing damage bypasses it.
    local raw=math.max(0,plan.damage-(plan.ignoreArmor and 0 or e.armor+e.armorBonus))+plan.pierce
    b.last.damage=hit(b,e,raw,true)
    for _,id in ipairs(Status.all) do
      if (plan.status[id] or 0)>0 and e.hp>0 then if Status.apply(e,id,plan.status[id]) then add(b,"statusApply",{e.id,id,plan.status[id]}) end end
    end
  end
  if e and a and a.interrupt and (e.intentKind=="charge" or e.intentKind=="heavy") then e.charging=false;e.chargedDamage=nil;e.intentKind="wait";e.intent=0;add(b,"interrupt",{e.id}) end
  if p.class=="rogue" then st.combo=st.combo>=2 and 0 or math.min(2,st.combo+(b.last.damage>0 and 1 or 0)) end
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
  local function recordHits()
    for i,foe in ipairs(b.enemies) do
      if before[i] then b.last.hits[i]=math.max(0,before[i]-foe.hp);if p.class=="necromancer" and before[i]>0 and foe.hp<=0 and not b.last["soul"..i] then st.souls=math.min(4,st.souls+1);b.last["soul"..i]=true end end
    end
  end
  recordHits()
  if not alive(b) then b.phase="won"; return "won" end
  local function survive()
    if p.hp>0 then return true end
    if not p.revived and Trinkets.bonus(p,"revive")>0 then
      p.revived=true;p.hp=math.max(1,math.ceil(p.maxhp*.30));add(b,"revive",{});return true
    end
    return false
  end
  local riposte=false
  for i,foe in ipairs(b.enemies) do
    if foe.hp>0 then
      local kind=foe.intentKind or "attack"
      if foe.status.stun then foe.charging=false;foe.chargedDamage=nil;add(b,"stunned",{foe.id})
      elseif kind=="charge" then foe.charging=true;foe.chargedDamage=foe.intentAmount;add(b,"charge",{foe.id})
      elseif kind=="guard" then foe.nextArmor=foe.intentAmount;add(b,"fortify",{foe.id,foe.intentAmount})
      elseif kind=="heal" then local n=U.heal(foe,foe.intentAmount);add(b,"enemyHeal",{foe.id,n})
      elseif foe.intent>0 then
        local intent=B.intent(foe);foe.charging=false;foe.chargedDamage=nil
        local blocked=math.min(b.guard,intent);b.guard=b.guard-blocked
        local dmg=intent-blocked;p.hp=math.max(0,p.hp-dmg)
        b.last.incoming[#b.last.incoming+1]={i=i,damage=dmg,blocked=blocked}
        add(b,"enemyHit",{foe.id,dmg,blocked})
        if p.class=="warrior" and blocked>0 and not riposte then riposte=true;b.last.damage=b.last.damage+hit(b,foe,math.min(3,blocked),true) end
        if p.class=="barb" and dmg>0 then st.rage=math.min(4,st.rage+1) end
        if foe.trait=="drain" and dmg>0 then foe.hp=math.min(foe.maxhp,foe.hp+2) end
        if foe.id=="infernal_overlord" and foe.bossPhase>=2 and dmg>0 and kind=="special" then b.playerBurn={amount=2,turns=2} end
        if not survive() then recordHits();b.phase="lost";return "lost" end
      end
      tick(foe,"bleed");Status.finishAction(foe)
    end
  end
  recordHits()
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
