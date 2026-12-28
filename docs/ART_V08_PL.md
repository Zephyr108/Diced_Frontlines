# Visual Overhaul v0.8 — kontrakt grafik

Grafiki startowe zostały wygenerowane specjalnie dla projektu i przygotowane do podmiany. Nie są finalnym ręcznie rysowanym zestawem animacji; stanowią funkcjonalny pierwszy pełny komplet oprawy dark fantasy. Silnik i zasady walki v0.7 nie uległy zmianie.

## Struktura plików

| Ścieżka | Format / rola |
| --- | --- |
| assets/characters/<id>.png | 192×192, przezroczysta bazowa poza bohatera |
| assets/characters/portraits/<id>.png | 128×128, portret klasy |
| assets/characters/<id>_sheet.png | 768×1152, klatki w stałej siatce |
| assets/enemies/<id>.png | 192×192, bazowa poza wroga |
| assets/enemies/<id>_sheet.png | 768×1152, animacje wroga |
| assets/enemies/<id>_phase2_sheet.png | 768×1152, alternatywna faza bossa |
| assets/enemies/fatebreaker_phase3_sheet.png | 768×1152, trzecia faza |
| assets/characters/servant.png i servant_sheet.png | Sługa Nekromanty |
| assets/backgrounds/{crypt,inferno,forge,final}.png | 4 areny; zalecane 16:9 |
| assets/backgrounds/<chapter>_foreground.png | przezroczysta dolna warstwa parallax |
| assets/backgrounds/map_<chapter>.png | ilustrowany teren mapy |
| assets/backgrounds/menu.png | ekran tytułowy |
| assets/backgrounds/shop.png | tło sklepu |
| assets/events/<id>.png | 300×300, ilustracja wydarzenia; merchant.png = kupiec |
| assets/cards/<id>.png | 192×192, 42 ilustracje |
| assets/trinkets/<id>.png | 128×128, 24 relikty |
| assets/items/<id>.png | 128×128, wyposażenie |
| assets/packs/sealed_pack.png | 128×128, grafika paczki (rozrywana animacją) |
| assets/dice/d<liczba>.png | 128×128, bazowa kość, pusta ściana na wynik |
| assets/dice/enemies/d<liczba>.png | 128×128, odmiana przeciwnika |
| assets/dice/skins/<skin>/d<liczba>.png | 128×128, indywidualny materiał skina |
| assets/ui/status_<id>.png, intent_<id>.png, map_<id>.png, action_<family>.png | ikony interfejsu |
| assets/ui/<skill>.png i <upgrade>.png | ikony nagród |

Nazwy ID są tymi samymi identyfikatorami, które ma v0.7 w game/data/content.lua, actions.lua i enemy_combat.lua; nie zmieniaj ich. Wszystkie ścieżki są relatywne do katalogu main.lua. PNG z kanałem alfa dla sprite'ów i ikon, tła bez przezroczystości.

### Sprite sheet

Każda klatka ma dokładnie 192×192 px. 4 kolumny × 6 rzędów, bez odstępów i marginesów **między klatkami**. Stopy postaci w każdej klatce powinny znajdować się na wspólnej dolnej linii (ok. y=187). Bohaterowie patrzą w prawo, wrogowie w lewo. W razie potrzeby przy zmianie obiektu można zostawić większy przezroczysty margines.

| Rząd (od góry) | Animacja |
| --- | --- |
| 0 | Idle |
| 1 | Attack |
| 2 | Guard / Defend |
| 3 | Hurt |
| 4 | Special (także Heal, Buff, Charge u wrogów) |
| 5 | Death |

W każdym rzędzie 4 klatki od lewej do prawej. Gra używa aktualnego etapu animacji, nie niezależnego losowania. Idle zapętlony; pozostałe animacje odtwarzane jednokrotnie. Postać przesuwa się i wykonuje efekty dodatkowo w kodzie. Fazowe sheet'y mają ten sam format.

**Podmiana tylko pojedynczego sprite'a:** jeśli nie masz gotowego arkusza, podmień bazowy <id>.png i usuń odpowiadający mu <id>_sheet.png. Silnik spróbuje wtedy użyć <id>_<pose>.png (idle, attack, defend, hurt, special, death), a w razie braku pozy użyje bazowego sprite'a. Usuń lub podmień także stare pozy, aby nie mieszać dwóch stylów. Gdy przygotujesz nowy arkusz, wstaw go z powrotem. Portrety i alternatywne fazy mają osobne ścieżki; nie podmieniaj ich przez zmianę nazwy ID.

Wersja 0.8 korzysta z osobnych wygenerowanych póz ataku i specjalnych wszystkich typów oraz póz obrony bohaterów; inne pozycje i klatki są mechanicznie przygotowanymi animacjami pomiędzy nimi. Fazy bossów korzystają z odmiennych póz i palet oraz kodowego efektu aury. Nie są to ręcznie rysowane, unikalne klatki każdej fazy. Kości są stylizowanymi pseudo-3D sprite'ami; mechaniczny wynik kości nie zależy od tekstury ani skinu.

## Rozdzielenie źródeł od gry

W ZIP znajdują się oryginalne atlasy art_sources/ oraz tools/build_art.py, który tnie je na równe komórki, przygotowuje rozmiary, alfa, arkusze i odmiany materiałów. Skrypt jest opcjonalny (Pillow, NumPy, SciPy), nie jest uruchamiany przez LÖVE. Ponowne uruchomienie skryptu nadpisuje wygenerowane grafiki, więc przedtem wykonaj kopię ręcznie stworzonych assetów. W paczce .love znajdują się tylko pliki potrzebne do gry.

Wszelkie brakujące grafiki mają bezpieczny fallback z v0.7. Playtest na rzeczywistej maszynie z LÖVE jest nadal potrzebny do dopracowania tempa, kontrastu i klatek animacji.
