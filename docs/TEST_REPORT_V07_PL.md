# Raport testów v0.7

Sprawdzone przy użyciu Lua 5.4 i atrap interfejsu LÖVE. W środowisku testowym nie było natywnego programu LÖVE, dlatego nie przeprowadzono rzeczywistego renderingu ani odsłuchu w silniku. Kod testów znajduje się w tests/.

| Test | Wynik |
| --- | --- |
| core.lua | PASS, ponad 1,79 mln sprawdzeń |
| combat_v06.lua | PASS, 2026 sprawdzeń regresji |
| combat_v07.lua | PASS, 64 290 sprawdzeń |
| ui_smoke.lua | PASS, ponad 1100 kontrolek i ścieżek |
| main_v06.lua | PASS, regresja nawigacji po nagrodach |
| main_v07.lua | PASS, 48 etapów animacji wrogów, 8 klas, PL/EN, zapis i sterowanie |
| Składnia plików Lua | PASS |

Testy walki sprawdzają zakresy prognozy względem wszystkich wyników kości, brak zużycia RNG w podglądzie, kolejność i pomijanie rzutów, Stagger, reakcje obronne, premie za zmianę akcji, współpracę i karty wrogów, deterministyczność spektaklu i zapisu.

## Symulacja

- 1600 kampanii Standard (200 na klasę), 200 kampanii Warrior Veteran, 200 kampanii Warrior Nightmare.
- Dodatkowo 100 par kampanii Warrior na tych samych seedach: strategia heurystyczna wybierająca akcje, cel i zarządzająca energią kontra ciągły podstawowy atak (ta sama polityka pozostałych decyzji).
- 40 par porównań z zapisem i ponownym wczytaniem oraz bez niego.
- Standard: 57–77% zwycięstw zależnie od klasy. Warrior Veteran: 95/200; Nightmare: 55/200.
- W porównaniu 100 seedów strategia taktyczna wygrała 72 runy, podstawowy atak 1.

Szczegóły: BALANCE_SIM_V07_RESULTS.txt. Wyniki opisują wyłącznie określone algorytmy i testowe seedy; nie są pomiarem doświadczenia graczy ani gwarancją docelowego balansu. Ręczne testowanie animacji, czytelności, wygody sterowania i przyjemności z walki pozostaje konieczne.
