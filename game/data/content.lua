local C = {}
-- IDs are stable: save files and asset names refer to these, not translated names.
C.classes = {
  {id="warrior", en="Warrior", pl="Wojownik", hp=46, die=12, atk=4, def=2, skill="Power Strike", skillPL="Potężny cios", desc="Max: +8 damage and +2 guard.", descPL="Maks.: +8 obrażeń i +2 osłony."},
  {id="mage", en="Mage", pl="Mag", hp=40, die=8, atk=6, def=2, skill="Fireball", skillPL="Kula ognia", desc="Max: +5 damage, ignores armor.", descPL="Maks.: +5 obrażeń, ignoruje pancerz."},
  {id="rogue", en="Rogue", pl="Łotrzyk", hp=42, die=6, atk=7, def=2, skill="Backstab", skillPL="Cios w plecy", desc="Max: +7 damage, ignores armor.", descPL="Maks.: +7 obrażeń, ignoruje pancerz."},
  {id="barb", en="Barbarian", pl="Barbarzyńca", hp=54, die=20, atk=1, def=1, skill="Rage", skillPL="Furia", desc="Max: +12 damage.", descPL="Maks.: +12 obrażeń."},
  {id="monk", en="Monk", pl="Mnich", hp=40, die=1, atk=6, def=2, skill="Inner Light", skillPL="Wewnętrzne światło", desc="Always special: +1 damage, heal 1.", descPL="Zawsze specjalny: +1 obrażenie, leczy 1."},
  {id="paladin", en="Paladin", pl="Paladyn", hp=50, die=10, atk=5, def=2, skill="Smite", skillPL="Porażenie", desc="Max: +5 damage and +5 guard.", descPL="Maks.: +5 obrażeń i +5 osłony.", unlock="chapter"},
  {id="ranger", en="Ranger", pl="Łowca", hp=42, die=16, atk=3, def=2, skill="Volley", skillPL="Salwa", desc="Max: +4 damage and splash damage.", descPL="Maks.: +4 obrażenia i trafienie innych wrogów.", unlock="elite"},
  {id="necromancer", en="Necromancer", pl="Nekromanta", hp=38, die=4, atk=7, def=2, skill="Siphon", skillPL="Wysysanie życia", desc="Max: +4 piercing damage, heal 2.", descPL="Maks.: +4 obrażenia przebijające, leczy 2.", unlock="campaign"}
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
 {id="sword",en="Tempered Blade",pl="Hartowane ostrze",desc="+2 attack",descPL="+2 ataku",cost=24,stat="atk",amount=2},
 {id="shield",en="Iron Bulwark",pl="Żelazna tarcza",desc="+1 passive guard (cap 4)",descPL="+1 stałej osłony (maks. 4)",cost=23,stat="def",amount=1},
 {id="staff",en="Runed Staff",pl="Runiczna laska",desc="+2 special damage (cap 6)",descPL="+2 obrażeń specjalnych (maks. 6)",cost=20,stat="power",amount=2},
 {id="potion",en="Healing Draught",pl="Eliksir leczenia",desc="Heal 18 HP",descPL="Leczy 18 PŻ",cost=14,stat="heal",amount=18},
 {id="heart",en="Ember Heart",pl="Serce żaru",desc="+8 maximum HP and heal 8",descPL="+8 maks. PŻ i leczenie 8",cost=27,stat="maxhp",amount=8},
 {id="artifact",en="Fate Relic",pl="Relikt losu",desc="One attack reroll per battle",descPL="Jeden przerzut ataku na walkę",cost=32,stat="reroll",amount=1}
}
C.defenseDice={
 {id="def_d4",en="Guard die d4",pl="Kość obrony d4",cost=30,sides=4},
 {id="def_d6",en="Guard die d6",pl="Kość obrony d6",cost=46,sides=6,unlock="chapter"},
 {id="def_d8",en="Guard die d8",pl="Kość obrony d8",cost=65,sides=8,unlock="campaign"}
}
C.cards={
 {id="ember",en="Ember Mark",pl="Znak żaru",tier="common",cost=18,effect="damage",amount=3,band="low"},
 {id="iron",en="Iron Sigil",pl="Żelazna pieczęć",tier="common",cost=19,effect="guard",amount=3,band="mid"},
 {id="herb",en="Verdant Seal",pl="Zielona pieczęć",tier="common",cost=21,effect="heal",amount=2,band="high"},
 {id="pierce",en="Piercing Rune",pl="Runa przebicia",tier="rare",cost=32,effect="pierce",amount=5,band="mid"},
 {id="ash_ward",en="Ward of Ash",pl="Popielna osłona",tier="rare",cost=34,effect="guard",amount=5,band="low"},
 {id="blood",en="Blood Rune",pl="Krwawa runa",tier="rare",cost=36,effect="heal",amount=5,band="high"},
 {id="soulflare",en="Soulflare",pl="Płomień duszy",tier="epic",cost=52,effect="pierce",amount=7,band="high"},
 {id="bastion",en="Obsidian Bastion",pl="Obsydianowy bastion",tier="epic",cost=54,effect="guard",amount=7,band="mid"},
 {id="harvest",en="Soul Harvest",pl="Żniwa dusz",tier="epic",cost=58,effect="heal",amount=7,band="low"}
}
function C.find(list,id)
  for _,v in ipairs(list) do if v.id==id then return v end end
end
return C
