# popularne-ideje-za-youtube-kanal

Ideje, prompt in izvorna koda za vesoljske »What if« YouTube Shorts.

| Datoteka | Vsebina |
|---|---|
| [PROMPT.md](PROMPT.md) | prompt za nove videe, ki ga lahko kopiraš, in preverjene teme |
| [OBJAVA.md](OBJAVA.md) | naslovi, opisi in pripeti komentarji za prve tri videe |
| [video/](video) | koda, ki izdela videe: animacija, glas, glasba in podnapisi |
| [roblox/RESEARCH.md](roblox/RESEARCH.md) | research za Roblox igro: žanr, zadržanje igralcev, zaslužek in predlog igre |
| [roblox/igra](roblox/igra/README.md) | prva različica Roblox igre Poke A Giant (koda, preizkusi, datoteka za Studio) |
| [roblox/PROMPTI.md](roblox/PROMPTI.md) | prompti in skilli za izdelavo igre s Claudom |

## Prvi trije videi

1. What If Every Planet Replaced the Moon?
2. Can Every Planet Fit Between Earth and the Moon?
3. What If the Moon Kept Getting Closer?

Končni MP4 niso v repozitoriju, ker jih izdela koda.

## Izdelava

Potrebuješ Node.js, Python 3, ffmpeg in pisavo [Inter](https://rsms.me/inter/).

```bash
cd video
./setup.sh      # enkrat: glasovni model, teksture, odvisnosti
./build.sh      # vsi trije videi v video/out/
./build.sh v2   # samo drugi
```

Govorjeno besedilo je v `video/vo.py`, prizori v `v1.js`, `v2.js` in `v3.js`, glasba in učinki v `mix.py`.

## Viri

- Teksture planetov: [Solar System Scope](https://www.solarsystemscope.com/textures/), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), barve prilagojene. Vir navedi tudi v opisu videa.
- Glas: [Kokoro](https://github.com/thewh1teagle/kokoro-onnx). 3D: [three.js](https://threejs.org/).
