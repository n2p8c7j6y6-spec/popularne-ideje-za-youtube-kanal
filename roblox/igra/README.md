# Poke A Giant

Zbudi spečega velikana, beži domov in ga ujemi v svojo ogrado.

![Predogled mape](predogled.jpg)

Slika je izrisana iz podatkov, ki jih naredi koda igre. **Ni posnetek iz Robloxa**, zato bodo svetloba, pisava in liki tam drugačni.

## Kako jo odpreš

1. Na računalnik prenesi [PokeAGiant.rbxl](PokeAGiant.rbxl).
2. Dvoklikni datoteko, da se odpre v Roblox Studiu.
3. Pritisni **Play**.

V Studiu se napredek namenoma ne shrani. Shranjevanje deluje šele v objavljeni igri.

Pred objavo v nastavitvah igre nastavi **največ 6 igralcev** na strežnik, ker je ograd šest.

## Kaj je preizkušeno

| | Stanje |
|---|---|
| Ekonomija | 22 preizkusov, 200 navideznih igralcev na slog igranja |
| Pravila strežnika: lov, ograda, nakupi, goljufanje s teleportom | 18 preizkusov z navideznim igralcem |
| Tipi v kodi | brez napak |
| Zaslon, kamera, fizika, telefon, več igralcev, pravo shranjevanje | **ni preizkušeno**, potreben je Roblox Studio |

Velikani so za zdaj iz kock in zvok je en sam. Trgovine za Robuxe še ni.

## Za razvijalca

| Pot | Vsebina |
|---|---|
| `src/shared/Balance.luau` | vse številke igre |
| `src/shared/Catalog.luau` | otoki, velikani, redkosti, velikosti, mutacije |
| `src/server` | strežnik; odloča o vsem |
| `src/client` | zaslon, vodilna črta, gibanje velikanov |
| `tests` | preizkusi |

```bash
rojo build -o PokeAGiant.rbxl
lune run tests/sim
lune run tests/play
```

Shranjevanje uporablja [ProfileStore](https://github.com/MadStudioRoblox/ProfileStore) (Apache 2.0, glej `licenses`).
