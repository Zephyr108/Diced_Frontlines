local C = {}
-- IDs are stable: save files and asset names refer to these, not translated names.
C.classes = {
  {id="warrior", en="Warrior", pl="Wojownik", hp=46, die=12, atk=4, def=2, skill="Power Strike", skillPL="Potężny cios", desc="Max: +8 damage and +2 guard.", descPL="Maks.: +8 obrażeń i +2 osłony."},
  {id="mage", en="Mage", pl="Mag", hp=44, die=8, atk=6, def=2, skill="Fireball", skillPL="Kula ognia", desc="Max: +5 damage, ignores armor, Burn 2.", descPL="Maks.: +5 obr., ignoruje pancerz, podpalenie 2."},
  {id="rogue", en="Rogue", pl="Łotrzyk", hp=42, die=6, atk=7, def=2, skill="Backstab", skillPL="Cios w plecy", desc="Max: +7 damage, ignores armor, Bleed 2.", descPL="Maks.: +7 obr., ignoruje pancerz, krwawienie 2."},
  {id="barb", en="Barbarian", pl="Barbarzyńca", hp=54, die=20, atk=1, def=1, skill="Rage", skillPL="Furia", desc="Max: +12 damage.", descPL="Maks.: +12 obrażeń."},
  {id="monk", en="Monk", pl="Mnich", hp=45, die=100, atk=5, def=2, skill="Inner Light", skillPL="Wewnętrzne światło", desc="Attack: ceil(roll/10) + ATK. Max: +20 damage, heal 8, +4 guard.", descPL="Atak: wynik/10 w górę + ATK. Maks.: +20 obr., leczy 8, +4 osłony."},
  {id="paladin", en="Paladin", pl="Paladyn", hp=52, die=10, atk=6, def=2, skill="Smite", skillPL="Porażenie", desc="Max: +5 damage and +5 guard.", descPL="Maks.: +5 obrażeń i +5 osłony.", unlock="chapter"},
  {id="ranger", en="Ranger", pl="Łowca", hp=46, die=16, atk=4, def=2, skill="Volley", skillPL="Salwa", desc="Max: +4 damage and splash damage.", descPL="Maks.: +4 obrażenia i trafienie innych wrogów.", unlock="elite"},
  {id="necromancer", en="Necromancer", pl="Nekromanta", hp=41, die=4, atk=7, def=2, skill="Siphon", skillPL="Wysysanie życia", desc="Max: +4 damage, ignores armor, heal 2, Poison 2.", descPL="Maks.: +4 obr., ignoruje pancerz, leczy 2, trucizna 2.", unlock="campaign"}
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
-- Fixed faces, even as enemy force and HP scale with chapter/difficulty.
local EC=require("game.data.enemy_combat")
local function setDie(e) e.force=e.die;e.die=EC.types[e.id].die end
for _,ch in ipairs(C.chapters) do for _,e in ipairs(ch.normal) do setDie(e) end;setDie(ch.elite);setDie(ch.boss) end
setDie(C.final)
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
 {id="ember",en="Ember Mark",pl="Znak żaru",tier="common",cost=18,effect="poison",amount=2,band="low"},
 {id="iron",en="Iron Sigil",pl="Żelazna pieczęć",tier="common",cost=19,effect="guard",amount=3,band="mid"},
 {id="herb",en="Verdant Seal",pl="Zielona pieczęć",tier="common",cost=21,effect="heal",amount=2,band="high"},
 {id="splinter",en="Bone Splinter",pl="Odłamek kości",tier="common",cost=17,effect="pierce",amount=2,band="high"},
 {id="flint",en="Flint",pl="Krzemień",tier="common",cost=18,effect="damage",amount=3,band="mid"},
 {id="bark",en="Bark Ward",pl="Osłona z kory",tier="common",cost=19,effect="guard",amount=3,band="low"},
 {id="moon",en="Moon Shard",pl="Odłamek księżyca",tier="uncommon",cost=24,effect="bleed",amount=3,band="low"},
 {id="steel",en="Steel Seal",pl="Stalowa pieczęć",tier="uncommon",cost=25,effect="guard",amount=4,band="high"},
 {id="moss",en="Moss Charm",pl="Amulet mchu",tier="uncommon",cost=26,effect="heal",amount=3,band="mid"},
 {id="scorch",en="Scorch",pl="Przypalenie",tier="uncommon",cost=24,effect="burn",amount=3,band="high"},
 {id="thorn",en="Thorn Plate",pl="Ciernista płyta",tier="uncommon",cost=25,effect="guard",amount=4,band="mid"},
 {id="pierce",en="Piercing Rune",pl="Runa przebicia",tier="rare",cost=32,effect="pierce",amount=5,band="mid"},
 {id="ash_ward",en="Ward of Ash",pl="Popielna osłona",tier="rare",cost=38,effect="guard",amount=5,band="low",reroll=true},
 {id="blood",en="Blood Rune",pl="Krwawa runa",tier="rare",cost=36,effect="lifesteal",amount=6,band="high"},
 {id="execution",en="Execution Mark",pl="Znak egzekucji",tier="rare",cost=34,effect="damage",amount=6,band="high"},
 {id="soulflare",en="Soulflare",pl="Płomień duszy",tier="epic",cost=52,effect="burn",amount=5,band="high"},
 {id="bastion",en="Obsidian Bastion",pl="Obsydianowy bastion",tier="epic",cost=54,effect="guard",amount=7,band="mid"},
 {id="harvest",en="Soul Harvest",pl="Żniwa dusz",tier="epic",cost=58,effect="lifesteal",amount=8,band="low"},
 {id="sunblade",en="Sunblade",pl="Ostrze słońca",tier="legendary",cost=78,effect="pierce",amount=10,band="low"},
 {id="aegis",en="Eternal Aegis",pl="Wieczna egida",tier="legendary",cost=82,effect="guard",amount=10,band="high"},
 {id="fate",en="Heart of Fate",pl="Serce losu",tier="mythic",cost=115,effect="pierce",amount=14,band="mid"},
 {id="viper",en="Viper Tooth",pl="Ząb żmii",tier="common",cost=19,effect="poison",amount=2,band="mid"},
 {id="coal",en="Glowing Coal",pl="Rozżarzony węgiel",tier="common",cost=20,effect="burn",amount=2,band="low"},
 {id="barbs",en="Barbed Wire",pl="Drut kolczasty",tier="common",cost=18,effect="bleed",amount=2,band="high"},
 {id="buckler",en="Buckler Rune",pl="Runa puklerza",tier="common",cost=20,effect="guardstrike",amount=3,band="high"},
 {id="droplet",en="Crimson Drop",pl="Krwawa kropla",tier="common",cost=21,effect="lifesteal",amount=2,band="mid"},
 {id="focus_mark",en="Focus Mark",pl="Znak skupienia",tier="common",cost=19,effect="special",amount=5,band="high"},
 {id="venom_rune",en="Venom Rune",pl="Runa jadu",tier="uncommon",cost=25,effect="poisonAmp",amount=2,band="low"},
 {id="kindling",en="Kindling",pl="Rozpałka",tier="uncommon",cost=26,effect="burnAmp",amount=3,band="mid"},
 {id="serrated",en="Serrated Edge",pl="Ząbkowane ostrze",tier="uncommon",cost=25,effect="bleedAmp",amount=3,band="high"},
 {id="spiked_guard",en="Spiked Guard",pl="Kolczasta osłona",tier="uncommon",cost=26,effect="guardstrike",amount=5,band="mid"},
 {id="crimson_seal",en="Crimson Seal",pl="Krwawa pieczęć",tier="uncommon",cost=26,effect="lifesteal",amount=4,band="low"},
 {id="cobra",en="Cobra Sigil",pl="Pieczęć kobry",tier="rare",cost=35,effect="poison",amount=4,band="high"},
 {id="hellfire",en="Hellfire",pl="Piekielny ogień",tier="rare",cost=36,effect="burn",amount=4,band="mid"},
 {id="razor",en="Razor Rune",pl="Runa brzytwy",tier="rare",cost=34,effect="bleed",amount=5,band="low"},
 {id="fate_edge",en="Fate Edge",pl="Ostrze losu",tier="rare",cost=35,effect="special",amount=10,band="high",unlock="battles10"},
 {id="venomstorm",en="Venomstorm",pl="Jadowita burza",tier="epic",cost=55,effect="poisonAmp",amount=5,band="mid",unlock="events10"},
 {id="warwall",en="Wall of Blades",pl="Mur ostrzy",tier="epic",cost=57,effect="guardstrike",amount=9,band="high"},
 {id="vampire",en="Vampire Pact",pl="Pakt wampira",tier="epic",cost=58,effect="lifesteal",amount=9,band="mid",unlock="chapter2"},
 {id="inferno",en="Inferno Seal",pl="Pieczęć inferna",tier="legendary",cost=80,effect="burnAmp",amount=9,band="high",unlock="chapter2"},
 {id="bloodmoon",en="Blood Moon",pl="Krwawy księżyc",tier="legendary",cost=83,effect="bleedAmp",amount=10,band="low",unlock="campaign"},
 {id="worldbreaker",en="Worldbreaker",pl="Łamacz światów",tier="mythic",cost=115,effect="special",amount=25,band="high",unlock="veteran"}
}
C.packs={{id="sealed_pack",en="Sealed card pack",pl="Zapieczętowana paczka",cost=42}}
C.trinkets={
 {id="fang",en="Wolf Fang",pl="Wilczy kieł",stat="atk",amount=1,cost=30},
 {id="blade_charm",en="Blade Charm",pl="Talizman ostrza",stat="atk",amount=2,cost=45},
 {id="stone",en="Ward Stone",pl="Kamień osłony",stat="def",amount=1,cost=32},
 {id="turtle",en="Shell Fragment",pl="Fragment pancerza",stat="def",amount=2,cost=48},
 {id="rune",en="Ancient Rune",pl="Starożytna runa",stat="power",amount=2,cost=30},
 {id="crown",en="Twisted Crown",pl="Spaczona korona",stat="power",amount=3,cost=45},
 {id="heartstone",en="Heartstone",pl="Kamień serca",stat="maxhp",amount=6,cost=32},
 {id="bloodstone",en="Bloodstone",pl="Krwawy kamień",stat="maxhp",amount=10,cost=48},
 {id="coin",en="Lucky Coin",pl="Szczęśliwa moneta",stat="gold",amount=3,cost=30},
 {id="tome",en="Wanderer's Tome",pl="Księga wędrowca",stat="xp",amount=3,cost=30},
 {id="cursed_blade",en="Blood Pact",pl="Krwawy pakt",stat="atk",amount=4,curseStat="def",curseAmount=-1,cost=46,cursed=true},
 {id="cursed_shell",en="Hollow Shell",pl="Pusta skorupa",stat="def",amount=3,curseStat="atk",curseAmount=-2,cost=46,cursed=true},
 {id="cursed_heart",en="Devouring Heart",pl="Pożerające serce",stat="maxhp",amount=18,curseStat="xp",curseAmount=-4,cost=48,cursed=true},
 {id="cursed_coin",en="Greedy Idol",pl="Chciwy idol",stat="gold",amount=10,curseStat="atk",curseAmount=-1,cost=40,cursed=true},
 {id="venom_fang",en="Venom Fang",pl="Jadowity kieł",stat="poisonBoost",amount=2,cost=43},
 {id="cinder_core",en="Cinder Core",pl="Rdzeń żaru",stat="burnBoost",amount=2,cost=43},
 {id="razor_hook",en="Razor Hook",pl="Hak ostrzy",stat="bleedBoost",amount=2,cost=43},
 {id="blood_amulet",en="Blood Amulet",pl="Krwawy amulet",stat="lifestealBoost",amount=3,cost=45},
 {id="phoenix",en="Phoenix Feather",pl="Pióro feniksa",stat="revive",amount=1,cost=65,unlock="chapter2"},
 {id="gambler_coin",en="Gambling Coin",pl="Moneta hazardzisty",stat="critGold",amount=3,cost=39},
 {id="hourglass",en="Broken Hourglass",pl="Pęknięta klepsydra",stat="reroll",amount=1,cost=50,unlock="packs3"},
 {id="cursed_mirror",en="Cursed Mirror",pl="Przeklęte lustro",stat="power",amount=6,cost=49,cursed=true,curseStat="maxhp",curseAmount=-10},
 {id="guardian_crest",en="Guardian Crest",pl="Herb strażnika",stat="guardStrike",amount=3,cost=46},
 {id="fate_prism",en="Fate Prism",pl="Pryzmat losu",stat="specialGuard",amount=4,cost=50,unlock="campaign"}
}
C.events={
 {id="altar",en="Forsaken altar",pl="Opuszczony ołtarz",desc="A forgotten altar demands a throw of fate.",descPL="Zapomniany ołtarz żąda rzutu losu.",
  outcomes={{kind="hurt",amount=6},{kind="gold",amount=14},{kind="power",amount=2}}},
 {id="reliquary",en="Cursed reliquary",pl="Przeklęty relikwiarz",desc="A sealed relic hides an uncertain reward.",descPL="Zapieczętowany relikwiarz skrywa niepewną nagrodę.",
  outcomes={{kind="hurt",amount=8},{kind="gold",amount=12},{kind="trinket",amount=1}}},
 {id="forge_event",en="Wandering forge",pl="Wędrowna kuźnia",desc="The smith tests your luck.",descPL="Kowal wystawia Twój los na próbę.",
  outcomes={{kind="losegold",amount=8},{kind="atk",amount=1},{kind="atk",amount=2}}},
 {id="spring",en="Moonlit spring",pl="Księżycowe źródło",desc="The water changes with the roll.",descPL="Woda zmienia się wraz z wynikiem rzutu.",
  outcomes={{kind="hurt",amount=4},{kind="heal",amount=12},{kind="heal",amount=24}}},
 {id="purifier",en="Purifying flame",pl="Oczyszczający płomień",desc="The flame may release a bound trinket.",descPL="Płomień może uwolnić Cię od związanego trinketu.",
  outcomes={{kind="hurt",amount=5},{kind="heal",amount=10},{kind="remove",amount=1}}},
 {id="cache",en="Lost caravan",pl="Zaginiona karawana",desc="The abandoned cargo may hold treasure.",descPL="Porzucony ładunek może kryć skarb.",
  outcomes={{kind="losegold",amount=5},{kind="gold",amount=18},{kind="gold",amount=32}}},
 {id="oracle",en="Oracle",pl="Wyrocznia",desc="A blind seer offers to reveal the road.",descPL="Ślepa wyrocznia oferuje poznanie drogi.",outcomes={{kind="losegold",amount=6},{kind="reveal",amount=2},{kind="reveal",amount=5}}},
 {id="gambler",en="Fate Gambler",pl="Hazardzista",desc="Risk gold on a single class die.",descPL="Zaryzykuj złoto w jednym rzucie.",outcomes={{kind="losegold",amount=15},{kind="gold",amount=8},{kind="gold",amount=35}}},
 {id="mirror",en="Magic Mirror",pl="Magiczne lustro",desc="A random card may change permanently.",descPL="Losowa karta może się trwale zmienić.",outcomes={{kind="hurt",amount=5},{kind="swapcard",amount=1},{kind="swapcard",amount=1}}},
 {id="crypt_statue",en="Silent Statue",pl="Milczący posąg",desc="The crypt guards a forgotten offering.",descPL="Krypta strzeże zapomnianej ofiary.",chapter="crypt",outcomes={{kind="hurt",amount=6},{kind="heal",amount=12},{kind="card",amount=1}}},
 {id="crypt_merchant",en="Grave Peddler",pl="Grobowy handlarz",desc="Risk a small payment for a card.",descPL="Zaryzykuj drobną zapłatę za kartę.",chapter="crypt",outcomes={{kind="losegold",amount=7},{kind="gold",amount=10},{kind="card",amount=1}}},
 {id="inferno_forge",en="Ashen Smith",pl="Popielny kowal",desc="The furnace demands a trial.",descPL="Piec wymaga próby.",chapter="inferno",outcomes={{kind="hurt",amount=9},{kind="power",amount=1},{kind="atk",amount=2}}},
 {id="lava_bridge",en="Ember Bridge",pl="Most żaru",desc="Cross the burning chasm.",descPL="Przejdź przez płonącą przepaść.",chapter="inferno",outcomes={{kind="hurt",amount=10},{kind="reveal",amount=2},{kind="gold",amount=32}}},
 {id="forge_machine",en="Ancient Engine",pl="Starożytna maszyna",desc="The engine responds to chance.",descPL="Maszyna odpowiada na los.",chapter="forge",outcomes={{kind="losegold",amount=12},{kind="heal",amount=18},{kind="trinket",amount=1}}},
 {id="forge_cache",en="Iron Cache",pl="Żelazna skrytka",desc="A locked cache holds unknown resources.",descPL="Zamknięta skrytka kryje zasoby.",chapter="forge",outcomes={{kind="hurt",amount=8},{kind="gold",amount=18},{kind="card",amount=1}}}
}
C.skins={
 {id="default",en="Classic",pl="Klasyczna",color={.89,.72,.42}},
 {id="ember",en="Ember",pl="Żar",color={.96,.43,.22},metric="specials",goal=10,desc="Trigger 10 special attacks",descPL="Wykonaj 10 ataków specjalnych"},
 {id="ivory",en="Ivory",pl="Kość słoniowa",color={.95,.94,.85},metric="bestChapter",goal=1,desc="Defeat a chapter boss",descPL="Pokonaj bossa rozdziału"},
 {id="violet",en="Violet",pl="Fiolet",color={.76,.49,.95},metric="packs",goal=5,desc="Open 5 card packs",descPL="Otwórz 5 paczek kart"},
 {id="obsidian",en="Obsidian",pl="Obsydian",color={.48,.65,.82},metric="wins",goal=1,desc="Win the campaign",descPL="Ukończ kampanię"},
 {id="aurora",en="Aurora",pl="Zorza",color={.42,.94,.76},metric="bestEndless",goal=5,desc="Clear Endless chapter 5",descPL="Pokonaj rozdział 5 w Endless"},
 {id="jade",en="Jade",pl="Jadeit",color={.32,.82,.43},metric="events",goal=10,desc="Complete 10 events",descPL="Ukończ 10 wydarzeń"},
 {id="crimson",en="Crimson",pl="Szkarłat",color={.93,.31,.38},metric="battles",goal=50,desc="Win 50 battles",descPL="Wygraj 50 walk"},
 {id="storm",en="Storm",pl="Burza",color={.45,.75,.98},metric="veteranWins",goal=1,desc="Win Veteran campaign",descPL="Wygraj kampanię Weteran"}

}
function C.find(list,id)
  for _,v in ipairs(list) do if v.id==id then return v end end
end
return C
