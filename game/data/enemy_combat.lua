-- Fixed, distinct enemy dice. Force (old base die) scales damage, not the number of faces.
local E={}
local function entry(die,role,en,pl,desc,descPL,mods)
  local t={die=die,role=role,en=en,pl=pl,desc=desc,descPL=descPL}
  for k,v in pairs(mods or {}) do t[k]=v end
  return t
end
E.types={
 skeleton=entry(6,"guard","Twin Strike","Podwójne cięcie","+2 damage, split into two blows.","+2 obrażenia, dwa ciosy.",{damage=2,twin=true}),
 ghoul=entry(8,"attack","Feast","Uczta","Restores 4 HP.","Odnawia 4 PŻ.",{heal=4,enrage=true}),
 wraith=entry(10,"buff","Phase Blade","Widmowe ostrze","Bypasses up to 3 guard.","Omija do 3 osłony.",{pierce=3}),
 gravekeeper=entry(12,"guard","Bone Lock","Kościany uścisk","Drains 1 hero energy.","Odbiera 1 energii bohatera.",{drain=1,cards={"grave_rune"},enrage=true}),
 lich=entry(14,"heal","Soul Communion","Komunia dusz","Heals all living foes by 3.","Leczy wszystkich żywych wrogów o 3.",{teamheal=3,cards={"grave_rune","dark_ward"}}),
 imp=entry(4,"buff","Spark","Iskra","Burns hero for 1 × 2.","Podpala bohatera 1 × 2.",{burn=1}),
 hellion=entry(16,"attack","Rending Blow","Rozdarcie","+3 damage; next hero guard −1.","+3 obrażenia; kolejna osłona bohatera −1.",{damage=3,shred=1,enrage=true}),
 succubus=entry(9,"heal","Allure","Urok","Heals 4 HP and drains 1 energy.","Leczy 4 PŻ i odbiera 1 energii.",{heal=4,drain=1}),
 ash_knight=entry(18,"guard","Ash Mantle","Popielny płaszcz","+4 armor next turn and Burn 1.","+4 pancerza w następnej turze i podpalenie 1.",{armor=4,burn=1,cards={"ember_edge"},enrage=true}),
 infernal_overlord=entry(20,"attack","Hellfire Crown","Piekielna korona","+2 damage and Burn 2 × 2.","+2 obrażenia i podpalenie 2 × 2.",{damage=2,burn=2,cards={"ember_edge","blood_oath"},enrage=true}),
 iron_golem=entry(11,"guard","Iron Shell","Żelazna skorupa","+5 armor next turn.","+5 pancerza w następnej turze.",{armor=5}),
 steam_warden=entry(13,"buff","Scalding Jet","Strumień pary","Next hero guard −3.","Kolejna osłona bohatera −3.",{shred=3}),
 mecha_colossus=entry(15,"attack","Overclock","Przeciążenie","+3 damage next turn.","+3 obrażenia w następnej turze.",{buff=3,enrage=true}),
 forge_guardian=entry(17,"guard","Forge Barrier","Bariera kuźni","+3 armor for all living foes next turn.","+3 pancerza wszystkim żywym wrogom w następnej turze.",{teamarmor=3,cards={"steel_rune"},enrage=true}),
 mechanical_titan=entry(24,"guard","Titan Protocol","Protokół tytana","+3 armor next turn, drains 1 energy.","+3 pancerza w następnej turze, odbiera 1 energii.",{armor=3,drain=1,cards={"steel_rune","overclock"},enrage=true}),
 fatebreaker=entry(100,"attack","Fate Shatter","Rozbicie losu","+5 damage, restores 5 HP, bypasses 2 guard.","+5 obrażeń, leczy 5 PŻ, omija 2 osłony.",{damage=5,heal=5,pierce=2,cards={"blood_oath","overclock"},enrage=true})
}
E.materials={skeleton="ivory",ghoul="ivory",wraith="violet",gravekeeper="ivory",lich="violet",imp="ember",hellion="crimson",succubus="crimson",ash_knight="obsidian",infernal_overlord="ember",iron_golem="guard",steam_warden="storm",mecha_colossus="default",forge_guardian="guard",mechanical_titan="storm",fatebreaker="violet"}
-- Only elites and bosses hold these cards. Separate from player loot.
E.cards={
 grave_rune={en="Grave Rune",pl="Runa grobu",band="low",effect="heal",amount=2},
 dark_ward={en="Dark Ward",pl="Mroczna osłona",band="high",effect="armor",amount=2},
 ember_edge={en="Ember Edge",pl="Rozżarzone ostrze",band="high",effect="damage",amount=2},
 blood_oath={en="Blood Oath",pl="Krwawa przysięga",band="low",effect="heal",amount=3},
 steel_rune={en="Steel Rune",pl="Stalowa runa",band="low",effect="armor",amount=3},
 overclock={en="Overclock",pl="Przeciążenie",band="high",effect="damage",amount=3}
}
function E.cardActive(c,die,v)
 if c.band=="low" then return v<=math.max(1,math.floor(die*.30)) end
 return v>=math.ceil(die*.75)
end
function E.cardRange(c,die)
 if c.band=="low" then return "1–"..math.max(1,math.floor(die*.30)) end
 return math.ceil(die*.75).."–"..die
end
return E
