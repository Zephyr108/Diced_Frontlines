# Raport testów v0.5

- 1 794 711 sprawdzeń rdzenia, w tym wyczerpujące przejście ścieżek w 350 mapach i losowe przejścia 300 innych map, rzuty wszystkich klas i kart, statusy, trinkiety, fazy bossów, zapis/migracja, seed i odblokowania.
- 1000 sprawdzeń elementów sterujących w symulacji ekranów PL/EN; interakcje sklepu, paczek, walki, nagród, mapy, ekwipunku, katalogów, historii i bestiariusza.
- 480/2000 nagród ze zwykłej walki zawierało kartę (oczekiwane 25%); 537/1500 sklepów zawierało ofertę kości obrony przy dostępnej kości (oczekiwane 35%).
- 1600 automatycznych kampanii na Standardzie (200/klasę), 200 Wojownikiem na Weteranie, 200 na Koszmarze. Wyniki w BALANCE_SIM_RESULTS.txt.
- Porównanie 40 kampanii z kodowaniem/dekodowaniem zapisu co 7 kroków z tymi samymi kampaniami bez zapisu. Sprawdzono ważność danych w każdym kroku testowanej kampanii; wyniki i liczba kroków zgodne.
- Użyto Lua 5.4. Brak dostępnego LÖVE2D w środowisku testowym: nie uruchomiono natywnego okna ani nie zweryfikowano wizualnie animacji i układu na Windows/macOS. Symulacja nie zastępuje testów na docelowym silniku ani ludzkiego playtestu.
