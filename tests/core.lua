package.path="./?.lua;"..package.path
local C=require("game.data.content")
local B=require("game.core.battle")
local R=require("game.core.run")
local Map=require("game.core.map")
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
for i,tier in ipairs(Cards.order) do check(rarityCounts[tier]==7-i,"descending rarity pool") end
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
for k=1,100 do
  local m=Map.generate()
  check(not Map.choose(m,2,1),"non-adjacent")
  for row=1,5 do
    local lanes={}
    for lane=1,3 do if Map.available(m,row,lane) then lanes[#lanes+1]=lane end end
    check(#lanes>0);check(Map.choose(m,row,lanes[math.random(#lanes)])~=nil)
  end
  check(m.rows[m.row][m.lane].kind=="boss")
end
check(R.chooseNode(r,1,2,profile))
local b=r.battle;check(b.phase=="ready" and b.roll==nil)
check(not B.commit(b,r.player))
check(B.roll(b,r.player));check(not B.roll(b,r.player))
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
for _,c in ipairs(C.cards) do if #shop.player.cards<6 and not Cards.owns(shop.player,c.id) then check(Cards.add(shop.player,c.id)) end end
local new;for _,c in ipairs(C.cards) do if not Cards.owns(shop.player,c.id) then new=c.id;break end end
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
  for row=1,5 do
    local lane
    for i=1,3 do if Map.available(camp.map,row,i) then if not lane or camp.map.rows[row][i].kind=="elite" then lane=i end end end
    check(R.chooseNode(camp,row,lane,profile))
    if camp.screen=="battle" then finishBattle(camp,profile);check(R.reward(camp,2))
    elseif camp.screen=="shop" then camp.gold=1000;camp.player.hp=1;check(R.buy(camp,1));check(R.leaveShop(camp))
    elseif camp.screen=="rest" then check(R.rest(camp,1))
    elseif camp.screen=="event" then check(R.rollEvent(camp,profile));check(R.finishEvent(camp,camp.event.outcome.kind=="remove" and 0 or nil)) end
  end
end
check(camp.screen=="final_gate" and profile.flags.chapter)
check(R.enterFinal(camp));finishBattle(camp,profile);check(camp.outcome=="won" and profile.flags.campaign and profile.wins==1)
local data={version=3,profile=profile,settings={lang="en",fullscreen=false,skin="default"},run=monk}
check(Achievements.equip(data,"ivory") and Achievements.skin(data).id=="ivory")
check(Achievements.equip(data,"obsidian"))
check(not Achievements.equip(data,"aurora"))
profile.packs=5;check(Achievements.equip(data,"violet"))
local endless=R.new("necromancer","endless",profile);endless.chapter=3;R.startBattle(endless,"boss");finishBattle(endless,profile);check(R.reward(endless,2));check(endless.chapter==4 and profile.bestEndless==3)
local mem={}
love={filesystem={read=function(path)return mem[path] end,write=function(path,bytes)mem[path]=bytes;return true end}}
local Save=require("game.core.save")
mem["progress_v02.df2"]=Codec.encode({version=2,profile=profile,settings={lang="pl",fullscreen=true},run={version=2}})
local migrated=Save.load();check(migrated.version==3 and not migrated.run and migrated.settings.lang=="pl")
-- Open pack save roundtrip and rollback.
shop.screen="shop";shop.shop={offers={{kind="pack",id="sealed_pack"}},sold={}};check(R.buy(shop,1,nil,profile))
data.run=shop;check(Save.write(data));local loaded=Save.load()
check(loaded.run.screen=="pack" and loaded.run.pack.choices[1]==shop.pack.choices[1] and loaded.settings.skin=="violet")
local oldGold=shop.gold;shop.gold=555;check(Save.write(data));check(Save.load().run.gold==555)
mem["progress_v03.df2"]="bad";check(Save.load().run.gold==oldGold and mem["progress_v02.df2"]~=nil)
print("Core checks passed: "..tests.."; defense offers "..defenseCount.."/"..n)
