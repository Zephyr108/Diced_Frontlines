local C = {}
-- IDs are stable: save files and asset names refer to these, not translated names.
C.classes = {
  {id="warrior", en="Warrior", pl="Wojownik", hp=42, dice={12,6,6}, atk=1, def=1, skill="Power Strike", skillPL="Potężny cios", desc="Strike for value + 3.", descPL="Zadaje obrażenia: wynik + 3."},
  {id="mage", en="Mage", pl="Mag", hp=32, dice={8,8,6}, atk=0, def=0, skill="Fireball", skillPL="Kula ognia", desc="Piercing damage: value + 4.", descPL="Obrażenia przebijające: wynik + 4."},
  {id="rogue", en="Rogue", pl="Łotrzyk", hp=36, dice={10,6,6}, atk=1, def=0, skill="Backstab", skillPL="Cios w plecy", desc="Double value on a roll of 5 or more.", descPL="Podwójny wynik, jeśli wypadnie co najmniej 5."},
  {id="barb", en="Barbarian", pl="Barbarzyńca", hp=48, dice={20,4,4}, atk=0, def=0, skill="Rage", skillPL="Furia", desc="Value + 2; twice the value on 10+.", descPL="Wynik + 2; przy 10+ podwójny wynik."},
  {id="monk", en="Monk", pl="Mnich", hp=40, dice={8,6,4}, atk=0, def=2, skill="Inner Light", skillPL="Wewnętrzne światło", desc="Heal half the value (rounded up), strike for value + 1.", descPL="Leczy połowę wyniku (w górę), zadaje wynik + 1."},
  {id="paladin", en="Paladin", pl="Paladyn", hp=46, dice={10,8,4}, atk=0, def=2, skill="Smite", skillPL="Porażenie", desc="Strike for value + 1; gain 3 guard.", descPL="Zadaje wynik + 1; dodaje 3 osłony.", unlock="chapter"},
  {id="ranger", en="Ranger", pl="Łowca", hp=36, dice={10,8,6}, atk=1, def=0, skill="Volley", skillPL="Salwa", desc="Damage every enemy for the value.", descPL="Zadaje wszystkim wrogom obrażenia równe wynikowi.", unlock="elite"},
  {id="necromancer", en="Necromancer", pl="Nekromanta", hp=34, dice={12,6,4}, atk=0, def=0, skill="Siphon", skillPL="Wysysanie życia", desc="Pierce for the value; heal half actual damage.", descPL="Przebija pancerz; leczy połowę zadanych obrażeń.", unlock="campaign"}
}
C.chapters = {
  {id="crypt", en="The Hollow Crypt", pl="Pusta krypta", normal={
    {id="skeleton",en="Skeleton",pl="Szkielet",hp=21,die=8,armor=1},
    {id="ghoul",en="Ghoul",pl="Ghul",hp=25,die=10,armor=0},
    {id="wraith",en="Wraith",pl="Upiór",hp=19,die=9,armor=2}},
   elite={id="gravekeeper",en="Gravekeeper",pl="Strażnik grobów",hp=39,die=12,armor=2,trait="drain"},
   boss={id="lich",en="The Lich",pl="Lisz",hp=62,die=12,armor=2,trait="drain"}},
  {id="inferno",en="The Ashen March",pl="Popielny marsz",normal={
    {id="imp",en="Imp",pl="Chochlik",hp=27,die=10,armor=0},
    {id="hellion",en="Hellion",pl="Piekielnik",hp=34,die=12,armor=1},
    {id="succubus",en="Succubus",pl="Sukkub",hp=29,die=11,armor=1}},
   elite={id="ash_knight",en="Ash Knight",pl="Popielny rycerz",hp=49,die=13,armor=2,trait="burn"},
   boss={id="infernal_overlord",en="Infernal Overlord",pl="Piekielny władca",hp=83,die=15,armor=2,trait="burn"}},
  {id="forge",en="The Iron Dominion",pl="Żelazne dominium",normal={
    {id="iron_golem",en="Iron Golem",pl="Żelazny golem",hp=39,die=12,armor=3},
    {id="steam_warden",en="Steam Warden",pl="Parowy strażnik",hp=34,die=13,armor=2},
    {id="mecha_colossus",en="Mecha Colossus",pl="Mechaniczny kolos",hp=43,die=14,armor=2}},
   elite={id="forge_guardian",en="Forge Guardian",pl="Strażnik kuźni",hp=63,die=15,armor=4,trait="fortify"},
   boss={id="mechanical_titan",en="Mechanical Titan",pl="Mechaniczny tytan",hp=100,die=16,armor=3,trait="fortify"}}
}
C.final = {id="fatebreaker",en="The Fatebreaker",pl="Łamacz losu",hp=125,die=18,armor=3,trait="fate"}
C.items = {
 {id="sword",en="Tempered Blade",pl="Hartowane ostrze",desc="+2 attack",descPL="+2 ataku",cost=22,stat="atk",amount=2},
 {id="shield",en="Iron Bulwark",pl="Żelazna tarcza",desc="+2 guard",descPL="+2 osłony",cost=20,stat="def",amount=2},
 {id="staff",en="Runed Staff",pl="Runiczna laska",desc="+2 skill power",descPL="+2 mocy umiejętności",cost=24,stat="power",amount=2},
 {id="potion",en="Healing Draught",pl="Eliksir leczenia",desc="Heal 16 HP",descPL="Leczy 16 PŻ",cost=14,stat="heal",amount=16},
 {id="heart",en="Ember Heart",pl="Serce żaru",desc="+8 maximum HP and heal 8",descPL="+8 maks. PŻ i leczenie 8",cost=27,stat="maxhp",amount=8},
 {id="artifact",en="Fate Relic",pl="Relikt losu",desc="One reroll per battle",descPL="Jeden przerzut na walkę",cost=30,stat="reroll",amount=1},
 {id="die_d10",en="Tempered d10",pl="Hartowana d10",desc="Upgrade smallest die to at least d10",descPL="Najmniejsza kość ma co najmniej d10",cost=30,stat="die",amount=10,unlock="chapter"},
 {id="die_d12",en="Obsidian d12",pl="Obsydianowa d12",desc="Upgrade smallest die to at least d12",descPL="Najmniejsza kość ma co najmniej d12",cost=38,stat="die",amount=12,unlock="campaign"}
}
C.diceUnlocks = {{id="standard",en="Class dice",pl="Kości klasy"},{id="veteran",en="Veteran d8",pl="Kość weterana d8",sides=8,unlock="elite"},{id="ascendant",en="Ascendant d10",pl="Kość mistrza d10",sides=10,unlock="campaign"}}
function C.find(list,id)
  for _,v in ipairs(list) do if v.id==id then return v end end
end
return C
