# Raport testów 0.8

## Zakres
Wersja wizualna, zasady v0.7 zachowane. Kluczowe pliki game/core (poza żadnymi zmianami), game/data, format zapisu i testy są zgodne z 0.7. Interfejs i czas animacji zostały zaktualizowane; nie zmieniono obliczeń, wyborów, RNG ani nagród.

| Test | Wynik |
| --- | --- |
| tests/core.lua | PASS — 1 794 726 sprawdzeń |
| tests/combat_v06.lua | PASS — 2 026 |
| tests/combat_v07.lua | PASS — 64 290 |
| tests/ui_smoke.lua | PASS — 1 156 |
| tests/main_v06.lua | PASS — przebieg walki, nagrody, zapis |
| tests/main_v07.lua | PASS — 48 etapów wrogów dla 8 klas i 2 języków |
| tests/visual_v08.lua | PASS — 7 267 sprawdzeń plików, quadów, gałęzi rysowania i niezmienności stanu |

Zastosowano Lua 5.4 oraz atrapę interfejsu LÖVE z prawdziwymi wymiarami wszystkich plików PNG. Osobno sprawdzono statyczne, przybliżone podglądy kompozycji ekranów (menu, wybór klasy, 1 i 3 wrogów, boss, rzut, atak, mapa, sklep, paczka, wydarzenie), następnie skorygowano nakładanie się tekstu i skalę sprite'ów. To nie są zrzuty z natywnego LÖVE. Natywny program LÖVE i odtwarzanie audio nie były dostępne w środowisku testowym; konieczny pozostaje ręczny playtest na Windows/macOS. Wersja korzysta z już istniejących SFX v0.7, bez dodawania muzyki.

Poprzednie porównania symulacyjne v0.7 pozostają w dokumentacji; nie przedstawiamy ich jako nowe testy artystyczne. Save schema 7 celowo pozostaje wspólny dla v0.7 i v0.8.
