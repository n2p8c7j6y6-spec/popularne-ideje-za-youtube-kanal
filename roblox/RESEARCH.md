# Roblox igra: research in predlog

Stanje: 29. december 2026. Prompti za izdelavo so v [PROMPTI.md](PROMPTI.md), prva različica igre pa v mapi [igra](igra/README.md).

## Kratko

1. **Igra s tvojih slik je Snipe For Animals** (Marde Studios), objavljena 14. novembra 2026. V treh tednih je prišla med največje igre na Robloxu.
2. **Mape ne kopirava ena na ena.** Roblox uradno piše, da iger, ki so preveč podobne obstoječim, ne priporoča več prednostno. Obdrživa obliko (dolga proga s conami in ograde na začetku), vse ostalo je najino.
3. **Najina novost:** zbudiš spečega velikana in bežiš domov. **Velikan, ki te lovi, je nagrada:** če prideš v svojo ogrado, je ujet in ti služi denar. Prejšnji predlog s katapultom sem opustil, ker take igre že obstajajo.
4. **Prvih 10 sekund je najpomembnejših.** Uspešnice dajo prvo nagrado po 2 do 27 sekundah.
5. **Te igre hitro padejo.** Throw Food For Animals je v petih tednih padla z 294.000 na 25.000 igralcev. Dogodki in posodobitve za prve štiri tedne morajo biti pripravljeni pred objavo.
6. **Nova igra najprej ne doseže otrok.** Do preverjanja jo vidijo samo igralci s potrjeno starostjo 16+. To je treba načrtovati od začetka.

### Kako zanesljivi so podatki

| Oznaka | Pomen |
|---|---|
| **A** | Uradna Robloxova dokumentacija |
| **B** | Izmerjeno iz javnih Robloxovih podatkov 22. decembra 2026 (meritve paketa RoDesigner, ne moje) |
| **B\*** | Moja meritev iz javnih Robloxovih podatkov 29. decembra 2026 okoli 22. ure UTC |
| **C** | Wikiji, novice in sledilniki, ki si pogosto nasprotujejo |
| **D** | Moj predlog ali presoja, še ne preizkušeno |

**Česa nisem mogel narediti:** YouTube zahteva prijavo, zato videov **nisem gledal**. Za 20 videov sem prebral naslove, oglede, opise in poglavja, ne pa celotne vsebine. Tudi igre nisem igral. Opiram se na tvoje slike, dokumentacijo in meritve.

---

## 1. Kako deluje igra s tvojih slik

**Osnovna zanka:** ustreli žival → žival pride v tvojo ogrado → vsako sekundo služi denar → kupiš boljšo puško in treniraš moč → dosežeš daljšo cono z redkejšimi živalmi.

| Element | Kaj sem videl ali našel | Zakaj deluje |
|---|---|---|
| Dolga proga | Cone v vrsti, vsaka druge barve, vse vidne od začetka | Ves čas vidiš, kam še lahko prideš |
| Ograde vseh igralcev | 6 igralcev na strežnik, ograde druga ob drugi (B) | Tujega velikana vidiš in ga hočeš tudi ti |
| Velikost | Boljša žival je tudi fizično ogromna | Status vidijo vsi |
| Dve številki | Moč (216M) in denar (429T) | Vedno raste vsaj ena |
| Časovniki | Skrinja čez 4:41, Rift čez 14:41, dogodek čez 3 dni | Razlog, da ostaneš še pet minut in se vrneš jutri |
| Zbirka (Index) | Približno 160 do 180 živali, viri se ne ujemajo (C) | Dolgoročni cilj |
| Mutacije in velikosti | Gold, Rainbow, Huge, Titanic … (množitelji se med viri razlikujejo, C) | Ista žival je lahko spet zanimiva |
| Nakupi | Lucky Snipe za 14 Robuxov, x2 Money za 149 | Zelo poceni prvi nakup |

**Slabost, ki jo vidim na tvojih slikah:** med dvema slikama je minilo približno 1 dan in 22 ur (odštevanje dogodka je padlo s 5 dni 15 ur na 3 dni 17 ur). Moč je ostala **216M**, zaslužek pa **23,6B/s**. Ne vem, koliko si vmes igral, a če si, si obtičal. Pri najini igri mora vsak obisk vidno premakniti vsaj eno številko.

### Žanr v številkah (B)

| Igra | Objavljena | Igralcev hkrati, 22. 12. | Kaj pove |
|---|---|---|---|
| Steal An Egg | 25. 7. 2026 | 395.000 | Kraja in tveganje držita najdlje |
| Snipe For Animals | 14. 11. 2026 | 172.000 | Ista ideja z novim glagolom je uspela drugič |
| Throw Food For Animals | 18. 9. 2026 | 12.000 | Tedensko povprečje: 84.000 → 294.000 → 25.000 |
| Break and Steal an Egg | 5. 9. 2026 | 1.800 | Hitra kopija, padec za 98 % v sedmih tednih |
| Throw An Egg! | – | 18 | Kopija z istim merilnikom in kamero ni nikoli uspela |

Vrh igre Snipe For Animals različni viri navajajo med 194.000 in 860.000 (C), zato mu ne zaupam.

### Sveže stanje (B\*)

| Igra | Igralcev hkrati | Kaj pove |
|---|---|---|
| Steal An Egg | 351.900 | Ukradeš jajce in bežiš domov. Po petih mesecih še vedno prva |
| Steal a Brainrot | 270.000 | Tudi tu nosiš plen domov pod pritiskom |
| Chop a Tree and Grow an Egg | 172.900 | 98 % všečkov, plen neseš domov, preden ga kdo vzame |
| Snipe For Animals | 95.800 | Teden prej 172.000 |
| Drag a Zombie Home | 13.000 | Stara 24 dni |
| Launch Yourself For Eggs | 9.100 | Moja prejšnja ideja, že narejena |
| Roar, Yell, Whistle, Magnet, Golf … For Animals | večinoma 0–50 | Samo zamenjan glagol ne zadošča |

**Nauk:** nov glagol na isti igri skoraj vedno propade. Najbolje držijo igre, kjer **bežiš domov in lahko plen izgubiš**. Na tem stoji najina ideja.

---

## 2. Kako te Roblox pokaže igralcem (A)

Najpomembnejši signali za priporočila na domači strani:

1. **Klik v igro**, ko jo nekdo vidi. Odločata ikona in sličica.
2. **Hiter odhod** v prvi igri. To je negativen signal; meri se odhod po 61 do 180 sekundah.
3. **Število dni**, ko se igralec vrne: 1. dan, 2. do 7. dan, 8. do 28. dan.
4. **Čas igranja**, največ 60 minut na dan na igralca.

Pomembno je še igranje s prijatelji, število pravih obiskov ter dnevi in znesek porabe.

- Štejejo povprečja na igralca, zato majhna igra ni v slabšem položaju.
- Igralci iz oglasov pri tem razvrščanju ne štejejo. Oglasi igro samo zaženejo.
- Slab začetek ni usoden. Igro lahko popraviš in Roblox jo testira znova.
- Brez lastne sličice ni priporočil. Naslovi v slogu »Robux! Play now!« dosežejo manj ljudi.

### Kaj je dober rezultat

GameAnalytics 2026, več kot 500 uveljavljenih iger:

| | Povprečna igra (mediana) | Najboljši 1 % | Najin cilj (D) |
|---|---|---|---|
| Vrnitev naslednji dan (D1) | 10,3 % | 22,2 % | 15 % |
| Vrnitev po 7 dneh (D7) | 1,6 % | 9,1 % | 4 % |
| Vrnitev po 30 dneh (D30) | 0,5 % | 4,7 % | 1,5 % |
| Dolžina obiska | 9,8 min | 21,1 min | 14 min |

Na YouTubu boš slišal, da je dober D1 40 %. Po GameAnalytics take številke večinoma prihajajo iz majhnih vzorcev iger, ki so jih že promovirali.

---

## 3. Kako zadržati igralce

### Prva minuta

Čas do prve nagrade v uspešnicah (B): Steal An Egg 2 s, Ragdoll Playground 6 s, +1 Spider Arm 13 s, Throw Food For Animals 16 do 27 s.

En razvijalec je v svoji igri izmeril, da se je naslednji dan vrnilo 1,7 % tistih, ki so odšli v prvi minuti, in 11,4 % tistih, ki so ostali vsaj 20 minut (CCU Lab, ena igra).

**Kako je v najini igri:**

| Čas | Kaj se zgodi |
|---|---|
| 0 s | V ogradi že stoji en velikan in služi |
| 1 s | Svetleča črta pokaže najbližjega spečega velikana: **Poke a sleeping giant!** |
| okoli 5 s | Zbudiš ga: **IT WOKE UP! RUN HOME!** Prvi je namenoma počasen |
| okoli 9 s | Prvi velikan je ujet (izmerjeno v preizkusu z navideznim igralcem) |
| okoli 40 s | Prvi boljši čevlji (simulacija) |
| okoli 4 min | Drugi otok (simulacija) |

Brez okna s pravili, brez dnevne nagrade čez cel zaslon in brez ponudbe za nakup v prvih treh minutah.

### Vedno trije cilji na zaslonu

- **Zdaj (30 s):** »Še 120 kovancev do boljših čevljev.«
- **Danes (10 min):** »Še 400 moči do Ledene cone.«
- **Ta teden:** »Zbirka: 14/60. Nagrada pri 20.«

### Zakaj bi se vrnili

| Kdaj | Mehanika |
|---|---|
| Čez 5 minut | Brezplačna skrinja |
| Čez 15 minut | Kratek dogodek na mapi za vse igralce |
| Čez nekaj ur | Zaslužek, ko te ni, z omejitvijo 8 ur; velik zaslon »Zaslužil si …« |
| Jutri | Jajce, ki se izvali jutri, in dnevna naloga |
| V soboto | Dogodek v živo z razvijalcem in posebno zverjo |
| Čez en teden | Nova cona ali 6 do 10 novih živali |
| Čez en mesec | Ponovni začetek (rebirth) z novo sposobnostjo, ne samo x2 |

Dogodki v živo močno dvignejo število igralcev ([Tubefilter](https://www.tubefilter.com/2025/08/25/roblox-grow-garden-steal-brainrot-admin-war-record/)). Da bi dolgoročno izboljšali vračanje, nisem našel dokaza. Vzdržujejo naj navado, ne nadomeščajo dobre igre.

### Malenkosti, ki ločijo dobro igro od povprečne

- **Vsak dotik ima odziv** v manj kot 0,1 s: zvok, stisk gumba, delček efekta.
- **Redkost je vidna z barvo, obliko in zvokom**, nikoli samo z barvo.
- **Pogosta nagrada je kratka, redka je dolga:** navadna 0,3–0,6 s, legendarna 2,5–4 s, mitska 4–6 s in napis za cel strežnik.
- **Pred razkritjem kratka tišina** (0,1–0,25 s), potem pok.
- **Nikoli ne hlini, da je skoraj zadel** boljšo nagrado.
- **Gumbi:** debel črn rob, temnejši spodnji rob, živa barva, relief kockic. Zelena je nakup, rdeč X je zapri.
- **Napredek se shrani v vsakem trenutku.**
- **Najprej telefon.** Preizkus na šibkem telefonu je obvezen.

---

## 4. Najina igra (D)

**Delovno ime: Poke A Giant.** Zbudi velikana. Beži domov. Tvoj je.

### Kaj je drugače

| | Snipe / Throw igre | Steal An Egg | Najina igra |
|---|---|---|---|
| Dejanje | Ustreliš in gledaš | Vzameš jajce in bežiš | **Zbudiš velikana in bežiš pred njim** |
| Nagrada | Žival se pojavi v ogradi | Jajce, ki ga neseš | **Tisti, ki te lovi** |
| Napetost | Skoraj je ni | Lovijo te | Boljši velikan je hitrejši, zato tvegaš več |
| Neuspeh | Zgrešiš | Izgubiš jajce | Velikan te izpljune, dobiš tolažilni denar in takoj poskusiš znova |

**Ali že obstaja?** V Robloxovem iskalniku sem 29. 12. preveril 11 iskanj (poke the giant, chased by giants, trap a giant …). Našel sem le zelo majhne podobne igre: Bait A Monster (0 igralcev), Steal A Giant (4), Lure Sea Monsters (8). Nisem jih igral, zato **ne morem zagotoviti, da je ideja povsem nova**. Tek domov si deli s Steal An Egg.

### Zanka in nabiranje moči

1. **Treniraj** na modri plošči. Moč pomeni hitrost.
2. **Izberi velikana.** Ime, redkost in zaslužek vidiš, še preden ga zbudiš.
3. **Zbudi ga in beži.** Rumene plošče na poti te pospešijo.
4. **V svoji ogradi ga ujameš.** Služi vsako sekundo, tudi ko te ni.
5. **Kupi boljše čevlje** in povečaj ogrado, nato gremo na naslednji otok.

### Mapa

Ista oblika kot na tvojih slikah: ograde na začetku, dolga proga naprej. Svet je najin: šest lebdečih otokov (travnik, gobe, led, vulkan, sladkarije, vesolje).

### Že narejeno

6 otokov, 36 velikanov, 5 velikosti, 4 mutacije, 12 parov čevljev, trening, trofeje za moč, zbirka, brezplačna skrinja, Golden Storm vsakih 15 minut, zaslužek v odsotnosti, rebirth, bonus za prijatelje, shranjevanje.

### Še manjka

Pravi 3D modeli, zvoki in animacije, trgovina, dnevne naloge, ikona in sličice.

---

## 5. Zaslužek

### Predlagana ponudba (D, cene po meritvah B)

Uspešne igre imajo običajno 4 do 8 trajnih nakupov. Najpogostejše cene so 99, 149, 199, 299 in 399 Robuxov. Snipe For Animals ima samo dva, po 149.

| Nakup | Robux | Vrsta |
|---|---|---|
| x2 denar | 149 | trajno |
| x2 trening | 149 | trajno |
| Samodejni trening | 199 | trajno |
| VIP (videz, sled, naziv, majhen bonus) | 299 | trajno |
| +4 mesta v ogradi | 199 | trajno |
| Začetni paket | 49 | enkrat, po 10 minutah igre |
| Kovanci | 25 / 99 / 399 | večkrat |
| Ujemi velikana, ki ti je pobegnil | 15 | večkrat |

- Ponudbo pokaži **takrat, ko jo igralec potrebuje**, na primer več mest, ko je ograda polna.
- **Video za nagrado** je možen od 2.000 različnih obiskovalcev na mesec, z nekaj pogoji (A).
- **Robloxova nagrada:** 5 Robuxov na dan za vsakega aktivnega kupca, ki pri tebi igra vsaj 10 minut, če je tvoja igra med njegovimi prvimi tremi tisti dan (A).
- Po podatkih GameAnalytics v enem letu karkoli zapravi le okoli 3,8 % igralcev. Igra mora biti popolna tudi za ostale.

### Naključni nakupi

Če nekaj naključnega stane Robuxe, moraš **pred nakupom** pokazati vse možne nagrade in točne verjetnosti s seštevkom 100 % (A). Velja tudi za dodatke k sreči. V nekaterih državah so taki nakupi prepovedani in jih mora igra tam skriti. **Predlagam, da jih na začetku sploh ni.** To je preprosteje in poštenejše do otrok.

### Realna pričakovanja

- Izplačilo: 30.000 zasluženih Robuxov = **114 USD**. To je tudi najmanjši znesek. Star moraš biti vsaj 13 let (A).
- V enem od videov avtor trdi, da je z okoli 100 igralci hkrati zaslužil 2.000.000 Robuxov. Po osnovnem tečaju je to 7.600 USD. Tega nisem mogel preveriti.
- Mediana med aktivnimi simulatorji je le **40 igralcev hkrati**. Žanr je najbolj natrpan na Robloxu. Zaslužka ti ne morem obljubiti.

---

## 6. Pred objavo: doseg otrok

Nova igra je najprej na voljo samo igralcem s potrjeno starostjo 16+. Za mlajše potrebuješ (A):

1. potrjen račun: ocena starosti z obrazom, če si mlajši od 18 let, sicer osebni dokument,
2. dvostopenjsko preverjanje,
3. izpolnjen vprašalnik o vsebini z oceno Minimal, Mild ali Moderate; za najmlajše (5–8) Minimal ali Mild,
4. naročnino Roblox Plus ali Premium vsaj 2 meseca **ali** vračljivo plačilo 1.000 Robuxov,
5. 100 različnih obiskov zelo aktivnih igralcev v 60 dneh in pregled varnosti.

Najina igra nima pušk, kar olajša nizko oceno vsebine.

---

## 7. Načrt

| Faza | Kaj nastane | Naprej gremo, ko |
|---|---|---|
| 1. Koda | Mapa, lov, ograde, ekonomija, shranjevanje | **narejeno**, preizkušeno zunaj Robloxa |
| 2. Občutek | Prvi preizkus v Roblox Studiu in na telefonu | se petim prijateljem zdi beg zabaven |
| 3. Videz | Pravi velikani, otoki, efekti, zvok | teče gladko na šibkem telefonu |
| 4. Zadržanje | Dnevne naloge, posebni dogodki | testni igralci ostanejo vsaj 10 min |
| 5. Objava | Trgovina, sličice, preverjanje 16+ | nakup in shranjevanje sta preizkušena v živo |
| 6. Prve 4 tedne | Vsak teden nova vsebina, ob sobotah dogodek | – |

Po objavi popravljaj v tem vrstnem redu: **prva minuta → vrnitev naslednji dan → 7. dan → zaslužek**.

---

## 8. Dvajset YouTube videov

Izbrani po ogledih in uporabnosti. Ogledi so z dne 29. 12. 2026. Povzetek je iz naslova in opisa, ne iz ogleda. V opisih več videov je povezava do plačljivega orodja (ForgeGUI, Meshy, Higgsfield), zato priporočila orodij jemlji kot oglas.

| # | Video | Ogledi | Zakaj ga pogledati |
|---|---|---|---|
| 1 | [AI Built My Roblox Game in 2 Hours](https://youtu.be/fDZ8GX4aGzc) | 1.770.248 | Claude + Studio, objava, 7 dni rezultatov |
| 2 | [I Tested Every Roblox AI](https://youtu.be/MBRNAqkDEFA) | 1.399.388 | Primerjava AI orodij |
| 3 | [The Story of +1 Speed Keyboard Escape](https://youtu.be/nSTloqJbPsM) | 1.264.252 | Zgodba avtorja velike uspešnice |
| 4 | [I Made Steal An Egg 2!](https://youtu.be/wbNfVGRtM7s) | 883.834 | Poskus uspešnice v 24 urah |
| 5 | [I Made a VIRAL Roblox Game Without AI](https://youtu.be/Cc7HT3uNjeQ) | 730.792 | Pristop brez AI |
| 6 | [I Tried Making a Viral Roblox Game With AI](https://youtu.be/xxeNaxrfRVs) | 625.374 | Od ideje do oglasov |
| 7 | [How to make Roblox Games Using Claude](https://youtu.be/4ojmHWn_rxY) | 563.965 | Potek dela s Claudom |
| 8 | [How To Make A Popular Roblox Game](https://youtu.be/Le4QhC3dDGk) | 562.658 | Osnove, AlvinBlox |
| 9 | [Building a Viral Roblox Game with AI](https://youtu.be/OfObWnrucRY) | 559.754 | Pet krogov testiranja |
| 10 | [Can I Make a VIRAL Christmas Game in 2 WEEKS?](https://youtu.be/N5bBgo3Kn8I) | 497.956 | Sezonska igra |
| 11 | [I Made a Successful Roblox Game to Prove It's Not Luck](https://youtu.be/RIWPfMJyVhQ) | 488.266 | Izboljševanje številk |
| 12 | [How My 100 Player AI Game Made 2,000,000 Robux](https://youtu.be/KoGT6LokHBE) | 484.808 | Zaslužek majhne igre |
| 13 | [My Roblox Game Went VIRAL. Here's What It Made!](https://youtu.be/jHtehkAT2vo) | 463.384 | Zaslužek uspešnice |
| 14 | [ChatGPT vs Claude make Throw Food for Animals](https://youtu.be/sEo9coLeu5E) | 431.852 | **Najbližje najini igri** |
| 15 | [GPT 6 Astra vs Fable 5.1 Make A Viral Roblox Game](https://youtu.be/YX6A6x8s2ok) | 421.099 | Primerjava modelov, oglasi |
| 16 | [How To Connect Claude Code To Roblox Studio](https://youtu.be/GAk4N_BtuSs) | 371.067 | **Povezava korak za korakom** |
| 17 | [Here's Why Roblox Games Blow Up](https://youtu.be/Y93DRfB-Deo) | 317.488 | Ideja, algoritem, zadržanje |
| 18 | [I Made 3 Viral Roblox Games in a Row](https://youtu.be/_JyiKfNNqls) | 108.633 | Pet dragih napak |
| 19 | [How to Get Players on Your Roblox Game, FAST](https://youtu.be/AE9h4cXEawU) | 92.446 | Prvi igralci |
| 20 | [How to Make Players ADDICTED to Your Roblox Game](https://youtu.be/tQh6z94lpus) | 87.220 | **Sedem načinov za vračanje igralcev** |

Manj gledana, a bolj strokovna: [The Retention Playbook, RDC 2025](https://youtu.be/YgyfcMfxQcI) (Roblox) in [Retention Maxxing](https://youtu.be/t5Q3XT1xYAc) (40 min samo o vračanju igralcev).

Če imaš čas za tri: 14, 16 in 20.

---

## 9. Viri

**Uradno (Roblox/creator-docs, posodobljeno 29. 12. 2026):** [Discovery](https://create.roblox.com/docs/discovery), [Discovery FAQ](https://create.roblox.com/docs/discovery-faq), [Onboarding](https://create.roblox.com/docs/production/game-design/onboarding), [Retention](https://create.roblox.com/docs/production/analytics/retention), [Kids and Select](https://create.roblox.com/docs/production/publishing/kids-and-select), [Paid random items](https://create.roblox.com/docs/production/monetization/paid-random-items), [Developer Exchange](https://create.roblox.com/docs/production/monetization/developer-exchange), [Creator Rewards](https://create.roblox.com/docs/creator-rewards), [Studio MCP](https://create.roblox.com/docs/studio/mcp)

**Meritve:** [RoDesignerAI/roblox-skills](https://github.com/RoDesignerAI/roblox-skills), [GameAnalytics 2026](https://www.gameanalytics.com/reports/2026-roblox-report) (številke povzete po paketu RoDesigner in iskalniku)

**O igri (prebrano prek iskalnika, ne neposredno):** [Youxichaguan](https://youxichaguan.com/en/archives/227974), [Pro Game Guides](https://progameguides.com/roblox/complete-snipe-for-animals-beginners-guide/), [RoStats](https://rostats.io/games/10776692342), [Catch and Ride a Pet!](https://www.roblox.com/games/81186803521692/Catch-and-Ride-a-Pet)
