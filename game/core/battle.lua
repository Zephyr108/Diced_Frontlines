local C=require("game.data.content")
local U=require("game.core.util")
local Cards=require("game.core.cards")
local Trinkets=require("game.core.trinkets")
local Status=require("game.core.status")
local Progress=require("game.core.progress")
local A=require("game.data.actions")
local EC=require("game.data.enemy_combat")
local B={}
local function add(b,key,args)
  b.log[#b.log+1]={key=key,args=args or {}}
  if #b.log>40 then table.remove(b.log,1) end
end
local function spawn(template,scale,small)
  local e=U.copy(template)
  e.maxhp=math.floor(e.hp*scale*(small and .70 or 1))
  e.hp=e.maxhp
  e.force=math.max(1,math.floor(template.force*(1+(scale-1)*.65)*(small and .68 or 1)))
  e.stagger=0;e.cards=U.copy(EC.types[e.id].cards or {});e.enrage=0;e.nextArmor=0;e.nextBuff=0;e.powerBuff=0
  e.armor=math.max(0,e.armor+math.floor((scale-1)*2))
  e.intent=0;e.intentKind="wait";e.intentAmount=0;e.intentTarget=1; e.armorBonus=0;e.status={};e.bossPhase=1;e.isBoss=not small and (template.id=="lich" or template.id=="mechanical_titan" or template.id=="infernal_overlord" or template.id=="fatebreaker")
  return e
end
local attackKinds={attack=true,heavy=true,special=true}
local function living(b) local n=0;for _,e in ipairs(b.enemies) do if e.hp>0 then n=n+1 end end;return n end
local function nextTurn(b)
  b.turn=b.turn+1;b.roll=nil;b.guard=0;b.phase="ready";b.selected=nil
  for id,n in pairs(b.cooldowns) do b.cooldowns[id]=math.max(0,n-1) end
  for i,e in ipairs(b.enemies) do
    e.armorBonus=e.nextArmor or 0;e.nextArmor=0;e.powerBuff=e.nextBuff or 0;e.nextBuff=0
    e.intent=0;e.intentKind="wait";e.intentAmount=0;e.intentTarget=i
    e.enrage=EC.types[e.id].enrage and math.max(0,math.min(4,math.floor((b.turn-3)/2))) or 0
    if e.hp>0 then
      local t=b.turn+i-1;local base=math.ceil((e.force+1)/2)+4+(e.pressure or 0)+e.powerBuff+e.enrage
      local cycle=e.isBoss and (e.bossPhase>=2 and 4 or 5) or 6
      local role=EC.types[e.id].role
      local allies=living(b)>1
      local ally,wound
      for j,f in ipairs(b.enemies) do if f.hp>0 and j~=i and (not wound or f.maxhp-f.hp>wound) then ally=j;wound=f.maxhp-f.hp end end
      if e.charging then e.intentKind="heavy";e.intent=base;e.intentAmount=e.chargedPower or 0
      elseif e.id=="mechanical_titan" and t%2==0 then e.armorBonus=math.max(e.armorBonus,e.bossPhase>=2 and 5 or 3);e.intentKind="special";e.intent=base+e.bossPhase*2
      elseif e.id=="lich" and t%4==3 and e.hp<e.maxhp*.70 then e.intentKind="heal";e.intentAmount=math.ceil(e.maxhp*.08)
      elseif e.id=="fatebreaker" and e.bossPhase==3 and t%2==0 then e.intentKind="special";e.intent=base+6
      elseif e.id=="infernal_overlord" and e.bossPhase>=2 and t%3==0 then e.intentKind="special";e.intent=base+5
      elseif allies and role=="heal" and wound and wound>=3 and t%3==0 then e.intentKind="heal";e.intentTarget=ally;e.intentAmount=3
      elseif allies and role=="guard" and t%4==0 then e.intentKind="guard";e.intentTarget=ally;e.intentAmount=3
      elseif allies and role=="buff" and t%4==2 then e.intentKind="buff";e.intentTarget=ally;e.intentAmount=2
      elseif t%cycle==0 then e.intentKind="charge";e.intentAmount=2
      elseif t%6==3 and e.trait=="drain" and e.hp<e.maxhp*.65 then e.intentKind="heal";e.intentAmount=math.ceil(e.maxhp*.10)
      elseif t%7==4 and not e.isBoss then e.intentKind="guard";e.intentAmount=3
      elseif (e.isBoss and t%3==0) or (e.trait=="burn" and t%3==0) then e.intentKind="special";e.intent=base+2+(e.bossPhase-1)*2
      else e.intentKind="attack";e.intent=base end
    end
  end
  add(b,"turn",{b.turn})
end
-- Pure preview: the exact same formula is used after a real enemy die roll.
-- No random values are drawn while choosing intents or rendering tooltips.
function B.enemyPlan(e,v)
  local k=e.intentKind;local d=EC.types[e.id];local max=v==e.die
  local q={kind=k,roll=v,die=e.die,special=max,weak=v==1,damage=0,amount=0,pierce=0,cards={}}
  if attackKinds[k] then
    local outcome=math.ceil(v/e.die*e.force)
    local raw=math.max(1,e.intent-math.ceil((e.force+1)/2)+outcome)
    if k=="heavy" then raw=math.ceil(raw*1.52)+2+(e.intentAmount or 0) end
    if v==1 then raw=math.max(1,math.floor(raw*.70)) end
    if max then raw=raw+(d.damage or 0);q.pierce=d.pierce or 0 end
    q.damage=raw;q.twin=max and d.twin or false
  elseif k=="heal" or k=="guard" or k=="buff" or k=="charge" then
    q.amount=math.max(1,(e.intentAmount or 2)+math.floor(v/e.die*3)-1)
    if v==1 then q.amount=math.max(1,math.floor(q.amount*.5)) end
  end
  for _,id in ipairs(e.cards or {}) do
    local c=EC.cards[id]
    if c and EC.cardActive(c,e.die,v) and (c.effect~="damage" or attackKinds[k]) then
      q.cards[#q.cards+1]=id
      if c.effect=="damage" then q.damage=q.damage+c.amount end
    end
  end
  q.damage=Status.incoming(e,q.damage)
  q.pierce=math.min(q.pierce,q.damage)
  if e.status.stun or e.broken then q.damage=0;q.amount=0;q.pierce=0 end
  return q
end
function B.enemyRange(e)
  if e.status.stun or e.broken or e.intentKind=="wait" or e.hp<=0 then return 0,0 end
  local lo,hi=B.enemyPlan(e,1),B.enemyPlan(e,e.die)
  if attackKinds[e.intentKind] then return lo.damage,hi.damage end
  return lo.amount,hi.amount
end
function B.intent(e)
  if e.hp<=0 or e.broken or e.status.stun then return 0 end
  return B.enemyPlan(e,math.ceil(e.die/2)).damage
end
function B.armor(e) return math.max(0,e.armor+(e.armorBonus or 0)) end
function B.damageAgainst(plan,e)
  local armor=plan.ignoreArmor and 0 or B.armor(e)
  if plan.family=="break" then armor=math.floor(armor*.5) end
  if e.exposed then armor=0 end
  return math.max(0,plan.damage-armor)+plan.pierce
end
function B.stagger(e,amount)
  if e.hp<=0 or e.broken then return false end
  e.stagger=math.min(100,(e.stagger or 0)+amount)
  if e.stagger>=100 then e.stagger=0;e.broken=true;e.exposed=true;e.charging=false;e.chargedPower=nil;return true end
  return false
end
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
  local scale=1.12+math.min(2,run.chapter-1)*.45+math.max(0,run.chapter-3)*.28
  if kind=="final" then scale=2.22+math.max(0,run.chapter-3)*.28 end
  scale=scale*(Progress.difficulties[run.difficulty or 1].scale or 1)
  local b={kind=kind,turn=0,enemies={},log={},rerolls=math.min(2,(run.player.reroll or 0)+Trinkets.bonus(run.player,"reroll")),rerollUses=0,rerollGrant=false,target=1,scale=scale,bonusGold=0,energy=0,momentum=0,cooldowns={},state={combo=0,rage=0,focus=0,souls=0,servant=0}}
  if kind=="final" then b.enemies[1]=spawn(C.final,scale,false)
  elseif kind=="boss" then b.enemies[1]=spawn(data.boss,scale,false)
  elseif kind=="elite" then b.enemies[1]=spawn(data.elite,scale,false)
  elseif kind=="multi" then
    b.enemies[1]=spawn(U.choice(data.normal),scale,true)
    b.enemies[2]=spawn(U.choice(data.normal),scale,true)
    if U.random(100)<=28 then b.enemies[3]=spawn(U.choice(data.normal),scale,true);for _,e in ipairs(b.enemies) do e.hp=math.ceil(e.hp*.79);e.maxhp=e.hp;e.force=math.max(1,math.floor(e.force*.76)) end end
  else b.enemies[1]=spawn(U.choice(data.normal),scale,false) end
  if kind=="boss" or kind=="elite" or kind=="final" then
    for _,e in ipairs(b.enemies) do e.pressure=kind=="final" and 7 or math.max(0,run.chapter-1)*3+1 end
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
  plan.low=low;plan.high=high;plan.action=action;plan.family=A.family(action)
  if action then
    plan.damage=math.floor(plan.damage*action.mult+.5);plan.guard=math.max(0,plan.guard+action.guard)
    plan.heal=plan.heal+(action.heal or 0);plan.pierce=plan.pierce+(action.pierce or 0)
    plan.lifesteal=plan.lifesteal+(action.lifesteal or 0);plan.splash=action.splash or 0
    for _,id in ipairs(Status.all) do plan.status[id]=(plan.status[id] or 0)+(action[id] or 0) end
  end
  if b then
    plan.variety=b.lastFamily~=nil and b.lastFamily~=plan.family
    plan.momentum=plan.variety and math.min(3,(b.momentum or 0)+1) or 0
    plan.perfect=action and plan.family=="defend" and v>=math.floor(p.die*.75)+1 or false
    plan.stagger=(plan.family=="break" and 34 or plan.family=="defend" and 10 or plan.family=="skill" and (action and action.interrupt and 32 or 20) or 15)+(high and 5 or low and -3 or 0)+(plan.variety and 7 or 0)
    if plan.variety then plan.damage=plan.damage+1 end
    if plan.perfect then plan.guard=plan.guard+1 end
    local st=b.state;local id=p.class
    if id=="warrior" and low then plan.guard=plan.guard+2
    elseif id=="mage" and low then plan.status.burn=plan.status.burn+1
    elseif id=="rogue" then if st.combo>=2 then plan.damage=plan.damage+3 end;if low then plan.guard=plan.guard+3 end
    elseif id=="barb" then plan.damage=plan.damage+st.rage+(low and 1 or 0)
    elseif id=="monk" then if low then plan.heal=plan.heal+2 end;if high then plan.damage=plan.damage+2*st.focus end
    elseif id=="paladin" then if low then plan.guard=plan.guard+2 end;plan.damage=plan.damage+math.min(4,plan.guard)
    elseif id=="ranger" then if st.mark==roll.target then plan.pierce=plan.pierce+4 end;if low then plan.guard=plan.guard+1 end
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
  if b then plan.guard=math.max(0,plan.guard-(b.guardShred or 0)) end
  if plan.lifesteal>0 then plan.lifesteal=plan.lifesteal+Trinkets.bonus(p,"lifestealBoost") end
  plan.damage=plan.damage+math.min(plan.guard,cards.guardstrike+Trinkets.bonus(p,"guardStrike"))
  if enemy and enemy.exposed then plan.damage=math.floor(plan.damage*1.25+.5) end
  if enemy and enemy.status and enemy.status.vulnerability then plan.damage=math.floor(plan.damage*1.30+.5);plan.pierce=math.floor(plan.pierce*1.30+.5) end
  return plan
end
-- Exact bounds across all faces, including card ranges and optional guard die.
function B.actionRange(b,p,id,i)
  local e=b.enemies[i]
  if not e or e.hp<=0 or not A.find(p,id) then return nil end
  local low={damage=math.huge,guard=math.huge,stagger=math.huge}
  local high={damage=0,guard=0,stagger=0}
  local ds=p.defDie>0 and {1,p.defDie} or {0}
  for v=1,p.die do
    for _,def in ipairs(ds) do
      local q=B.plan(p,{attack=v,defense=def,action=id,target=i},e,b)
      local data={damage=B.damageAgainst(q,e),guard=q.guard,stagger=q.stagger}
      for k,n in pairs(data) do low[k]=math.min(low[k],n);high[k]=math.max(high[k],n) end
    end
  end
  return low,high
end
-- Cosmetic preview: identify survivors that will counter after the same attack plan.
function B.counterTargets(b,p)
  if not b.roll then return {} end
  local primary=target(b,b.roll.target)
  local plan=B.plan(p,b.roll,primary,b);local survivors={}
  for i,e in ipairs(b.enemies) do
    if e.hp>0 then
      local dealt=0
      if e==primary then dealt=B.damageAgainst(plan,e)
      elseif plan.splash>0 then dealt=math.max(0,plan.splash-e.armor-e.armorBonus) end
      local clone=U.copy(e);clone.hp=math.max(0,clone.hp-dealt)
      if e==primary then for _,id in ipairs(Status.all) do Status.apply(clone,id,plan.status[id] or 0) end end
      Status.tick(clone,"poison");Status.tick(clone,"burn")
      if clone.hp>0 then survivors[i]=true end
    end
  end
  return survivors
end
function B.ready(b) return b.phase=="rolled" and b.roll~=nil end
function B.commit(b,p,capture)
  if not B.ready(b) then return nil end
  b.phase="resolve"
  local roll=b.roll
  local plan=B.plan(p,roll,target(b,roll.target),b)
  b.last={attack=roll.attack,defense=roll.defense,special=plan.special,triggered=U.copy(plan.triggered),guard=plan.guard,heal=0,damage=0}
  b.last.hits={};b.last.incoming={};b.last.enemyRolls={};b.last.action=roll.action;b.last.family=plan.family;b.last.perfect=plan.perfect;b.last.variety=plan.variety;b.last.stagger=plan.stagger or 0
  local replay=capture and {events={}}
  local function frame() return {enemies=U.copy(b.enemies),hp=p.hp,energy=b.energy,guard=b.guard,state=U.copy(b.state),momentum=b.momentum,playerBurn=U.copy(b.playerBurn)} end
  local a=plan.action;local st=b.state
  if a then b.energy=math.min(A.energyLimit(p.class),b.energy-a.cost+(a.cost==0 and 2 or 0));if a.cd>0 then b.cooldowns[a.id]=a.cd+1 end end
  b.momentum=plan.momentum or 0;b.lastFamily=plan.family;b.guardShred=0
  if plan.variety then add(b,"variety",{b.momentum});if b.momentum>=3 then b.energy=math.min(A.energyLimit(p.class),b.energy+1);b.momentum=0;add(b,"momentum",{}) end end
  if plan.low and (p.class=="mage" or p.class=="ranger") then b.energy=math.min(A.energyLimit(p.class),b.energy+1) end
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
    local raw=B.damageAgainst(plan,e)
    b.last.damage=hit(b,e,raw,true)
    e.exposed=nil
    if B.stagger(e,plan.stagger or 0) then b.last.breakTarget=roll.target;add(b,"break",{e.id}) end
    for _,id in ipairs(Status.all) do
      if (plan.status[id] or 0)>0 and e.hp>0 then if Status.apply(e,id,plan.status[id]) then add(b,"statusApply",{e.id,id,plan.status[id]}) end end
    end
  end
  if e and a and a.interrupt and (e.intentKind=="charge" or e.intentKind=="heavy") then e.charging=false;e.chargedPower=nil;e.intentKind="wait";e.intent=0;add(b,"interrupt",{e.id}) end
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
  if replay then replay.player=frame();replay.hits=U.copy(b.last.hits) end
  if not alive(b) then b.phase="won"; return "won",replay end
  local function survive()
    if p.hp>0 then return true end
    if not p.revived and Trinkets.bonus(p,"revive")>0 then
      p.revived=true;p.hp=math.max(1,math.ceil(p.maxhp*.30));add(b,"revive",{});return true
    end
    return false
  end
  local riposte=false;local reacted=false
  local function armor(f,n) f.nextArmor=math.max(f.nextArmor or 0,n) end
  local function buff(f,n) f.nextBuff=math.max(f.nextBuff or 0,n) end
  local function heal(f,n) return U.heal(f,n) end
  local function burn(n) b.playerBurn={amount=math.max(n,b.playerBurn and b.playerBurn.amount or 0),turns=2} end
  for i,foe in ipairs(b.enemies) do
    if foe.hp>0 then
      local kind=foe.intentKind or "attack"
      local event={i=i,id=foe.id,kind=kind,die=foe.die}
      if replay then event.before=frame() end
      if foe.broken then
        foe.broken=nil;foe.charging=false;foe.chargedPower=nil;event.skip="broken";add(b,"broken",{foe.id})
      elseif foe.status.stun then
        foe.charging=false;foe.chargedPower=nil;event.skip="stun";add(b,"stunned",{foe.id})
      elseif kind=="wait" then event.skip="wait"
      else
        local v=U.random(foe.die);local q=B.enemyPlan(foe,v);local spec=EC.types[foe.id]
        foe.lastRoll=v;event.roll=v;event.special=q.special;event.weak=q.weak;event.cards=U.copy(q.cards);event.amount=q.amount;event.damage=0;event.blocked=0
        b.last.enemyRolls[i]={roll=v,die=foe.die,kind=kind,special=q.special,weak=q.weak,cards=U.copy(q.cards)}
        add(b,"enemyRoll",{foe.id,v,foe.die})
        local ally=b.enemies[foe.intentTarget or i]
        if not ally or ally.hp<=0 then ally=foe end
        event.target=foe.intentTarget or i;if ally==foe then event.target=i end
        if kind=="charge" then foe.charging=true;foe.chargedPower=q.amount;add(b,"charge",{foe.id})
        elseif kind=="guard" then armor(ally,q.amount);add(b,"allyGuard",{foe.id,ally.id,q.amount})
        elseif kind=="heal" then event.heal=heal(ally,q.amount);add(b,"allyHeal",{foe.id,ally.id,event.heal})
        elseif kind=="buff" then buff(ally,q.amount);add(b,"allyBuff",{foe.id,ally.id,q.amount})
        elseif attackKinds[kind] then
          foe.charging=false;foe.chargedPower=nil
          local intent=q.damage
          local perfect=plan.perfect and not reacted and intent>0
          if perfect then
            reacted=true;event.reaction=p.class;add(b,"perfect",{p.class})
            if p.class=="mage" then b.guard=b.guard+3;b.energy=math.min(A.energyLimit(p.class),b.energy+1)
            elseif p.class=="rogue" then event.evaded=intent;intent=0
            elseif p.class=="ranger" then local reduced=math.floor(intent*.5);event.evaded=intent-reduced;intent=reduced
            elseif p.class=="paladin" then b.guard=b.guard+3;U.heal(p,2)
            elseif p.class=="monk" then U.heal(p,3);st.focus=math.min(4,st.focus+1)
            elseif p.class=="necromancer" then U.heal(p,2);st.souls=math.min(4,st.souls+1)
            elseif p.class=="barb" then st.rage=math.min(4,st.rage+1) end
          end
          local pierce=math.min(intent,q.pierce)
          local damage,blocked=0,0
          local packets=q.twin and intent>0 and {math.floor(intent/2),math.ceil(intent/2)} or {intent}
          event.packets={}
          for j,amount in ipairs(packets) do
            local bypass=j==1 and math.min(pierce,amount) or 0
            local partBlock=math.min(b.guard,math.max(0,amount-bypass));b.guard=b.guard-partBlock
            blocked=blocked+partBlock;damage=damage+amount-partBlock
            event.packets[#event.packets+1]={damage=amount-partBlock,blocked=partBlock}
          end
          local dmg=damage;p.hp=math.max(0,p.hp-dmg)
          event.damage=dmg;event.blocked=blocked;event.pierce=pierce
          b.last.incoming[#b.last.incoming+1]={i=i,damage=dmg,blocked=blocked,reaction=event.reaction,evaded=event.evaded}
          add(b,"enemyHit",{foe.id,dmg,blocked})
          local counter=0
          if p.class=="warrior" and blocked>0 and not riposte then riposte=true;counter=math.min(3,blocked)+(perfect and 3 or 0)
          elseif perfect and p.class=="barb" then counter=4
          elseif perfect and p.class=="ranger" then counter=2 end
          if counter>0 then event.counter=hit(b,foe,counter,true);b.last.damage=b.last.damage+event.counter;add(b,"counter",{foe.id,event.counter}) end
          if p.class=="barb" and dmg>0 then st.rage=math.min(4,st.rage+1) end
          if foe.trait=="drain" and dmg>0 and foe.hp>0 then event.selfHeal=heal(foe,2) end
          if foe.id=="infernal_overlord" and foe.bossPhase>=2 and dmg>0 and kind=="special" then burn(2) end
        end
        -- Max face special applies on every actual action. Non-damaging actions
        -- keep their intent; attack-only bonus damage/pierce is not added to support rolls.
        if q.special then
          add(b,"enemySpecial",{foe.id})
          if spec.heal and foe.hp>0 then event.selfHeal=(event.selfHeal or 0)+heal(foe,spec.heal) end
          if spec.teamheal then for _,f in ipairs(b.enemies) do if f.hp>0 then heal(f,spec.teamheal) end end end
          if spec.armor then armor(foe,spec.armor) end
          if spec.teamarmor then for _,f in ipairs(b.enemies) do if f.hp>0 then armor(f,spec.teamarmor) end end end
          if spec.buff then buff(foe,spec.buff) end
          if spec.drain then b.energy=math.max(0,b.energy-spec.drain) end
          if spec.burn then burn(spec.burn) end
          if spec.shred then b.guardShred=math.max(b.guardShred or 0,spec.shred) end
          -- A damage-only special on support action converts into a visible next-turn buff.
          if not attackKinds[kind] and spec.damage then local n=math.min(3,spec.damage);buff(foe,n);event.specialBuff=math.max(event.specialBuff or 0,n) end
          if not attackKinds[kind] and spec.pierce then buff(foe,spec.pierce);event.specialBuff=math.max(event.specialBuff or 0,spec.pierce) end
        end
        for _,id in ipairs(q.cards) do
          local c=EC.cards[id];add(b,"enemyCard",{foe.id,id})
          if c.effect=="heal" and foe.hp>0 then event.selfHeal=(event.selfHeal or 0)+heal(foe,c.amount)
          elseif c.effect=="armor" then armor(foe,c.amount) end
        end
      end
      if p.hp>0 or survive() then tick(foe,"bleed");Status.finishAction(foe) end
      if replay then event.after=frame();replay.events[#replay.events+1]=event end
      if p.hp<=0 then recordHits();b.phase="lost";return "lost",replay end
    end
  end
  recordHits()
  if not alive(b) then b.phase="won";return "won",replay end
  if b.playerBurn then
    local n=b.playerBurn.amount;p.hp=math.max(0,p.hp-n);b.playerBurn.turns=b.playerBurn.turns-1;add(b,"playerBurn",{n})
    if b.playerBurn.turns<=0 then b.playerBurn=nil end
    if replay then replay.burn=frame();replay.burnDamage=n end
    if not survive() then if replay then replay.burn=frame() end;b.phase="lost";return "lost",replay end
    if replay then replay.burn=frame() end
  end
  nextTurn(b)
  if b.enemies[b.target].hp<=0 then for i,foe in ipairs(b.enemies) do if foe.hp>0 then b.target=i; break end end end
  return "next",replay
end
return B
