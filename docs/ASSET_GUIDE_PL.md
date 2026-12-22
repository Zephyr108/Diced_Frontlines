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
