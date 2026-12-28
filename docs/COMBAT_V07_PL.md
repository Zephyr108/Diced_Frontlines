# Diced Frontlines 2.0 — walka v0.7

## Kolejność tury

1. Sprawdź intencję każdego wroga (rodzaj akcji i zakres obrażeń przed blokiem; opis specjalnego efektu i kart w podpowiedzi).
2. Wybierz cel i akcję bohatera przed rzutem. Przycisk akcji pokazuje zakres własnych obrażeń; rzut można zmienić tylko przy dostępnej zdolności przerzutu.
3. Po zatwierdzeniu wyniku następuje animacja i rozliczenie efektów bohatera.
4. Każdy żywy przeciwnik, który może wykonać akcję, kolejno rzuca własną kością i wykonuje zapowiedzianą akcję. Nie ma rzutu wroga pokonanego, ogłuszonego, przełamanego lub z przerwanym atakiem.
5. Statusy i reakcje są rozliczane przez silnik, a kolejne intencje pokazane przed następną decyzją. Regulacja prędkości ×1, ×1.5, ×2 nadal działa.

## Decyzje

- Atak bezpośredni: nastawiony na obrażenia.
- Gardy i akcje defensywne: mniej obrażeń, możliwość Perfect Guard (wynik w górnej ćwiartce kości, próg widoczny w podpowiedzi); unikalna reakcja klasy może wystąpić raz na turę przeciwników.
- Break: ignoruje połowę pancerza, mocniej buduje Stagger, ale pozostawia mniej obrony.
- Umiejętności: wydają energię i mają własne czasy odnowienia, można przerwać ładowane ataki.
- Zmiana rodziny akcji (Attack, Defend, Break, Skill): +1 obrażenie, +7 punktów Stagger; trzy kolejne zmiany dają +1 energii. Powtórzenie nie ma bezpośredniej kary, lecz resetuje serię.
- Każdy wróg ma osobną skalę Stagger 0–100. Przełamanie pomija jego następną akcję i zwiększa obrażenia kolejnego bezpośredniego trafienia o 25%, pomijając jego pancerz.

## Przeciwnicy

Typy i kości są stałe: Skeleton d6, Ghoul d8, Wraith d10, Gravekeeper d12, Lich d14, Imp d4, Hellion d16, Succubus d9, Ash Knight d18, Infernal Overlord d20, Iron Golem d11, Steam Warden d13, Mecha Colossus d15, Forge Guardian d17, Mechanical Titan d24, Fatebreaker d100. Obrażenia, zdrowie i pancerz skalują się niezależnie od liczby ścian kości.

Każdy typ ma własny automatyczny efekt maksimum, a minimalny rzut osłabia akcję podstawową. Przykładowo Skeleton może wykonać dwa ciosy, Ghoul odnowić zdrowie, Wraith ominąć część bloku, Lich uleczyć drużynę, a Fatebreaker zadać dodatkowe obrażenia, leczyć się i ominąć blok. Efekty liczbowe i warunki są opisane w grze po najechaniu na przeciwnika.

Elity i bossowie posiadają określone z góry karty przeciwników (6 wzorów, niezależnych od puli kart bohatera), aktywowane na niskich lub wysokich wynikach. W grupie wrogowie potrafią leczyć, osłaniać i wzmacniać sojuszników. Wybrane agresywne typy od tury 5 stopniowo zyskują furię (+1 siły co dwie tury, maksymalnie +4). Maksymalne rzuty nie są tym samym co krytyk bohatera: mogą uruchamiać także efekty defensywne lub wspierające.

## Zapis i kompatybilność

Rzuty i akcje są rozliczane w kolejności i zapisywane atomowo po całej turze. Animacja prezentuje rzeczywiste zdarzenia w tej samej kolejności, a nie osobne losowania. Wznowienie gry po przerwaniu animacji prowadzi do końcowego, w pełni rozliczonego stanu tury. Metaprogresja v0.6 i wcześniejszych wersji jest migrowana; aktywna rozgrywka wymaga rozpoczęcia nowego runa. Nie nadpisujemy poprzednich plików zapisów.

Wartości liczbowe i algorytm zachowań są prototypowym balansem do ręcznych playtestów. Brak finalnych sprite'ów nie blokuje gry.
