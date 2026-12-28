# Diced Frontlines 2.0 — instrukcja dla grafika

Grafiki są całkowicie wymienialne bez ingerencji w kod. Wersja 0.1 nie ma docelowych tekstur: jeśli PNG nie istnieje lub jest nieprawidłowy, gra pokazuje neutralny placeholder albo domyślne tło.

## Jak wgrać grafikę

1. Wyeksportuj PNG do wymienionej ścieżki (małe litery, dokładna nazwa).
2. Postacie i przedmioty powinny mieć przezroczyste tło.
3. Uruchom grę ponownie. Grafiki są buforowane do końca sesji.
4. Przez cały projekt zachowuj te same identyfikatory plików. Przy zmianie rysunku nadpisz PNG.

Proponowane rozmiary (nieobowiązkowe dla obecnego kodu): postacie i wrogowie 128×128 px lub 192×192 px, przedmioty 64×64 px, kości 64×64 px, tła 1280×720 px lub 640×360 px. Tekstury są skalowane filtrem nearest, z zachowaniem proporcji ikon i postaci; tła powinny mieć proporcję 16:9. Na tle gra nakłada ciemne przyciemnienie dla czytelności UI. Obecnie używamy statycznych sprite'ów; animacje zostaną ustalone później. Nazwy nie zależą od języka.

## Postacie — assets/characters/

| Plik | Postać |
| --- | --- |
| warrior.png | Wojownik |
| mage.png | Mag |
| rogue.png | Łotrzyk |
| barb.png | Barbarzyńca |
| monk.png | Mnich |
| paladin.png | Paladyn |
| ranger.png | Łowca |
| necromancer.png | Nekromanta |

## Przeciwnicy — assets/enemies/

| Plik | Przeciwnik |
| --- | --- |
| skeleton.png | Szkielet |
| ghoul.png | Ghul |
| wraith.png | Upiór |
| gravekeeper.png | Strażnik grobów (miniboss) |
| lich.png | Lisz (boss I) |
| imp.png | Chochlik |
| hellion.png | Piekielnik |
| succubus.png | Sukkub |
| ash_knight.png | Popielny rycerz (miniboss) |
| infernal_overlord.png | Piekielny władca (boss II) |
| iron_golem.png | Żelazny golem |
| steam_warden.png | Parowy strażnik |
| mecha_colossus.png | Mechaniczny kolos |
| forge_guardian.png | Strażnik kuźni (miniboss) |
| mechanical_titan.png | Mechaniczny tytan (boss III) |
| fatebreaker.png | Łamacz losu (boss finałowy) |

## Tła — assets/backgrounds/

- menu.png — menu główne
- crypt.png — rozdział I; krypta
- inferno.png — rozdział II; popielny marsz
- forge.png — rozdział III; dominacja maszyn
- final.png — finałowa arena / brama
- shop.png — sklep

## Przedmioty — assets/items/

- sword.png
- shield.png
- staff.png
- potion.png
- heart.png
- artifact.png
- die_d10.png
- die_d12.png

## Kości — assets/dice/

- d4.png, d6.png, d8.png, d10.png, d12.png, d20.png

To są **puste wizualnie podstawy kości**, na które gra nakłada cyfrę wyniku. Nie umieszczaj na nich stałych wyników ani tekstu.

## Pozostałe katalogi

- assets/gfx/icon.png — oryginalna ikona gry.
- assets/fonts/ — obecne fonty z polskimi znakami oraz plik licencji.
- assets/ui/ — rezerwa pod tekstury przycisków, ramek, ikony akcji (jeszcze niepodłączona).
- assets/audio/ — rezerwa pod muzykę i dźwięki (jeszcze niepodłączona).

Ważne: zadbajmy o prawa do wszystkich docelowych assetów (w szczególności przed publikacją na Steam). Ustalmy paletę, proporcje i styl przed produkcją kompletu animacji.

## Zmiany w 0.2 — karty i kości

Karty: assets/cards/ember.png, iron.png, herb.png, pierce.png, ash_ward.png,
blood.png, soulflare.png, bastion.png, harvest.png (grafiki kart w sklepie).
Na razie obraz nie jest wymagany; fallback jest automatyczny. Przy projektowaniu
kart warto pozostawić miejsce na tekst zasad, który gra narysuje osobno.

Dodatkowe kości: assets/dice/d1.png oraz d16.png. Kość obrony używa tych samych
ścieżek dla odpowiedniego typu kości (d4/d6/d8). Dwie stare ścieżki przedmiotów
die_d10.png i die_d12.png nie są już wykorzystywane przez sklep — klasy mają
niezmienną kość ataku.

## Zmiany w 0.3

- assets/dice/d100.png — kość Mnicha.
- assets/cards/ — nowe pliki: splinter.png, flint.png, bark.png, moon.png, steel.png, moss.png, scorch.png, thorn.png, execution.png, sunblade.png, aegis.png, fate.png. Stare 9 nazw pozostaje bez zmian.
- assets/packs/sealed_pack.png — grafika zamkniętej paczki; odsłanianie kart animuje kod.
- assets/trinkets/ — fang.png, blade_charm.png, stone.png, turtle.png, rune.png, crown.png, heartstone.png, bloodstone.png, coin.png, tome.png.
- assets/dice/skins/<skin>/d<liczba>.png — np. assets/dice/skins/ember/d12.png. Skórki: default, ember, ivory, violet, obsidian, aurora. Typy kości: d4, d6, d8, d10, d12, d16, d20, d100. Brak indywidualnej grafiki oznacza fallback do bazowego pliku lub rysowanej kości z kolorem skina.
- Animacje walki: ruch statycznych sprite'ów, odrzut i podświetlenie trafienia; animacja rzutu obraca grafikę kości. Docelowe klatki sprite'ów i dźwięk będą osobnym etapem.

## Zmiany w 0.4

- assets/trinkets/cursed_blade.png, cursed_shell.png, cursed_heart.png, cursed_coin.png — cztery przeklęte trinkiety, czerwony akcent.
- assets/ui/treasure.png — skrzynia skarbu.
- Karty i trinkiety mają osobne panele, karty używają niebieskich paneli i ramek rzadkości, trinkiety ciepłych brązowo-złotych paneli.
- Wszystkie stare ścieżki pozostają obsługiwane. Grafiki statusów jeszcze nie są wymagane; stan prezentowany jest tekstem.

## Zmiany w 0.5
Nowe karty (assets/cards/<id>.png):
- viper, coal, barbs, buckler, droplet, focus_mark
- venom_rune, kindling, serrated, spiked_guard, crimson_seal
- cobra, hellfire, razor, fate_edge
- venomstorm, warwall, vampire
- inferno, bloodmoon, worldbreaker

Nowe trinkiety (assets/trinkets/<id>.png):
- venom_fang, cinder_core, razor_hook, blood_amulet, phoenix, gambler_coin, hourglass, cursed_mirror, guardian_crest, fate_prism

Nowe skiny: jade, crimson, storm. Ścieżki assets/dice/skins/<skin>/d<liczba>.png; dokładnie te same typy kości jak 0.3. Statusy i fazy bossów mają tekstową informację; docelowe ikony/sprite'y i efekty do ustalenia. W bestiariuszu gra używa tych samych obrazów przeciwników. Stare ścieżki pozostają działające.

## Zmiany w 0.6 – arena i animacje
Stare nazwy plików nadal działają. Nowe, **opcjonalne** warianty pozy:
- assets/characters/<id>_idle.png, <id>_attack.png, <id>_hurt.png, <id>_special.png
- assets/enemies/<id>_idle.png, <id>_attack.png, <id>_hurt.png
- assets/characters/servant.png — sługa Nekromanty.
- assets/ui/<id_akcji>.png — ikonki nagród umiejętności.
- assets/backgrounds/crypt.png, inferno.png, forge.png, final.png — tło areny.
Wszystkie sprite'y z przezroczystym tłem; zalecane 128×128 lub 192×192 px, jedna stała stopa/punkt kotwiczenia, bohater patrzy w prawo, wrogowie w lewo. Brak pliku pozy powoduje użycie istniejącego <id>.png, a brak bazowego sprite'a — kodowego placeholdera. Klatki animacji i finalna grafika pozostają następnym etapem. Kość, ruch, pociski, zamach, odrzut, błysk, liczby i efekty specjalne są animowane kodem.
- assets/audio/dice.wav — dźwięk rzutu
- assets/audio/hit.wav — dźwięk trafienia
- assets/audio/block.wav — dźwięk bloku
Dźwięki z oryginalnie wygenerowanej paczki SFX, przycięte i z krótkim wygaszeniem. Brak muzyki; można ją dodać później.

## Zmiany w 0.7 — rzuty przeciwników i reakcje obronne
- assets/characters/<id>_defend.png — opcjonalna poza gardy.
- assets/enemies/<id>_special.png, <id>_defend.png, <id>_heal.png, <id>_buff.png, <id>_charge.png — opcjonalne pozy przeciwnika.
- assets/dice/enemies/d<liczba>.png — osobne grafiki kości wrogów (d4, d6, d8, d9, d10, d11, d12, d13, d14, d15, d16, d17, d18, d20, d24, d100; dokładna lista w enemy_combat.lua). Brak grafiki powoduje użycie bazowej kości lub placeholdera. Skin bohatera nie wpływa na kości przeciwników.
Wszystkie wcześniejsze ścieżki i fallbacki nadal obowiązują. Wyświetlanie animacji odbywa się w kolejności: rzut bohatera, jego akcja, następnie kolejno rzut i akcja każdego żywego przeciwnika.

## Zmiany w 0.8
Pełny zestaw grafik startowych, w tym 192×192 sprite'y, portrety, sprite-sheety, fazy bossów, tła, ikony, kości i ich skiny, wydarzenia i sklep. Najnowsza specyfikacja zastępuje wcześniejsze wskazówki rozdzielczości — zobacz [ART_V08_PL.md](ART_V08_PL.md).
