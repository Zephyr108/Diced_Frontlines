-- Heuristic automated campaigns; not a substitute for human playtesting.
package.path="./?.lua;"..package.path
local C=require("game.data.content")
local B=require("game.core.battle")
local Actions=require("game.data.actions")
local R=require("game.core.run")
local Map=require("game.core.map")
local Cards=require("game.core.cards")
local function run(class,seed,difficulty,audit,spam)
  math.randomseed(seed)
  local profile=R.profile(); local entry=C.find(C.classes,class); if entry.unlock then profile.flags[entry.unlock]=true end
  profile.difficulty=3
  local r=R.new(class,"campaign",profile,seed,difficulty or 1)
  local steps=0; local acquired=false;local families={attack=0,defend=0,["break"]=0,skill=0}
  local Save,Codec
  if audit then Save=require("game.core.save");Codec=require("game.core.codec") end
  while r.screen~="result" and steps<1200 do
    steps=steps+1
    local p=r.player
    if r.screen=="map" then
      local best,bestScore
      for _,opt in ipairs(Map.options(r.map)) do
          local n={kind=Map.visible(r.map,opt.row,opt.lane)}
          local score=({battle=3,multi=2,elite=4,shop=6,rest=5,event=4,boss=10,unknown=4,treasure=5})[n.kind]+math.random()
          if n.kind=="rest" and p.hp/p.maxhp<.7 then score=score+4 end
          if n.kind=="shop" and r.gold>=25 and p.defDie==0 then score=score+2 end
          if opt.row>r.map.row+1 and p.hp<p.maxhp*.6 then score=score+2 end
          -- Prefer nodes connected to a future shop when low on health or well funded.
          local node=r.map.rows[opt.row][opt.lane]
          for _,edge in ipairs(node.next) do if Map.visible(r.map,edge.row,edge.lane)=="shop" then score=score+1.5;break end end
          if not bestScore or score>bestScore then best,bestScore=opt,score end
      end
      assert(R.chooseNode(r,best.row,best.lane,profile))
    elseif r.screen=="battle" then
      if r.battle.phase=="ready" then
        local best,bscore=1,-math.huge
        for i,e in ipairs(r.battle.enemies) do if e.hp>0 then
           local v=-e.hp+((e.intentKind=="heal" or e.intentKind=="buff") and 7 or 0)+(e.intentKind=="heavy" and 8 or 0)+(e.exposed and 7 or 0)
           if v>bscore then best,bscore=i,v end
        end end
        B.selectTarget(r.battle,best)
        local b=r.battle;local enemy=b.enemies[best];local incoming=0
        for _,e in ipairs(b.enemies) do if e.hp>0 then incoming=incoming+B.intent(e) end end
        local chosen,score
        for _,a in ipairs(Actions.list(p)) do if B.canAction(b,p,a.id) then
          local avg=math.ceil(p.die/2);local plan=B.plan(p,{attack=avg,defense=math.floor((p.defDie+1)/2),target=best,action=a.id},enemy,b)
          local dealt=B.damageAgainst(plan,enemy);local kill=dealt>=enemy.hp
          local v=math.min(enemy.hp,dealt)+math.min(incoming,plan.guard)*1.25+math.min(p.maxhp-p.hp,plan.heal+plan.lifesteal)*1.25
          v=v+(a.interrupt and (enemy.intentKind=="charge" or enemy.intentKind=="heavy") and 12 or 0)+(a.stun and B.intent(enemy)*.8 or 0)+(a.freeze and B.intent(enemy)*.45 or 0)+(a.poison or 0)+(a.burn or 0)+(a.bleed or 0)+(a.splash or 0)*(#b.enemies-1)*.7+(kill and 4 or 0)-a.cost*1.1
          v=v+(not kill and (plan.stagger or 0)*.10 or 0)
          if not kill and enemy.stagger+plan.stagger>=100 then v=v+B.intent(enemy)*.8+3 end
          if plan.variety then v=v+1.5+(plan.momentum==3 and 1.5 or 0) end
          if a.family=="defend" and incoming>3 then v=v+1.1 end
          if not score or v>score then score=v;chosen=a.id end
        end end
        if spam then chosen=Actions.list(p)[1].id end
        local family=Actions.find(p,chosen).family;families[family]=families[family]+1
        assert(B.selectAction(b,p,chosen));assert(R.roll(r,profile))
      else
        if r.battle.rerolls>0 and r.battle.roll.attack<(p.die+1)/2 then assert(R.reroll(r,profile))
        else assert(R.commit(r,profile)) end
      end
    elseif r.screen=="reward" then
      local q=r.reward
      if q.stage=="drop" then
        local choice,best
        for i,id in ipairs(q.choices) do
          local t=C.find(q.drop=="card" and C.cards or C.trinkets,id)
          local value
          if q.drop=="card" then
            local rule=Cards.rule(t,p.die)
            value=rule.amount*(rule.last-rule.first+1)/p.die*(t.effect=="poison" and 2 or (t.effect=="burn" or t.effect=="bleed") and 1.5 or 1)
          else value=t.stat=="def" and 4+t.amount or t.stat=="atk" and 3+t.amount or t.stat=="maxhp" and t.amount*.4 or 2;if t.cursed then value=value-2 end end
          if not best or value>best then choice,best=i,value end
        end
        assert(R.pickReward(r,choice,#p.cards>=Cards.slots and math.random(#p.cards) or nil))
      elseif q.stage=="skill" then assert(R.pickSkill(r,1))
      elseif q.stage=="level" then
        local choice,best
        for i,id in ipairs(q.levelOptions) do
          local value=({strength=7,vitality=p.hp/p.maxhp<.7 and 9 or 6,guard=10,focus=2,fortune=3})[id]
          if not best or value>best then choice,best=i,value end
        end
        assert(R.pickLevel(r,choice))
      else assert(R.reward(r)) end
    elseif r.screen=="treasure" then assert(R.finishTreasure(r))
    elseif r.screen=="event" then assert(R.rollEvent(r,profile));assert(R.finishEvent(r,r.event.outcome.kind=="remove" and 0 or nil))
    elseif r.screen=="rest" then assert(R.rest(r,p.hp/p.maxhp<.8 and 1 or 2))
    elseif r.screen=="shop" then
      -- Buy most useful affordable stock first, no cheating.
      while true do
        local best,score,replace
        for i,o in ipairs(r.shop.offers) do
          if R.canBuy(r,i) then
            local it=R.offerEntry(o); local s=0;local rep
            if o.kind=="defense" then s=10+(it.sides-p.defDie)
            elseif o.kind=="card" then
              local rule=Cards.rule(it,p.die)
              s=3+(rule.last-rule.first+1)/p.die*rule.amount
              if it.effect=="guard" then s=s+1.5 end
              if #p.cards>=Cards.slots then s=0 end
            elseif o.kind=="pack" then s=(#p.cards<Cards.slots and r.gold>=it.cost+3) and 6.5 or 0
            elseif o.kind=="trinket" then s=it.stat=="def" and 8 or it.stat=="atk" and 7 or it.stat=="maxhp" and 6 or 3;if it.cursed then s=s-3 end
            elseif it.stat=="heal" then s=p.hp/p.maxhp<.65 and 14 or 0
            elseif it.stat=="atk" then s=6
            elseif it.stat=="def" then s=6
            elseif it.stat=="maxhp" then s=5
            elseif it.stat=="power" then s=2
            elseif it.stat=="reroll" then s=4 end
            if s>0 and (not score or s>score) then best,score,replace=i,s,rep end
          end
        end
        if not best then break end
        assert(R.buy(r,best,replace,profile))
        if r.screen=="pack" then
          local choice,bestValue
          for j,id in ipairs(r.pack.choices) do
            local it=C.find(C.cards,id);local rule=Cards.rule(it,p.die)
            local value=(rule.last-rule.first+1)/p.die*rule.amount
            if it.effect=="guard" then value=value+1.5 end
            if not bestValue or value>bestValue then choice,bestValue=j,value end
          end
          assert(R.pickPack(r,choice))
        end
        if p.defDie>0 then acquired=true end
      end
      assert(R.leaveShop(r))
    elseif r.screen=="final_gate" then assert(R.enterFinal(r,profile))
    else error(r.screen) end
    if audit then
      local data={version=9,profile=profile,run=r,settings={lang="en",fullscreen=false,skin="default",speed=1,sound=true}}
      assert(Save.valid(data),"invalid save at "..r.screen)
      if steps%7==0 then
        local copy=Codec.decode(Codec.encode(data));assert(copy and Save.valid(copy));r=copy.run;profile=copy.profile
      end
    end
  end
  assert(r.screen=="result","campaign stalled")
  assert(#profile.history==1,"history must record exactly once")
  return r.outcome=="won",profile.bestChapter,acquired,steps,families
end
local n=200
for _,c in ipairs(C.classes) do
  local won,ch1,ch2,ch3,def=0,0,0,0,0
  for i=1,n do
    local w,ch,d=run(c.id,i*137+17)
    if w then won=won+1 end
    if ch>=1 then ch1=ch1+1 end;if ch>=2 then ch2=ch2+1 end;if ch>=3 then ch3=ch3+1 end
    if d then def=def+1 end
  end
  print(string.format("%-12s ch1 %3d%%  ch2 %3d%%  ch3 %3d%%  win %3d%%  def die %3d%%",c.id,math.floor(ch1/n*100+.5),math.floor(ch2/n*100+.5),math.floor(ch3/n*100+.5),math.floor(won/n*100+.5),math.floor(def/n*100+.5)))
end

for difficulty=2,3 do
 local won=0
 for i=1,200 do local w=run("warrior",i*137+17,difficulty);if w then won=won+1 end end
 print("Warrior difficulty "..difficulty.." wins "..won.."/200")
end

local audit=0
for _,c in ipairs(C.classes) do for i=1,5 do
  local a,b,d,s=run(c.id,9991+i*29,1,true)
  local aa,bb,dd,ss=run(c.id,9991+i*29,1,false)
  assert(a==aa and b==bb and d==dd and s==ss,"save/reload changed deterministic run")
  audit=audit+1
end end
print("Save/reload deterministic campaign comparisons: "..audit)

-- Matched-seed comparison, identical non-combat policy, only action choices differ.
local tactical,spam=0,0
local families={attack=0,defend=0,["break"]=0,skill=0}
for i=1,100 do
 local w,_,_,_,f=run("warrior",90001+i*31,1,false,false)
 if w then tactical=tactical+1 end
 for k,n in pairs(f) do families[k]=families[k]+n end
 local z=run("warrior",90001+i*31,1,false,true);if z then spam=spam+1 end
end
print("Matched Warrior seeds: tactical "..tactical.."/100; basic attack only "..spam.."/100")
print("Tactical action choices: attack "..families.attack.."; defend "..families.defend.."; break "..families["break"].."; skill "..families.skill)
