package.path="./?.lua;"..package.path
local C=require("game.data.content")
local B=require("game.core.battle")
local Actions=require("game.data.actions")
local R=require("game.core.run")
local Map=require("game.core.map")
local Status=require("game.core.status")
local Codec=require("game.core.codec")
local Cards=require("game.core.cards")
local Trinkets=require("game.core.trinkets")
local Events=require("game.core.events")
local Achievements=require("game.core.achievements")
local tests=0
local function check(x,msg) assert(x,msg or "test failed");tests=tests+1 end
math.randomseed(4273)
local profile=R.profile();local r=R.new("warrior","campaign",profile)
check(r and r.player.die==12 and r.player.defDie==0 and #r.player.cards==0 and #r.player.trinkets==0)
check(not R.new("paladin","campaign",profile),"locked class")
local sides,rarityCounts={},{}
for _,card in ipairs(C.cards) do rarityCounts[card.tier]=(rarityCounts[card.tier] or 0)+1 end
for i,tier in ipairs(Cards.order) do check(rarityCounts[tier]==(7-i)*2,"descending rarity pool") end
for _,c in ipairs(C.classes) do
  check(not sides[c.die] and c.die>1,"unique non-d1");sides[c.die]=true
  local p=R.new(c.id,"campaign",{flags={chapter=true,elite=true,campaign=true},runs=0}).player
  for v=1,c.die do
    local plan=B.plan(p,{attack=v,defense=0})
    check(plan.special==(v==c.die),"special only max")
    check(plan.damage>0 and plan.guard>=p.def)
    check(Events.band(c.die,v)~=nil,"event coverage")
  end
  for _,card in ipairs(C.cards) do
    local rule=Cards.rule(card,p.die)
    local n=0
    for v=1,p.die do
      local active,amount=Cards.triggers(card,p.die,v)
      check(active==(v>=rule.first and v<=rule.last) and amount==rule.amount and amount>=1)
      if active then n=n+1 end
    end
    check(n==rule.last-rule.first+1 and n>=1 and rule.last<=p.die)
  end
end
local monk=R.new("monk","campaign",profile)
check(monk.player.die==100)
check(B.plan(monk.player,{attack=99,defense=0}).damage==15)
check(B.plan(monk.player,{attack=100,defense=0}).damage==35 and B.plan(monk.player,{attack=100,defense=0}).special)
for k=1,300 do
  local m=Map.generate()
  check(not Map.choose(m,2,1),"non-adjacent")
  local count,shops=0,0
  for _,row in ipairs(m.rows) do for _,n in pairs(row) do count=count+1;if n.kind=="shop" then shops=shops+1 end end end
  check(count>=25 and count<=40 and shops>=2 and shops<=4)
  local minis=0
  while #Map.options(m)>0 do
    local opts=Map.options(m);local opt=opts[math.random(#opts)]
    local n=m.rows[opt.row][opt.lane]
    check(Map.visible(m,opt.row,opt.lane)==((n.kind=="shop" or n.kind=="boss" or n.kind=="elite") and n.kind or "unknown"))
    check(Map.choose(m,opt.row,opt.lane)~=nil)
    if n.kind=="elite" then minis=minis+1 end
    check(Map.visible(m,opt.row,opt.lane)==n.kind)
  end
  check(m.rows[m.row][m.lane].kind=="boss" and minis==1 and #m.route>=8 and #m.route<=12)
end
check(R.chooseNode(r,1,3,profile))
local b=r.battle;check(b.phase=="ready" and b.roll==nil)
check(not B.commit(b,r.player))
check(not B.roll(b,r.player));check(B.selectAction(b,r.player,"slash"));check(B.roll(b,r.player));check(not B.roll(b,r.player))
check(not B.reroll(b,r.player))
b.rerolls=1;r.player.defDie=4;b.roll.defense=3
check(B.reroll(b,r.player) and b.rerolls==0 and b.roll.defense==3)
check(not B.reroll(b,r.player))
b.roll.attack=12
local clone=Codec.decode(Codec.encode(r))
check(clone.battle.roll.attack==12 and clone.battle.roll.defense==3)
check(R.commit(r,profile) and profile.specials==1)
local shop=R.new("warrior","campaign",profile);shop.gold=10000
local defenseCount=0;local n=1500
for i=1,n do
  R.openShop(shop,profile)
  local guards,cards,packs,trinkets,ids=0,0,0,0,{}
  for _,offer in ipairs(shop.shop.offers) do
    check(not ids[offer.id]);ids[offer.id]=true
    if offer.kind=="defense" then guards=guards+1;check(offer.id=="def_d4") end
    if offer.kind=="card" then cards=cards+1 end
    if offer.kind=="pack" then packs=packs+1 end
    if offer.kind=="trinket" then trinkets=trinkets+1 end
  end
  check(guards<=1 and cards==2 and packs==1 and trinkets<=1 and #shop.shop.offers<=7)
  defenseCount=defenseCount+guards
end
check(defenseCount/n>.30 and defenseCount/n<.40)
shop.shop={offers={{kind="pack",id="sealed_pack"},{kind="card",id="ember"},{kind="trinket",id="fang"},{kind="defense",id="def_d4"}},sold={}}
local gold=shop.gold;check(R.buy(shop,1,nil,profile) and shop.gold==gold-42 and shop.screen=="pack" and profile.packs==1)
local pack=shop.pack;check(#pack.choices==3 and pack.choices[1]~=pack.choices[2] and pack.choices[1]~=pack.choices[3] and pack.choices[2]~=pack.choices[3])
check(not R.leaveShop(shop) and not R.buy(shop,2))
local clonePack=Codec.decode(Codec.encode(shop))
check(clonePack.pack.choices[3]==pack.choices[3],"pack saved offers")
check(R.pickPack(shop,2) and #shop.player.cards==1 and shop.player.cards[1]==pack.choices[2])
check(not R.pickPack(shop,1) and not R.buy(shop,1,nil,profile),"one card only")
for _,c in ipairs(C.cards) do if #shop.player.cards<6 and not Cards.owns(shop.player,c.id) and not c.unlock then check(Cards.add(shop.player,c.id)) end end
local new;for _,c in ipairs(C.cards) do if not Cards.owns(shop.player,c.id) and not c.unlock then new=c.id;break end end
check(not Cards.add(shop.player,new) and not Cards.add(shop.player,new,7))
check(Cards.add(shop.player,new,1) and #shop.player.cards==6 and shop.player.cards[1]==new)
check(not Cards.add(shop.player,new,2),"duplicate card")
local p=shop.player
check(R.buy(shop,3) and Trinkets.bonus(p,"atk")==1)
local oldMax=p.maxhp;check(Trinkets.add(p,"heartstone") and p.maxhp==oldMax+6)
check(Trinkets.add(p,"stone") and Trinkets.add(p,"rune") and Trinkets.add(p,"coin"))
check(not Trinkets.add(p,"tome") and #p.trinkets==5)
-- Purification removes a trinket; HP bonuses are reversed, everything else is derived.
shop.screen="event";shop.event={id="purifier",roll=12,band=3,outcome={kind="remove",amount=1}}
check(R.finishEvent(shop,2) and p.maxhp==oldMax and #p.trinkets==4)
check(Trinkets.bonus(p,"atk")==1)
for _,e in ipairs(C.events) do
  shop.screen="event";shop.event={id=e.id};local before=profile.events
  check(R.rollEvent(shop,profile));check(not R.rollEvent(shop,profile) and profile.events==before+1)
  check(shop.event.roll>=1 and shop.event.roll<=p.die and shop.event.outcome~=nil and p.hp>=1)
  check(R.finishEvent(shop,shop.event.outcome.kind=="remove" and 0 or nil))
end
local function finishReward(run)
  while run.screen=="reward" do
    local q=run.reward
    if q.stage=="drop" then
      check(R.pickReward(run,1,#run.player.cards>=Cards.slots and 1 or nil))
    elseif q.stage=="level" then check(R.pickLevel(run,1))
    elseif q.stage=="skill" then check(R.pickSkill(run,1))
    else check(R.reward(run)) end
  end
end
local function finishBattle(run,prof)
  run.player.atk=999;run.player.def=999
  local turns=0
  while run.screen=="battle" do
    turns=turns+1;check(turns<5);check(R.roll(run,prof))
    if run.screen=="battle" and run.battle.phase=="rolled" then check(R.commit(run,prof)) end
  end
  check(run.screen=="reward" or run.screen=="result")
end
local camp=R.new("warrior","campaign",profile)
for chapter=1,3 do
  check(camp.chapter==chapter)
  while camp.chapter==chapter and camp.screen=="map" do
    local opt=Map.options(camp.map)[1]
    check(opt~=nil and R.chooseNode(camp,opt.row,opt.lane,profile))
    if camp.screen=="battle" then finishBattle(camp,profile);finishReward(camp)
    elseif camp.screen=="shop" then camp.gold=1000;camp.player.hp=1;check(R.buy(camp,1));check(R.leaveShop(camp))
    elseif camp.screen=="treasure" then check(R.finishTreasure(camp))
    elseif camp.screen=="rest" then check(R.rest(camp,1))
    elseif camp.screen=="event" then check(R.rollEvent(camp,profile));check(R.finishEvent(camp,camp.event.outcome.kind=="remove" and 0 or nil)) end
  end
end
check(camp.screen=="final_gate" and profile.flags.chapter)
check(R.enterFinal(camp,profile));finishBattle(camp,profile);finishReward(camp);check(camp.outcome=="won" and profile.flags.campaign and profile.wins==1)
local data={version=9,profile=profile,settings={lang="en",fullscreen=false,skin="default",speed=1,sound=true},run=monk}
check(Achievements.equip(data,"ivory") and Achievements.skin(data).id=="ivory")
check(Achievements.equip(data,"obsidian"))
check(not Achievements.equip(data,"aurora"))
profile.packs=5;check(Achievements.equip(data,"violet"))
local endless=R.new("necromancer","endless",profile);endless.chapter=3;R.startBattle(endless,"boss");finishBattle(endless,profile);finishReward(endless);check(endless.chapter==4 and profile.bestEndless==3)
local mem={}
love={filesystem={read=function(path)return mem[path] end,write=function(path,bytes)mem[path]=bytes;return true end}}
local Save=require("game.core.save")
mem["progress_v02.df2"]=Codec.encode({version=2,profile=profile,settings={lang="pl",fullscreen=true},run={version=2}})
local migrated=Save.load();check(migrated.version==9 and not migrated.run and migrated.settings.lang=="pl")
-- Open pack save roundtrip and rollback.
shop.screen="shop";shop.shop={offers={{kind="pack",id="sealed_pack"}},sold={}};check(R.buy(shop,1,nil,profile))
data.run=shop;check(Save.write(data));local loaded=Save.load()
check(loaded.run.screen=="pack" and loaded.run.pack.choices[1]==shop.pack.choices[1] and loaded.settings.skin=="violet")
local oldGold=shop.gold;shop.gold=555;check(Save.write(data));check(Save.load().run.gold==555)
mem["progress_v09.df2"]="bad";check(Save.load().run.gold==oldGold and mem["progress_v02.df2"]~=nil)
-- Verify effects, curses, full-slot rewards, fixed choices and exact-once state.
local e={hp=30,status={}}
Status.apply(e,"poison",3);check(Status.tick(e,"poison")==3 and e.hp==27)
Status.apply(e,"poison",2);check(e.status.poison.amount==3 and e.status.poison.turns==3)
for i=1,3 do check(Status.tick(e,"poison")==3) end
check(not e.status.poison and Status.tick(e,"poison")==0)
Status.apply(e,"burn",4);check(Status.tick(e,"burn")==4);check(Status.tick(e,"burn")==4 and not e.status.burn)
local test=R.new("warrior","campaign",profile);local tp=test.player
check(Trinkets.add(tp,"cursed_blade") and Trinkets.bonus(tp,"atk")==4 and Trinkets.bonus(tp,"def")==-1)
check(Trinkets.remove(tp,1)=="cursed_blade" and Trinkets.bonus(tp,"def")==0)
tp.cards={"ember","moon","scorch","blood"}
local statusBattle=B.new(test,"battle");local enemy=statusBattle.enemies[1];enemy.hp=50;enemy.maxhp=50;enemy.armor=0;enemy.armorBonus=0;enemy.intent=1
tp.hp=10;statusBattle.phase="rolled";statusBattle.roll={attack=1,defense=0,target=1}
check(B.commit(statusBattle,tp)=="next");check(enemy.status.poison and enemy.status.bleed and enemy.status.poison.turns==2 and enemy.status.bleed.turns==1)
statusBattle.phase="rolled";statusBattle.roll={attack=12,defense=0,target=1}
check(B.commit(statusBattle,tp)~=nil and tp.hp>10)
-- Poison/burn ticks can eliminate a foe before its counter.
local tickFight=B.new(test,"battle");local ef=tickFight.enemies[1];ef.hp=1;ef.intent=999
tp.atk=-100;tp.cards={};Status.apply(ef,"burn",1)
tickFight.phase="rolled";tickFight.roll={attack=1,defense=0,target=1}
check(not next(B.counterTargets(tickFight,tp)));check(B.commit(tickFight,tp)=="won")
tp.atk=4;tp.hp=1
R.prepareReward(test,"boss",50,40,2);check(test.reward.stage=="drop" and #test.reward.choices==3 and tp.hp==tp.maxhp)
local chosen=test.reward.choices[1]
for _,id in ipairs(test.reward.choices) do local t=C.find(C.cards,id).tier;check(t~="common" and t~="uncommon") end
data.run=test;check(Save.write(data));local rr=Save.load().run
check(rr.reward.choices[1]==chosen and rr.reward.levels==2)
check(not R.reward(rr));check(R.pickReward(rr,1));check(not R.pickReward(rr,1));check(rr.reward.stage=="level")
check(#rr.reward.levelOptions==3 and Save.write({version=9,profile=profile,settings=data.settings,run=rr}))
local levelCopy=Save.load().run;check(levelCopy.reward.levelOptions[1]==rr.reward.levelOptions[1])
check(R.pickLevel(rr,1) and rr.reward.levels==1);check(R.pickLevel(rr,1) and rr.reward.stage=="done")
check(not R.pickLevel(rr,1));check(R.reward(rr) and rr.chapter==2 and rr.player.hp==rr.player.maxhp)
R.prepareReward(test,"elite",35,26,0);check(test.reward.drop=="trinket" and #test.reward.choices==3)
check(R.pickReward(test,1) and #tp.trinkets==1 and not R.pickReward(test,2));check(R.reward(test))
for _,t in ipairs(C.trinkets) do if #tp.trinkets<5 and not Trinkets.owns(tp,t.id) and (not t.unlock or tp.unlocks[t.unlock]) then check(Trinkets.add(tp,t.id)) end end
local balance=test.gold;R.prepareReward(test,"elite",35,26,0);check(test.reward.stage=="done" and test.gold==balance+20)
local dropCount=0
for i=1,2000 do R.prepareReward(test,"battle",18,12,0);if test.reward.drop then dropCount=dropCount+1 end end
check(dropCount>440 and dropCount<560,"25% drop")
-- v0.3 migration preserves counters and selected skin, not the old active run.
local old03={version=3,profile=R.profile(),settings={lang="pl",fullscreen=true,skin="ember"},run={version=3}}
old03.profile.specials=11;old03.profile.packs=7;mem["progress_v03.df2"]=Codec.encode(old03)
mem["progress_v09.df2"]=nil;mem["progress_v09.backup.df2"]=nil
local m03=Save.load();check(m03.version==9 and not m03.run and m03.profile.specials==11 and m03.profile.packs==7 and m03.settings.skin=="ember")
local oldBytes=mem["progress_v03.df2"]
local statusRun=R.new("warrior","campaign",profile);R.startBattle(statusRun,"battle")
Status.apply(statusRun.battle.enemies[1],"poison",4)
check(B.selectAction(statusRun.battle,statusRun.player,Actions.list(statusRun.player)[1].id));check(R.beginRoll(statusRun))
data.run=statusRun;check(Save.write(data));local hydrated=Save.load().run
check(hydrated.battle.enemies[1].status.poison.amount==4 and hydrated.battle.enemies[1].status.poison.turns==3 and hydrated.battle.roll.attack==statusRun.battle.roll.attack)
check(mem["progress_v03.df2"]==oldBytes)
-- Deterministic map, rolls, shop, and continuation after codec roundtrip.
local p1,p2=R.profile(),R.profile()
local a1,a2=R.new("warrior","campaign",p1,"same seed"),R.new("warrior","campaign",p2,"same seed")
local function equal(a,b)
 if type(a)~=type(b) then return false end
 if type(a)~="table" then return a==b end
 for k,v in pairs(a) do if not equal(v,b[k]) then return false end end
 for k in pairs(b) do if a[k]==nil then return false end end
 return true
end
check(equal(a1.map,a2.map) and a1.seed==a2.seed)
check(equal(R.chapterMap(a1.seed,2),R.chapterMap(a2.seed,2)))
check(R.chooseNode(a1,1,3,p1) and R.chooseNode(a2,1,3,p2))
check(equal(a1.battle,a2.battle))
check(B.selectAction(a1.battle,a1.player,Actions.list(a1.player)[1].id) and B.selectAction(a2.battle,a2.player,Actions.list(a2.player)[1].id));check(R.beginRoll(a1) and R.beginRoll(a2) and equal(a1.battle.roll,a2.battle.roll))
a2=Codec.decode(Codec.encode(a2))
check(R.commit(a1,p1) and R.commit(a2,p2) and equal(a1,a2))
R.openShop(a1,p1);R.openShop(a2,p2);check(equal(a1.shop,a2.shop))
check(#C.cards==42 and #C.trinkets==24 and #C.events==15)
check(not Cards.add(a1.player,"worldbreaker") and not Trinkets.add(a1.player,"phoenix"))
local prog=require("game.core.progress")
check(profile.difficulty>=2 and #profile.history>=1 and profile.history[1].outcome=="won")
local veteran=R.new("warrior","campaign",profile,128,2);check(veteran and not R.new("warrior","campaign",profile,128,3))
prog.finish(profile,veteran,"won");check(profile.difficulty==3 and profile.flags.veteran and profile.veteranWins==1 and not prog.finish(profile,veteran,"won"))
local r5=R.new("warrior","campaign",profile,55,3);check(r5)
-- Synergies, curse reversal, one-use revive and boss phases.
local pl=r5.player;pl.unlocks.chapter2=true
check(Trinkets.add(pl,"venom_fang"));pl.cards={"ember","venom_rune"}
local plan=B.plan(pl,{attack=1,defense=0});check(plan.status.poison>=5)
check(Trinkets.add(pl,"phoenix"))
local hp=pl.maxhp;check(Trinkets.add(pl,"cursed_mirror") and pl.maxhp==hp-10)
check(Trinkets.remove(pl,#pl.trinkets)=="cursed_mirror" and pl.maxhp==hp)
pl.cards={};pl.hp=1;pl.atk=0;pl.def=0
local fight=B.new(r5,"battle");fight.enemies[1].intent=999;fight.enemies[1].intentKind="attack";fight.phase="rolled";fight.roll={attack=1,defense=0,target=1}
check(B.commit(fight,pl)=="next" and pl.revived and pl.hp>0)
fight.enemies[1].intent=999;fight.enemies[1].intentKind="attack";fight.phase="rolled";fight.roll={attack=1,defense=0,target=1};check(B.commit(fight,pl)=="lost")
pl.hp=pl.maxhp;pl.def=999
local lich=B.new(r5,"boss");lich.enemies[1].hp=math.floor(lich.enemies[1].maxhp*.5)
lich.phase="rolled";lich.roll={attack=1,defense=0,target=1}
check(B.commit(lich,pl)=="next" and lich.enemies[1].bossPhase==2 and #lich.enemies==2)
local final=B.new(r5,"final");final.enemies[1].hp=math.floor(final.enemies[1].maxhp*.25)
final.phase="rolled";final.roll={attack=1,defense=0,target=1}
check(B.commit(final,pl)=="next" and final.enemies[1].bossPhase==3)
r5.chapter=2;pl.hp=pl.maxhp;pl.def=0
local infernal=B.new(r5,"boss");infernal.enemies[1].hp=math.floor(infernal.enemies[1].maxhp*.5);infernal.enemies[1].intent=20;infernal.enemies[1].intentKind="special"
infernal.phase="rolled";infernal.roll={attack=1,defense=0,target=1}
check(B.commit(infernal,pl)=="next" and infernal.enemies[1].bossPhase==2 and infernal.playerBurn.turns==1)
r5.chapter=3;pl.hp=pl.maxhp;pl.def=999
local titan=B.new(r5,"boss");titan.enemies[1].hp=math.floor(titan.enemies[1].maxhp*.5)
titan.phase="rolled";titan.roll={attack=1,defense=0,target=1}
check(B.commit(titan,pl)=="next" and titan.enemies[1].bossPhase==2 and titan.enemies[1].armorBonus==5)
local m=Map.generate();local revealed=Map.reveal(m,5);check(revealed==5)
-- Every node reachable, and no path can skip the mini-boss.
for seed=1,350 do
 local rr=R.new("warrior","campaign",R.profile(),seed)
 local routes,min,max=0,999,0
 local function visit(row,lane,len,minis)
   local node=rr.map.rows[row][lane];if node.kind=="elite" then minis=minis+1 end
   if node.kind=="boss" then check(minis==1 and len>=8 and len<=12);routes=routes+1;min=math.min(min,len);max=math.max(max,len);return end
   check(#node.next>0)
   for _,e in ipairs(node.next) do visit(e.row,e.lane,len+1,minis) end
 end
 visit(1,3,1,0);check(routes>0 and max>min)
end
local legacy={version=4,profile={version=1,flags={chapter=true},runs=8,wins=1,battles=52,bestChapter=3,bestEndless=2,specials=15,packs=5,events=12},settings={lang="en",fullscreen=false,skin="ember"},run={version=4}}
mem["progress_v09.df2"]=nil;mem["progress_v09.backup.df2"]=nil;mem["progress_v04.df2"]=Codec.encode(legacy)
local migrated05=Save.load();check(migrated05.version==9 and not migrated05.run and migrated05.profile.difficulty==2 and migrated05.profile.flags.battles10 and migrated05.profile.flags.events10 and migrated05.settings.skin=="ember")
print("Normal card drops: "..dropCount.."/2000")
print("Core checks passed: "..tests.."; defense offers "..defenseCount.."/"..n)
