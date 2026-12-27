# Combat overhaul 0.6
## Zasady
Wybierz cel (mysz / F1-F3) oraz akcję (1–7); następnie Spacja rzuca jedną klasową kością oraz opcjonalną kością defensywną. Akcja zostaje zablokowana do końca tury. Na maksymalnym wyniku zawsze uruchamia się specjal klasowy. Na d100 moc bazowa jest znormalizowana do 1–10, ale karty i specjal używają rzeczywistego wyniku.
Każdą walkę zaczynasz z 2 energii, limit 6. Akcje podstawowe generują 1; umiejętności kosztują 2–3, cooldown liczy pełne kolejne tury. Blok absorbuje obrażenia od kolejnych wrogów i znika po turze. Przerzut zachowuje akcję i kość obrony; limit dwóch na walkę. Ward of Ash przy zgodnym rzucie, Inner Harmony lub Mana Shield mogą dać jeden dodatkowy przerzut w ramach wspólnego limitu.
Niski rzut: dolne 30% (minimum 1); wysoki: od 70% w górę. Umiejętności wybierasz na poziomach 3 i 5 po wyborze statystyk.
## Pasywki
- Wojownik: do 3 obrażeń riposty po bloku, +2 osłony przy słabym rzucie.
- Mag: +1 energii i Burn 1 przy słabym rzucie.
- Łotrzyk: combo, trzeci cios zwiększa obrażenia o 3; słaby rzut daje 3 osłony.
- Barbarzyńca: furia (0–4) rośnie po obrażeniach lub słabym rzucie i zwiększa obrażenia.
- Mnich: skupienie (0–4), wydawane przy wysokim rzucie za +2 obrażenia/punkt; słabe rzuty leczą 2.
- Paladyn: do 4 dodatkowych obrażeń z osłony, słaby rzut +2 osłony.
- Łowca: kolejne trafienie oznaczonego celu +3 przebicia; słaby rzut +1 energii i +1 osłony.
- Nekromanta: dusze po zabiciu i słabym rzucie; aktywny sługa daje +2 obr. i zużywa duszę za kolejne +3.
## Statusy i intencje
Stun pomija akcję; Weakness zmniejsza obrażenia o 30% przez 2 akcje; Freeze o 50% przez 1; Vulnerability zwiększa bezpośrednie obrażenia o 30% przez 2 akcje. Poison/Burn/Bleed zachowują mechanikę odświeżenia siły i czasu. Boss po Stun/Freeze ma krótką odporność. Przerwanie usuwa ładowanie albo już zapowiedziany silny atak. Intencja ładowania pokazuje wartość przyszłego ataku; pozostałe wyświetlają aktualne obrażenia przed blokiem.
W zależności od wroga i fazy: atak, specjalny, ładowanie, ciężki cios, pancerz, leczenie. Lich przy 55% wzywa szkielet, Infernal w II fazie podpala bohatera specjalnym atakiem; Titan w parzystych turach przechodzi w pancerną postawę; Fatebreaker przy 55% i 30% HP zmienia fazę oraz cykl ataków.
## Testy i ograniczenia
Testy automatyczne w Lua 5.4, bez uruchomienia faktycznego okna LÖVE2D. Symulator kieruje się heurystyką, nie jest gwarancją docelowej trudności gracza. Pełne wyniki w BALANCE_SIM_V06_RESULTS.txt. Grafika placeholder, opcjonalne pozy do zastąpienia. Animacja ruchu/kości/efektów w kodzie; nie są to jeszcze docelowe klatkowe animacje stworzone przez grafika.
