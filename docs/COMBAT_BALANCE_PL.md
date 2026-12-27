# Diced Frontlines 0.4 — mechanika i balans

## Kości klasowe

| Klasa | Kość | PŻ | Atak bazowy | Stała obrona | Szansa spec. |
|---|---:|---:|---:|---:|---:|
| Wojownik | d12 | 46 | 4 | 2 | 8,33% |
| Mag | d8 | 44 | 6 | 2 | 12,5% |
| Łotrzyk | d6 | 42 | 7 | 2 | 16,67% |
| Barbarzyńca | d20 | 54 | 1 | 1 | 5% |
| Mnich | d100 | 45 | 5 | 2 | 1% |
| Paladyn | d10 | 50 | 5 | 2 | 10% |
| Łowca | d16 | 42 | 3 | 2 | 6,25% |
| Nekromanta | d4 | 41 | 7 | 2 | 25% |

Atak normalny = wynik + statystyka ataku. Wyjątek: Mnich przelicza d100 na ceil(wynik/10) i dodaje atak; karty używają rzeczywistego wyniku 1–100. Wynik 100 włącza +20 obrażeń, 8 leczenia i 4 osłony. Pancerz odejmuje się od obrażeń nieprzebijających. Specjalny atak zastępuje zwykły i obejmuje jego obrażenia, nie jest dodatkowym osobnym atakiem.

Kości obrony: d4 = 30 G, d6 = 46 G po bossie rozdziału, d8 = 65 G po kampanii. Szansa 35% na ofertę, gdy istnieje lepsza dostępna kość. Nie kumulują się. Stała obrona bazowa maks. 4, baza specjalnej mocy maks. 6; osobne bonusy trinkietów.

## Karty: 21 wzorów, sześć slotów

| Rzadkość | Liczba | Cena G | Pokrycie oczek | Losowanie rozdział I/II/III+* |
|---|---:|---:|---:|---:|
| Common | 6 | 17–21 | 20% | 45/35/25% |
| Uncommon | 5 | 24–26 | 24% | 28/27/25% |
| Rare | 4 | 32–36 | 28% | 15/19/22% |
| Epic | 3 | 52–58 | 33% | 8/12/17% |
| Legendary | 2 | 78–82 | 37% | 3/6/8% |
| Mythic | 1 | 115 | 40% | 1/1/3% |

*Wagi renormalizowane wśród dostępnych rzadkości, gdy pula danego typu jest wyczerpana. Każda karta ma określony zakres niski/środkowy/wysoki. Dokładne oczka i moc są widoczne w sklepie i ekwipunku. Zaokrąglenie zakresu do całych oczek, minimum jedno; moc na małych kościach skalowana w dół proporcjonalnie do faktycznego pokrycia. Karty pasywne mogą zadziałać równocześnie, ale nie można posiadać duplikatów. Za cenę 42 G paczka oferuje 3 różne nieposiadane karty, wybór dokładnie jednej. Przy sześciu slotach należy zastąpić istniejącą kartę (bez zwrotu złota).

## Trinkiety

5 niezależnych miejsc. 10 zwykłych wzorów: atak (+1/+2), osłona (+1/+2), moc specjalna (+2/+3), maks. PŻ (+6/+10), złoto po walce (+3), XP po walce (+3). Ceny 30–48 G. Oferta w 45% sklepów, jeśli jest wolne miejsce i dostępny nieposiadany trinkiet. Brak wymiany lub sprzedaży. Oczyszczenie usuwa statystykę — max HP wraca do poprzedniego poziomu i aktualne HP są ograniczane do nowego maksimum.

## Wydarzenia

Sześć możliwych wydarzeń: ołtarz, relikwiarz, wędrowna kuźnia, źródło, oczyszczający płomień, porzucona karawana. Każde ma trzy progi kości klasowej: 1–floor(d/3), kolejny do floor(2d/3), reszta do d. D100: 1–33, 34–66, 67–100. Efekty (uzdrawianie, złoto, utrata HP/złota, statystyki, trinkiet, usunięcie) są widoczne przed rzutem. Ujemny efekt HP z wydarzenia nie zabija — zostaje co najmniej 1 HP. Oczyszczenie pozwala wybrać jeden trinkiet do usunięcia lub zrezygnować. Jeżeli nie ma trinkietów, leczy zamiast tego.

## Osiągnięcia i skiny

- Classic — od początku.
- Ember — 10 wykonanych specjalnych ataków.
- Ivory — pokonany boss rozdziału.
- Violet — 5 otwartych paczek.
- Obsidian — ukończenie kampanii.
- Aurora — pokonanie rozdziału 5 Endless.

Skórki są wyłącznie kosmetyczne. Jedna globalna skórka dotyczy obu kości, ale nie wpływa na RNG. Wcześniejsze statystyki, skiny i liczniki z v0.3 są zachowane; przy migracji z v0.1/v0.2 brakujące liczniki zaczynają się od zera.

## Wynik testów balansu

`tests/balance_sim.lua` symuluje po 250 kampanii każdą klasą (2000 razem). Strategia automatyczna wybiera trasę, sklep, leczenie, nagrody, karty z paczek i zakupy; nie reprezentuje prawdziwego gracza. Po korektach wynik końcowy wyniósł ok. 54–76% zwycięstw (patrz BALANCE_SIM_RESULTS.txt). To wstępna kalibracja, nie ostateczny balans. Trzeba ocenić rzeczywiste tempo walk, siłę kombinacji kart/trinkietów i opłacalność kupowania paczek w kolejnych playtestach.

## Mapa i nagrody (0.4)

7 kroków: ukryta walka startowa, tajemnicze pole, wybór sklepu/tajemniczego pola, obowiązkowy miniboss, tajemnicze pole, wybór sklepu/tajemniczego pola, boss. Połączenia są ograniczone do sąsiednich pasów. Zwykłe ?: 45% walka, 15% zasadzka, 25% wydarzenie, 10% obóz, 5% skarb (16–25 G). Po dwóch zwykłych walkach z rzędu kolejne ? nie generuje walki (62% event, 25% obóz, 13% skarb). Sklepy na środkowej ścieżce są opcjonalne, ale osiągalne z każdego pasa.

| Walka | G | XP | Nagroda |
|---|---:|---:|---|
| Zwykła | 18 | 12 | 25% jedna karta |
| Zasadzka | 27 | 18 | 25% jedna karta |
| Miniboss | 35 | 26 | 1 z 3 różnych trinkietów, +20 G przy braku miejsca |
| Boss | 50 | 40 | 1 z 3 kart Rare+, pełne leczenie |
| Finał | 80 | 60 | zakończenie kampanii |

Złoto/XP uwzględniają bonusy trinkietów. Kartę można odrzucić; gdy sloty są pełne, wybrać kartę do wymiany. Trinkiet można odrzucić; żaden nie jest automatycznie podmieniany. Po każdym awansie (próg poziom × 20 XP) oddzielny wybór jednego z 3 losowanych dostępnych ulepszeń: +2 ATK, +8 maks. PŻ i leczenie 8, +1 obrony, +2 mocy specjalnej, +3 G po wygranej. Przy limitach obrony i mocy pula pomija niekwalifikujące się opcje. Zapis zachowuje oferty oraz liczbę oczekujących awansów.

## Przeklęte trinkiety (4 nowe)

| Trinkiet | Korzyść | Cena mechaniczna |
|---|---|---|
| Krwawy pakt | +4 ataku | −1 obrony |
| Pusta skorupa | +3 obrony | −2 ataku |
| Pożerające serce | +18 maks. PŻ | −4 XP po walce |
| Chciwy idol | +10 G po walce | −1 ataku |

Sklep i nagroda po minibossie ujawniają obie strony przed wyborem. Losowy event trinkietu wybiera wyłącznie zwykłe, aby nie narzucać klątwy. Usunięcie w oczyszczeniu cofa również karę.

## Statusy (0.4)

Trucizna (3 fazy) i podpalenie (2 fazy) zadają obrażenia przed kontratakiem, niezależnie od pancerza. Krwawienie (2 ataki) zadaje obrażenia po ataku przeciwnika, więc nie blokuje tego ataku. Statusy dotyczą celu trafienia; ponowna aplikacja odświeża czas i zachowuje większą moc, nie dodaje mocy z poprzednich tur. Kradzież życia leczy do wartości karty, ograniczona faktycznymi obrażeniami bezpośrednimi (nie DoT). Wartości kart są skalowane do kości klasy; różne aktywne karty tej samej kategorii sumują aplikowaną moc w bieżącym rzucie.

Balans: wraz z rozdziałami rośnie skalowanie przeciwników i nacisk minibossów/bossów; finał ma osobną skalę. Wyniki w BALANCE_SIM_RESULTS.txt.
