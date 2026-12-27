# Raport v0.6
- Core: 1 794 728 sprawdzeń.
- Combat-specific: 2 026 sprawdzeń, 29/100 testowych walk multi z trzema wrogami.
- UI smoke: 1 181 kontroli granic i przejść ekranów w obu językach (mock LÖVE).
- Main callbacks: akcji nie można pominąć, rzut i atak animowane osobno, automatyczny powrót do mapy z zapisem po wygranej.
- 2 000 symulowanych kampanii (8×200 Standard + 2×200 Warrior na Veteran/Nightmare), 40 porównań z serializacją. Wyniki: BALANCE_SIM_V06_RESULTS.txt.
- Sprawdzono składnię wszystkich plików Lua, działanie logiki i zapisu. Brak dostępnego właściwego LÖVE2D w środowisku testowym; nie zweryfikowano rzeczywistego renderingu ani odsłuchu w grze na Windows/macOS. Próbki WAV zdekodowane i sprawdzone pod kątem długości/poziomu.
