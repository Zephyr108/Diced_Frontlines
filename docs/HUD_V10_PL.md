# Diced Frontlines 2.0 — v0.10 / HUD Overhaul

Zatwierdzony kierunek: hybryda makiet B i C. Jest to implementacja w istniejącym LÖVE2D/Lua, nie gotowa grafika ekranu. Nie zmieniono reguł walki, losowania, rozwoju, mapy, ekonomii, zawartości ani formatu zapisu v0.9.

## Walka

- Logiczny ekran 1280 × 720, skalowany proporcjonalnie do okna. Arena obejmuje 398 px (55,3% wysokości); hero i do trzech wrogów pozostają na niej.
- Góra: portret, czerwone HP, osłona, kryształy energii zależne od klasy, mechanika pasywna, pięć okrągłych miejsc na trinkiety. Nad wrogami: intencja, HP, pancerz, stagger; statusy z licznikami.
- Dół: po lewej sześć pionowych kart (3 × 2), w środku tacka z kością 3D, wynikiem i dużym przyciskiem rzutu, po prawej trzy podstawowe akcje i 2–4 zdobyte umiejętności.
- Tacka pozostaje poza areną. Wspólna dla bohatera, kości obrony i wrogów, rzuty sekwencyjne. Wynik pokazuje się dopiero po zatrzymaniu kości. Prędkości ×1, ×1.5, ×2. Kod zachowuje ostatni ukończony rzut również w trakcie etapu trafienia i pominiętych akcji.
- Karty otrzymały nowe ilustracje, sześć ramek rzadkości i wynik aktywacji; podgląd po najechaniu pokazuje pełny efekt. Trafione warunki podświetlają kartę, unoszą ją i emitują cząsteczki. Puste sloty są dyskretne i bez napisów.
- Akcje i umiejętności mają własne ikony, skróty 1–7, koszt energii i ewentualny CD. Tooltip zawiera zakres obrażeń/osłony/przełamania.
- Spacja: rzut lub zatwierdzenie przerzutu; R: przerzut; F1–F3: cel; L: log; I: ekwipunek.
- Nagrody za walkę pozostają na arenie; w kolekcji, sklepie, paczkach i ekwipunku stosowane są te same komponenty kart.

## Pozostałe ekrany

Nowe kompozycje menu, wyboru klasy, mapy, sklepu, paczek, eventów, bestiariusza, ekwipunku, katalogu kart, wyników i nagród. Wspólne kamienno-metalowe panele, przyciski, czcionki, portrety, ramki i medaliony są także używane na pozostałych ekranach (ustawienia, kolekcja, skiny, historia, potwierdzenie i odpoczynek). Nie rozszerzano mechaniki żadnego z tych ekranów.

## Podmiana tekstur przez grafika

Ścieżki są stabilne; grafiki można podmienić bez zmiany Lua. Zachowywać przezroczystość PNG tam, gdzie jest wymagana. Dotychczasowe ścieżki v0.8/v0.9 pozostają zgodne.

| Ścieżka | Zawartość |
|---|---|
| assets/hud/actions/{id}.png | 64 ikony, identyfikatory w game/data/actions.lua |
| assets/hud/card_{common,uncommon,rare,epic,legendary,mythic}.png | przezroczyste ramki 6 rzadkości |
| assets/hud/panel.png, button.png | skalowane 9-slice kamienno-metalowe ramy |
| assets/hud/medallion.png | przezroczysta okrągła oprawa z centrum na ikonę |
| assets/hud/card_back.png (opcjonalna) | symbol/puste pole kart; domyślnie rysowany symbol |
| assets/cards/{id}.png | 42 ilustracje po 192 × 192 px, ID z game/data/content.lua |
| assets/dice/trays/{crypt,inferno,forge,final}.png | 4 izometryczne tacki z przezroczystym otoczeniem |
| assets/characters/portraits/{id}.png | 8 portretów |
| assets/trinkets/{id}.png | 24 ikony trinkietów |

Źródła nowych ilustracji w `art_sources/hud_v10/`. Opcjonalny skrypt `python tools/build_hud_art.py` (Pillow) rozcina atlasy. Do uruchomienia gry Python nie jest potrzebny. 
Grafika jest pierwszą implementacją hybrydy, a nie odtworzeniem każdego ornamentu makiety. Podstawowe ilustracje postaci, aren, wydarzeń i trinkietów z v0.8 pozostają.

## Zapis i testy

Zachowana ścieżka `progress_v09.df2`, schema 9 i tożsamość LÖVE. Zalecana kopia zapisu przed aktualizacją. Nie ma potrzeby rozpoczynania nowego runa. Testy z mockiem LÖVE (PL/EN, również przy skalowaniu) i testy logiki są w folderze tests/. Brak natywnego LÖVE w środowisku testowym oznacza, że rzeczywiste odtwarzanie audio i odbiór artystyczny na docelowym sprzęcie wymagają playtestu. 
