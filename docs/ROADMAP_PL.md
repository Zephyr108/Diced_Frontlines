# Diced Frontlines 2.0 — zakres i plan

## Ustalenia projektowe
- LÖVE2D / Lua, 2D; docelowo osobna dystrybucja na Steam.
- Głównie pojedynki 1 na 1, czasem walka z kilkoma wrogami.
- Jedna kość klasy -> rzut -> rozliczenie, opcjonalna kość obrony.
- Rozgałęziona mapa, minibossowie, sklepy i wydarzenia, trzy rozdziały + boss finałowy.
- Osobny tryb Endless.
- Więcej klas, poziomy, przedmioty, umiejętności i trwałe odblokowania.
- Mysz oraz klawiatura; PL i EN.
- Kierunek graficzny: dark fantasy pixel art, przygotowane wymienne ścieżki PNG; finalny styl do ustalenia.

## 0.1 — grywalny fundament
- [x] Oddzielne rdzenie walki, mapy, zapisu i rozgrywki.
- [x] Wybór 8 klas (5 startowych + 3 odblokowywane).
- [x] Przydział 3 kości do ataku, obrony i umiejętności, wybór celu, zapowiedź ataków.
- [x] 3 rozdziały, 9 typów zwykłych wrogów, 3 minibossy, 3 bossowie i osobny finał.
- [x] Wielu wrogów (2 w zasadzce); mini-bossy.
- [x] Mapa z połączeniami, sklep, obóz i jedno wydarzenie.
- [x] Złoto, XP, poziomy, statystyki, nagroda po walce, przedmioty i trwałe odblokowania.
- [x] Zapis oraz backup, PL/EN, obsługa klawiatury/myszy.
- [x] Gotowe ścieżki pod grafiki i tekstury z fallbackiem.
- [x] Testy rdzenia oraz symulowanej obsługi ekranów.
- [ ] Ręczne testy w prawdziwym LÖVE na docelowych systemach.

## 0.2 — mechaniki i balans
- [ ] Rozgrywki testowe każdą klasą; dopracować wartości kości, HP, obrażeń i ekonomii.
- [ ] Uzgodnić docelowy system wyposażenia (obecnie stałe modyfikatory do końca runu).
- [ ] Więcej umiejętności, drzewko rozwoju, statusy i typy ataków wrogów.
- [ ] Dopracować rerolle, specjalne kości i mechaniki bossów.
- [ ] Rozbudować pulę wydarzeń, losowanie ścieżek i unikalne nagrody.

## 0.3 — oprawa i UX
- [ ] Wspólnie wybrać styl i paletę z grafikiem. Wgrać postacie, wrogów, tła, ikony.
- [ ] Animacje rzutu, postaci i efektów walki; dźwięki i muzyka.
- [ ] Tutorial, rozbudowany ekran kolekcji/ekwipunku, dostępność, konfiguracja sterowania.
- [ ] Testy wizualne na Windows, macOS i różnych rozdzielczościach.

## Dalsza kompletna zawartość
- [ ] Więcej wydarzeń, lootu, przeciwników i bossów; rozbudowane mechaniki rozdziałów.
- [ ] Testy przejścia, balans kampanii i Endless; zapis, migracje i regresje.
- [ ] Spójne tłumaczenia końcowe.

## 1.0 — przygotowanie premiery
- [ ] Zbudować wykonywalne paczki Windows / macOS / Linux według decyzji.
- [ ] Integracja Steamworks (jeśli potrzebna), osiągnięcia i chmura zapisów.
- [ ] Materiały sklepowe, trailer, licencje i przygotowanie publikacji.
- [ ] Pełne testy techniczne / playtesty, poprawki, wydanie.

Nie kopiujemy konkretnych postaci, poziomów ani zasobów z innych gier. Inspiracją jest ogólny format runu, nie odtwarzanie Peglin.

## 0.2 — aktualizacja mechaniki po decyzji projektowej
- [x] Zastąpiono przydzielanie 3 wyników jedną unikalną kością klasową.
- [x] Automatyczny atak specjalny na maksimum.
- [x] Losowa oferta niekumulujących się kości obrony.
- [x] Karty pasywne, konkretne oczka, trzy poziomy cen i rzadkości, trzy aktywne sloty.
- [x] Wstępny balans oparty na symulacjach; szczegóły w COMBAT_BALANCE_PL.md.
- [x] Zachowanie dotychczasowej estetyki, zmiany ekranu wyłącznie dla nowej mechaniki.
- [ ] Ręczne playtesty i kolejne korekty balansu przed animacjami.

## 0.3 — karty, trinkiety, wydarzenia i kosmetyka
- [x] Paczki z trzema kartami; wybór jednej, pojedyncze karty nadal dostępne.
- [x] Sześć rzadkości i 21 wzorów kart, sześć aktywnych slotów.
- [x] Mnich d100 z przeliczeniem obrażeń; usunięcie d1.
- [x] Pięć niezależnych, wiązanych slotów trinkietów.
- [x] Sześć wydarzeń z progami rzutu, jedno z usuwaniem trinkietu.
- [x] Osiągnięcia i sześć kosmetycznych skinów kości.
- [x] Proste animacje rzutu, ataku, kontrataku i odsłaniania paczek.
- [ ] Playtest i iteracja ekonomii, tempa, szans rzadkości oraz efektów.
- [ ] Docelowa oprawa graficzna, sprite'y, efekty i muzyka.

## 0.4 — mapa, nagrody i statusy
- [x] Rozdzielone wizualnie karty i trinkiety (walka, ekwipunek, sklep).
- [x] Nieznane pola ?, skrzynie, 7 kroków oraz obowiązkowy miniboss.
- [x] Złoto i XP + 25% szansy na kartę za zwykłą walkę/zasadzkę.
- [x] Wybór 1 z 3 trinkietów za minibossa, 20 G przy pełnych slotach.
- [x] Wybór 1 z 3 Rare+ i pełne leczenie po bossie rozdziału.
- [x] Wybór statystyki przy każdym awansie poziomu.
- [x] 4 przeklęte trinkiety (bonus wraz z karą).
- [x] Poison, burn, bleed, lifesteal; pozostałe mechaniki 0.3 zachowane.
- [x] Brak ulepszania kart; pozostaje 6 rzadkości.
- [x] Zapis oczekujących wyborów, migracja metaprogresji, symulacje balansu.
- [ ] Ręczne playtesty, rozbudowa synergii, nowe wzory kart i animacje statusów.

## 0.5 — proceduralny run i metaprogresja
- [x] Losowa mapa DAG (11–12 kolumn, 25–40 pól, różne długości ścieżek i skróty, jeden miniboss), zoom/pan.
- [x] 42 karty, 24 trinkiety, synergie statusów/obrony/maksimum i klas.
- [x] Fazy 4 bossów oraz Burn na graczu.
- [x] 15 wydarzeń, 2 unikalne dla każdego bioma, możliwość odmowy.
- [x] Bestiariusz, historia ostatnich 50 runów z możliwością powtórzenia seeda.
- [x] Powtarzalny generator losowy, osobny seed każdej mapy, zachowany stan zapisu.
- [x] Standard, Weteran, Koszmar; nowe odblokowywane karty, trinkiety i skiny.
- [x] Migracja metaprogresji, symulacje kampanii, testy tras i zapisów.
- [ ] Ręczne testy (zwłaszcza czytelność mapy i fazy bossów), wyważenie synergii, grafiki i animacje.

## 0.6 — Combat overhaul (wdrożone)
- Akcja przed rzutem, 8 zestawów klasowych, pasywki, wykorzystanie słabych rzutów, energia 0–6, cooldowny i wybór umiejętności na poziomach 3/5.
- Dokładne intencje, ataki ładowane i przerwania, maksymalnie trzy cele, 4 statusy kontroli, unikalne fazy bossów.
- Arena, animacje kości i ataku, efekty trafień i specjalne, SFX, kontrola tempa i log.
- Zamiast osobnego ekranu nagród: toast i automatyczna mapa; wybory na arenie.
- Następne: playtest na Windows/macOS, właściwy pixel art, sprite-sheety i oprawa dźwiękowa, dopracowanie interfejsu po obserwacji gracza, finalny balans i przygotowanie dystrybucji.

## 0.7 — Dice Duel / Stagger (wdrożone)
- [x] 16 stałych, niepowtarzających się typów kości przeciwników, własne maksymalne efekty i słabe minimalne rzuty.
- [x] Zapowiedzi zakresów akcji, kolejno widoczne rzuty i akcje przeciwników.
- [x] Stagger u wszystkich wrogów, przełamanie pancerza, osłabienie po przełamaniu.
- [x] Perfect Guard i klasowe reakcje, premie za zróżnicowanie akcji.
- [x] 6 kart przeciwników, współpraca wrogów, narastająca furia wybranych typów.
- [x] Bestiariusz, podpowiedzi, animacja poszczególnych akcji, migracja metaprogresji, symulacje.
- [ ] Ręczne playtesty w LÖVE, ocena tempa i odczucia faktycznych decyzji; korekty ryzyka, progresji i rozrzutu balansu klas.
- [ ] Finalna grafika, klatki animacji, rozszerzenie efektów dźwiękowych i przygotowanie dystrybucji.

## 0.8 — Visual Overhaul
- Pełny pierwszy komplet autorskiej oprawy w stylu dark fantasy pixel art.
- 8 bohaterów, 16 typów wrogów, alternatywne fazy, pozy i arkusze 4×6.
- 4 areny, trzy mapy, menu, 15 wydarzeń i kupiec; parallax i cząsteczki.
- 42 karty, 24 trinkiety, 16 bazowych typów kości, 9 skinów, ikony stanów.
- Przebudowa HUD, interfejsu sklepu, wydarzeń i paczek; animowane odsłanianie.
- Brak zmian zasad v0.7; zachowanie aktywnego runa oraz save schema 7.
- Następne: ręczny playtest w silniku, feedback od gracza, finalne sprite-sheety i oprawa dźwiękowa.
