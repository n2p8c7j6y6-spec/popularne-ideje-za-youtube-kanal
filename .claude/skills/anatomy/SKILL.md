---
name: anatomy
description: Tehnično stvar razloži z interaktivnim modelom, ki ga uporabnik razstavi, zavrti ali upravlja z drsniki, namesto z golim besedilom. Uporabi za /anatomy, "pokaži mi, kako deluje X", "razstavi X" ali "interaktivna razlaga".
---

# Anatomy

Rezultat je ena stran HTML, v kateri uporabnik mehanizem premika in vidi posledice.

1. **Dejstva.** Preveri, kateri deli obstajajo, kako so povezani in kaj sproži kaj. Česar ne moreš potrditi, izpusti ali označi kot poenostavitev.
2. **Ena ideja.** Zapiši stavek, ki ga mora uporabnik po igranju razumeti. Vse, kar mu ne služi, izpusti.
3. **Model.** 4–8 delov v SVG ali canvasu, za pravo 3D three.js. Abstraktno stvar prikaži kot stroj, pri katerem vsak del nekaj pomeni.
4. **Upravljanje.** Vključi:
   - drsnik za glavno količino (plin, hitrost, razdalja), ki vidno spremeni delovanje
   - drsnik "Razstavi", ki dele razmakne
   - vklop in izklop oznak; klik na del pove, kaj dela in kaj se zgodi, če odpove
5. **Preverjanje.** Stran odpri v brskalniku na širini telefona in računalnika, premakni vsak drsnik in poglej posnetek zaslona. Oznake se ne smejo prekrivati, konzola mora biti brez napak.

Stran naj deluje na dotik in s tipkovnico ter upošteva `prefers-reduced-motion`. Besedilo je v uporabnikovem jeziku. Na koncu v enem stavku povej, kaj je poenostavljeno.
