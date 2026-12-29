-- Each class has three distinct basic actions, two starting skills, and
-- three discoverable skills (choose one on levels 3 and 5).
local A={energyCaps={warrior=7,mage=10,rogue=4,barb=3,monk=9,paladin=6,ranger=5,necromancer=8},learnLevels={[3]=true,[5]=true}}
local function action(id,en,pl,damage,guard,cost,cd,mods)
  local a={id=id,en=en,pl=pl,mult=damage,guard=guard,cost=cost or 0,cd=cd or 0}
  for k,v in pairs(mods or {}) do a[k]=v end return a
end
local f=action
A.classes={
 warrior={passive={"Riposte: deal up to 3 damage after blocking; low rolls +2 guard.","Riposta: do 3 obrażeń po bloku; niski rzut +2 osłony."},color={.86,.68,.39},basic={
 f("slash","Slash","Cięcie",1,0),f("brace","Brace","Zaparcie",.60,3),f("cleave","Cleave","Rozmach",1.38,-2)},
 skills={f("shieldbash","Shield Bash","Uderzenie tarczą",.90,3,2,2,{interrupt=true,stun=1}),f("warcry","War Cry","Okrzyk bojowy",1.2,0,3,3,{vulnerability=1,splash=3})},
 learn={f("ironwall","Iron Wall","Żelazny mur",.65,8,2,2,{heal=2}),f("executioner","Executioner","Kat",1.55,-1,3,3,{pierce=3}),f("rally","Rally","Mobilizacja",1,2,2,2,{heal=5})}},
 mage={passive={"Mana: low rolls grant +1 energy and Burn 1.","Mana: niski rzut daje +1 energii i podpalenie 1."},color={.56,.68,1},basic={
 f("bolt","Arcane Bolt","Pocisk",1,0),f("ward","Arcane Ward","Bariera",.60,3),f("overload","Overload","Przeciążenie",1.30,-2,0,0,{burn=1})},
 skills={f("frost","Frost Nova","Lodowa nova",.95,2,2,2,{freeze=1,interrupt=true}),f("meteor","Meteor","Meteor",1.28,-1,3,3,{burn=3,splash=4})},
 learn={f("arcane_shatter","Shatter","Rozbicie",1.1,0,2,2,{vulnerability=1,pierce=3}),f("mana_shield","Mana Shield","Tarcza many",.75,7,2,2,{heal=2,reroll=true}),f("wildfire","Wildfire","Pożoga",1.1,0,3,3,{burn=4,splash=4})}},
 rogue={passive={"Combo: each hit builds combo; at 3, +3 damage. Low rolls +3 guard (evasion).","Combo: trafienia budują combo; przy 3 +3 obr. Niski rzut +3 osłony (unik)."},color={.44,.90,.64},basic={
 f("stab","Stab","Pchnięcie",1,0),f("sidestep","Sidestep","Unik",.62,3),f("ambush","Ambush","Zasadzka",1.28,-2,0,0,{pierce=1})},
 skills={f("sap","Sap","Ogłuszenie",.88,2,2,2,{stun=1,interrupt=true}),f("flurry","Flurry","Seria ciosów",1.35,-1,3,3,{bleed=3})},
 learn={f("smoke","Smoke Bomb","Bomba dymna",.68,7,2,2,{weakness=1}),f("assassinate","Assassinate","Zabójstwo",1.55,-2,3,3,{pierce=4}),f("venomblade","Venom Blade","Jadowite ostrze",1,1,2,2,{poison=3})}},
 barb={passive={"Rage: taking damage or low rolls adds rage (max 4); rage adds damage.","Furia: utrata HP lub niski rzut daje furię (maks. 4); furia dodaje obr."},color={1,.38,.28},basic={
 f("chop","Chop","Rąbnięcie",1,0),f("endure","Endure","Wytrzymaj",.62,3),f("reckless","Reckless Swing","Szalony cios",1.40,-3)},
 skills={f("headbutt","Headbutt","Uderzenie głową",.95,1,2,2,{stun=1,interrupt=true}),f("whirlwind","Whirlwind","Wir ostrzy",1.22,-1,3,3,{splash=6,bleed=2})},
 learn={f("bloodrage","Blood Rage","Krwawa furia",1.25,0,3,3,{lifesteal=6}),f("tremor","Tremor","Wstrząs",1,2,2,2,{weakness=1,splash=4}),f("unyielding","Unyielding","Nieugięty",.75,7,2,2,{heal=3})}},
 monk={passive={"Focus: low/mid rolls build focus; high rolls spend it for +2 damage each. Low rolls heal 2.","Skupienie: niskie/średnie rzuty budują skupienie; wysokie zużywają je (+2 obr./pkt). Niskie leczą 2."},color={.90,.74,1},basic={
 f("palm","Palm Strike","Cios dłonią",1,0),f("meditate","Meditate","Medytacja",.60,3,0,0,{heal=1}),f("dragon","Dragon Kick","Kopnięcie smoka",1.38,-2)},
 skills={f("pressure","Pressure Point","Punkt nacisku",.95,2,2,2,{interrupt=true,weakness=1}),f("innerheal","Inner Harmony","Harmonia",.85,4,3,3,{heal=7,reroll=true})},
 learn={f("stillness","Stillness","Spokój",.70,7,2,2,{freeze=1}),f("comet","Comet Palm","Kometa",1.45,-1,3,3,{pierce=4}),f("renewal","Renewal","Odnowa",.95,1,2,2,{lifesteal=5})}},
 paladin={passive={"Radiance: up to 4 extra damage from guard; low rolls +2 guard.","Blask: do 4 dodatkowych obr. z osłony; niski rzut +2 osłony."},color={1,.88,.48},basic={
 f("smite","Smite","Porażenie",1,0),f("bulwark","Bulwark","Bastion",.55,4),f("judgement","Judgement","Sąd",1.38,-3)},
 skills={f("seal","Seal of Light","Pieczęć światła",.9,3,2,2,{interrupt=true,weakness=1}),f("consecrate","Consecrate","Konsekracja",1.05,2,3,3,{heal=5,splash=4})},
 learn={f("sanctuary","Sanctuary","Sanktuarium",.7,8,2,2,{heal=2}),f("divine","Divine Wrath","Boski gniew",1.4,-1,3,3,{pierce=4}),f("atonement","Atonement","Pokuta",1,2,2,2,{lifesteal=5})}},
 ranger={passive={"Mark: repeated attacks against a marked foe gain +4 piercing damage; low rolls gain +1 energy and +1 guard.","Znamię: kolejny atak na oznaczony cel +4 przebicia; niski rzut +1 energii i +1 osłony."},color={.48,.78,.42},basic={
 f("shot","Quick Shot","Szybki strzał",1,0),f("cover","Take Cover","Kryjówka",.63,3),f("aim","Aimed Shot","Celny strzał",1.30,-2,0,0,{pierce=2})},
 skills={f("pin","Pinning Shot","Strzał wiążący",.92,2,2,2,{interrupt=true,weakness=1}),f("rain","Arrow Rain","Deszcz strzał",1.10,0,3,3,{splash=7,bleed=2})},
 learn={f("frost_arrow","Frost Arrow","Lodowa strzała",1,2,2,2,{freeze=1}),f("sniper","Sniper","Snajper",1.45,-2,3,3,{pierce=5}),f("poison_arrow","Poison Arrow","Zatruta strzała",1,1,2,2,{poison=3})}},
 necromancer={passive={"Souls: kills and low rolls add souls (max 4). Minion attacks consume souls for bonus damage.","Dusze: zabicia i niskie rzuty dają dusze (maks. 4). Sługa zużywa dusze na dodatkowe obrażenia."},color={.77,.42,.90},basic={
 f("curse","Curse","Klątwa",1,0),f("boneguard","Bone Guard","Kościana osłona",.62,3),f("drain","Drain","Wysysanie",1.25,-2,0,0,{lifesteal=2})},
 skills={f("bonebind","Bone Bind","Więzy kości",.9,2,2,2,{interrupt=true,freeze=1}),f("raise","Raise Servant","Wskrześ sługę",.9,1,3,3,{summon=3})},
 learn={f("plague","Plague","Zaraza",1,1,2,2,{poison=3}),f("soulrend","Soul Rend","Rozdarcie duszy",1.45,-2,3,3,{pierce=4}),f("deathward","Death Ward","Pieczęć śmierci",.7,7,2,2,{lifesteal=4})}}
}
-- Basic actions have distinct tactical roles, not just different damage multipliers.
-- High defense rolls grant a class-specific Perfect Guard reaction once per enemy phase.
A.reactions={
 warrior={"Riposte","Riposta","Extra counter damage when blocking.","Dodatkowe obrażenia kontry po bloku."},
 mage={"Mana Barrier","Bariera many","Adds 3 guard before first attack; +1 energy.","Dodaje 3 osłony przed pierwszym atakiem; +1 energii."},
 rogue={"Perfect Dodge","Perfekcyjny unik","Avoids direct damage from the first damaging enemy attack.","Unika bezpośrednich obrażeń pierwszego groźnego ataku."},
 barb={"Retaliation","Odwrotna furia","Counter for 4 damage and gain 1 rage.","Kontra za 4 obrażenia i +1 furii."},
 monk={"Flow","Przepływ","Heal 3 HP and gain 1 focus.","Leczy 3 PŻ i daje 1 skupienia."},
 paladin={"Divine Guard","Boska obrona","Adds 3 guard and heals 2 HP.","Dodaje 3 osłony i leczy 2 PŻ."},
 ranger={"Evasive Shot","Strzał z uniku","Reduce first incoming attack by 50%, counter for 2.","Zmniejsza pierwszy atak o 50%, kontra za 2."},
 necromancer={"Bone Aegis","Egida kości","Gain 1 soul and heal 2 HP.","Daje 1 duszę i leczy 2 PŻ."}
}
for _,d in pairs(A.classes) do
 d.basic[1].family="attack";d.basic[1].mult=1.10
 d.basic[2].family="defend";d.basic[2].mult=.42;d.basic[2].guard=d.basic[2].guard+2
 d.basic[3].family="break";d.basic[3].mult=0.94;d.basic[3].guard=math.min(-1,d.basic[3].guard)
 for _,list in ipairs({d.skills,d.learn}) do
   for _,a in ipairs(list) do a.family=(a.guard>=6 and "defend" or "skill") end
 end
end
A.classes.ranger.basic[1].mult=1.18
A.classes.ranger.basic[2].guard=A.classes.ranger.basic[2].guard+1
-- Only exceptional hard control, multi-target finishers or major sustain retain cooldown.
local exceptional={shieldbash=2,frost=2,meteor=2,sap=2,headbutt=2,innerheal=2,stillness=2,consecrate=2,rain=2,frost_arrow=2,bonebind=2,raise=3}
local costs={shieldbash=2,frost=2,sap=2,headbutt=2,stillness=3,frost_arrow=2,bonebind=2,raise=4,innerheal=3,consecrate=4,meteor=4,rain=3,ironwall=3,smoke=3,sanctuary=3,mana_shield=3}
for _,class in pairs(A.classes) do for _,list in ipairs({class.skills,class.learn}) do
 for _,a in ipairs(list) do a.cd=exceptional[a.id] or 0;a.cost=costs[a.id] or a.cost end
end end
function A.energyLimit(class) return assert(A.energyCaps[class], "Unknown class energy limit") end
function A.family(a) return a and a.family or "attack" end
function A.list(p)
 local d=A.classes[p.class];local out={}
 for _,a in ipairs(d.basic) do out[#out+1]=a end
 for _,a in ipairs(d.skills) do out[#out+1]=a end
 for _,id in ipairs(p.skills or {}) do for _,a in ipairs(d.learn) do if a.id==id then out[#out+1]=a end end end
 return out
end
function A.find(p,id) for _,a in ipairs(A.list(p)) do if a.id==id then return a end end end
function A.learnOptions(p)
 local out={};for _,a in ipairs(A.classes[p.class].learn) do if not A.find(p,a.id) then out[#out+1]=a.id end end;return out
end
function A.learnEntry(p,id) for _,a in ipairs(A.classes[p.class].learn) do if a.id==id then return a end end end
return A
