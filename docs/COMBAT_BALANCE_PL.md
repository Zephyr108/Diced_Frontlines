# Diced Frontlines 0.5 — mechanika i balans

## Klasy i kości

| Klasa | Kość | HP | ATK | Obrona |
|---|---:|---:|---:|---:|
| Wojownik | d12 | 46 | 4 | 2 |
| Mag | d8 | 44 | 6 | 2 |
| Łotrzyk | d6 | 42 | 7 | 2 |
| Barbarzyńca | d20 | 54 | 1 | 1 |
| Mnich | d100 | 45 | 5 | 2 |
| Paladyn | d10 | 50 | 5 | 2 |
| Łowca | d16 | 42 | 3 | 2 |
| Nekromanta | d4 | 41 | 7 | 2 |

Kość klasowa nie zmienia się. Maksimum wywołuje specjalny atak. Mnich: ceil(wynik/10)+ATK, ale karty używają rzeczywistego wyniku. Mag zadaje Burn 2 na maksimum, Łotrzyk Bleed 2, Nekromanta Poison 2. Pancerz odejmowany od zwykłych obrażeń, statusy i pierce go omijają. Obrona bazowa maks. 4, moc specjalna maks. 6; bonusy trinkietów są osobne. Sklep: 35% szansy na lepszą kość obrony, d4 30 G, d6 46 G po bossie, d8 65 G po kampanii. Relikt losu i Klepsydra łącznie maksymalnie 2 przerzuty na walkę.

## Mapa

11–12 kolumn, 25–40 pól, 3–5 pasów; wybory trasy dają 8–12 odwiedzonych lokacji. Obowiązkowy start, jeden miniboss i boss. Połączenia grafu DAG zawsze prowadzą dalej; 2–3 skróty. 2–4 widoczne sklepy, każdy osiągalny z poprzedniej kolumny. Inne pola mają ?; układ i rodzaj ukrytych pomieszczeń generowane na początku chapteru. Pierwsze pole jest zwykłą walką. Bazowo losowanie tajemnicy: 48% walka, 13% zasadzka, 24% event, 10% obóz, 5% skarb. Dwie kolumny bez zwykłych walk; po dwóch pod rząd ukryta (jeszcze nieodkryta) walka może zamienić się w event, obóz lub skarb. Wyrocznia odkrywa dostępne przyszłe pola. Pełne leczenie po bossie chapteru.

## Karty

| Rzadkość | Liczba | Pokrycie | Wagi I/II/III+ |
|---|---:|---:|---|
| Common | 12 | 20% | 45/35/25 |
| Uncommon | 10 | 24% | 28/27/25 |
| Rare | 8 | 28% | 15/19/22 |
| Epic | 6 | 33% | 8/12/17 |
| Legendary | 4 | 37% | 3/6/8 |
| Mythic | 2 | 40% | 1/1/3 |

Wyjątek: karty wzmacniające specjał działają wyłącznie na maksimum. Zaokrąglenie zakresu i moc zgodne z kością. Wagi przeliczane dla dostępnych, nieposiadanych i odblokowanych kart. 6 slotów, brak duplikatów, brak ulepszania, paczka 42 G. Sprzedaż pojedynczych kart pozostaje.

Poison (3 fazy) i Burn (2 fazy) przed kontratakiem, Bleed po dwóch atakach wroga. Reaplikacja odświeża czas i zachowuje większą moc, nie dodaje mocy sprzed tury. Karty synergii statusowej wzmacniają nową aplikację albo nakładają własny efekt na już zatrutego/podpalonego/krwawiącego przeciwnika. Lifesteal leczy do wartości karty, ograniczony faktycznymi bezpośrednimi obrażeniami. Guardstrike dodaje do obrażeń maksymalnie wartość wskazaną przez kartę i nie więcej niż osłonę z bieżącego rzutu.

## Trinkiety

24 wzory, 5 niezależnych slotów, brak sprzedaży/wymiany, oczyszczenie usuwa wraz z karą. Nazwy i liczby w game/data/content.lua. Nowe efekty: Venom Fang, Cinder Core, Razor Hook zwiększają odpowiedni status przy aplikacji; Blood Amulet wzmacnia aktywny Lifesteal; Phoenix Feather raz na run przywraca 30% maks. HP przy śmierci; Gambling Coin dodaje 3 G za maksimum (maks. 18 G/walkę); Broken Hourglass daje przerzut; Guardian Crest daje do 3 obrażeń na podstawie osłony; Fate Prism daje 4 osłony na maksimum. Cursed Mirror +6 mocy specjalnej kosztem 10 maks. HP. Pozostałe cztery przeklęte przedmioty z 0.4 zachowane.

## Nagrody

| Walka | G | XP | Nagroda |
|---|---:|---:|---|
| Zwykła | 18 | 12 | 25% jedna karta |
| Zasadzka | 27 | 18 | 25% jedna karta |
| Miniboss | 35 | 26 | 1 z 3 trinkietów; przy pełnych slotach +20 G |
| Boss | 50 | 40 | 1 z 3 Rare+, pełne leczenie |
| Finał | 80 | 60 | zakończenie kampanii |

Uwzględniane bonusy trinkietów. Awans: próg poziom × 20 XP, wybór jednego z 3 dostępnych ulepszeń (+2 ATK, +8 maks. HP i leczenie, +1 obrony, +2 specjalnej mocy, +3 G po walce). Oferty utrwalane w zapisie.

## Bossowie i trudności

- Lisz poniżej 55% HP przywołuje jednego szkieleta, który zaczyna atakować w następnej turze.
- Piekielny władca w fazie II po zadaniu obrażeń podpala gracza (2 HP przez 2 fazy).
- Mechaniczny tytan w fazie II na przemian zyskuje większy pancerz i dodatkowy atak.
- Fatebreaker przechodzi w fazę II przy 55%, III przy 30%; w III wysoki rzut (>=75% zakresu) zwiększa jego kontrę o 4.
- Standard 1.0, Weteran 1.10 i Koszmar 1.22 mnożnika skalowania wrogów. Weteran odblokowany po wygranej kampanii, Koszmar po Weteranie. Dodatkowe skalowanie chapteru/Endless.

## Meta i powtarzalność

Seed można wpisać ręcznie; numeryczny identyfikator w UI to kanoniczny seed. Każdy chapter ma osobny, deterministycznie pochodny seed mapy; główny stan RNG utrwalany jest w zapisie. Te same wybory, wersja gry, klasa, trudność i początkowe odblokowania dają powtarzalny run. Inna ścieżka zmienia kolejność zużywania RNG. Nowe odblokowania kart/trinkietów działają od następnego runa; warunki w katalogu. Historia przechowuje 50 runów, Bestiariusz liczy napotkania i zabicia. Stare zapisy zachowują metaprogresję, lecz nie mają szczegółowych historycznych danych.

## Testy

Wyniki w BALANCE_SIM_RESULTS.txt. Automatyczny gracz nie reprezentuje prawdziwego gracza; wyniki mają służyć wyłącznie wstępnej kalibracji. Konieczne ręczne testy na LÖVE 11.x.
