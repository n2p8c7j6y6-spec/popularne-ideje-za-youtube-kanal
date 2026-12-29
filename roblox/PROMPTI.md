# Prompti in skilli za izdelavo igre

Razlogi za odločitve so v [RESEARCH.md](RESEARCH.md). **Prva različica igre je že v mapi [igra](igra/README.md)**, zato prompti nadaljujejo od tam. V Roblox Studiu še niso preizkušeni.

## 1. Kaj potrebuješ

Za preizkus, 3D modele in objavo potrebuješ **Roblox Studio na računalniku** (Windows ali Mac).

1. Namesti Roblox Studio in Claude Code (ali Claude Desktop).
2. V Studiu odpri **Assistant → … → Manage MCP Servers** in vklopi **Enable Studio as MCP server**.
3. Razširi **Quick connect** in vklopi Claude Code ali Claude Desktop. Nato Clauda znova zaženi.
4. V Claudu napiši: `List open Roblox Studio instances.` Če najde tvoj projekt, povezava deluje.

Povezani Claude lahko bere in spreminja vse projekte, ki jih lahko odpreš v Studiu, ne samo trenutno odprtega.

## 2. Skilli so že v projektu

V mapi `.claude/skills` je 31 skillov. Claude jih naloži sam, ko odpreš ta projekt; ničesar ti ni treba nameščati.

| Paket | Kaj je noter |
|---|---|
| [RoDesignerAI/roblox-skills](https://github.com/RoDesignerAI/roblox-skills) | vseh 27: potek izdelave, raziskava trga, videz, efekti, objava. Mestoma oglašuje plačljivi dodatek, ki ga ne potrebuješ |
| [nonlooped/roblox-suite](https://github.com/nonlooped/roblox-suite) | 4: shranjevanje, omrežje, nakupi, testi |

Paketov [MSayib](https://github.com/MSayib/roblox-dev-skill) in [AshExplained](https://github.com/AshExplained/roblox-skills) nisem dodal, ker se prekrivajo z zgornjima. Vsi imajo licenco MIT. Hitro iskanje po sumljivih ukazih ni našlo težav, celotne kode paketov pa nisem pregledal.

**Previdno z modeli iz trgovine Creator Store:** lahko vsebujejo skrite skripte. Pred uporabo naj Claude v njih poišče vse skripte in jih odstrani.

## 3. Prompti po vrsti

Prompti so v angleščini, ker so v njej tudi vsi Robloxovi izrazi. Uporabi enega naenkrat. Naslednjega pošlji šele, ko prejšnji del deluje.

### Prompt 1: prvi zagon v Studiu

```text
Read roblox/igra/README.md and the code in roblox/igra. The place file PokeAGiant.rbxl is open in Studio.

The logic was tested outside Roblox. Physics, UI, camera and saving were NOT. Test them now:
1. Press Play. Report every error and warning from the console.
2. Play the first 3 minutes as a new player on a phone preset. Give the real time of: first poke, first trapped giant, first shoes.
3. Check: the beam points the right way, signs are readable from the lane, giants run smoothly and face the player, no button hides behind the thumbstick or the jump button.
4. Get caught on purpose, fall off, and reset the character during a chase. The game must recover each time.
5. Start a local server with 2 players and check that each sees the other's chase.

Fix what is broken, run lune run tests/sim and lune run tests/play, and show me a table: verified, failed, not tested.
```

### Prompt 2: občutek lova

```text
Make the chase in roblox/igra feel scary-funny. Do not change the economy.

- The giant wakes with a clear beat: eyes open, it roars, the ground shakes, then it runs.
- Heavy footsteps that get louder as it gets closer.
- When it catches you: it swallows you, waits half a second, spits you to your pad. Under 2 seconds in total.
- When you make it home: the gate slams, the giant bumps into it, coins burst out.
- Nothing may block the view on a phone. Add a "reduced effects" setting.

Playtest five chases, tell me which moment feels weakest, then stop so I can try it.
```

### Prompt 3: videz

```text
Replace the simple parts in roblox/igra with final art. Keep the map layout and all sizes that affect gameplay. Style: chunky, bright, studded toy look, floating islands in a blue sky.

- 6 islands from Catalog.luau, each with its own color family and one landmark visible from spawn.
- The far islands must be readable from the start line.
- Show me 3 style options for ONE island and ONE giant first. Wait for my choice before making the rest.
- Giants: funny, sleepy, never bloody. Strong silhouettes, recognisable at 100 px. Bigger rarity = bigger shape and different silhouette, not only a new color.
- UI: rounded blocks, thick black outline, darker bottom lip, white bold text. Green = buy, red X = close. Large touch targets.
- Use StreamingEnabled and reuse meshes. Report frame rate on a low-end phone preset before and after.

Scan every inserted Creator Store asset for scripts and remove them before use.
```

### Prompt 4: razkritja in efekti

```text
Add reveals and feedback.

- Every tap responds in under 0.1 s with sound, button squash and a small effect.
- Reveal length by rarity: Common 0.3-0.6s, Uncommon 0.6-1s, Rare 1-1.5s, Epic 1.5-2.5s, Legendary 2.5-4s, Mythic 4-6s.
- Order: charge -> 0.1-0.25s of silence -> burst -> name, rarity and coins per second.
- Legendary and above: announcement for the whole server.
- Rarity must read through color, shape AND sound.
- Never fake a near miss. Tap skips the animation, never the reward.
- Settings: reduced effects, skip common reveals, music and sound volume.

Test with 6 players all revealing at once on a low-end phone preset.
```

### Prompt 5: razlogi za vrnitev

```text
Add retention systems to roblox/igra. The chest, the 15-minute Golden Storm, the index, offline earnings, rebirth and the friend bonus already exist. Add:

- Two more server events that rotate with Golden Storm: Giant Party (one huge giant that several players lead home together) and Low Gravity.
- An egg that hatches tomorrow, and 3 daily quests that take about 10 minutes in total.
- Each rebirth unlocks a new ability. The first one, a shield, exists.
- Decoy: a friend can distract your giant for 2 seconds and both get a bonus. The game must stay complete for solo players.
- A server-side event panel, restricted to my UserId, to start events.

Missing a day must never take anything away from the player.
```

### Prompt 6: trgovina

```text
Build the shop for roblox/igra.

Passes: x2 Cash 149, x2 Training 149, Auto Train 199, +4 Pen Slots 199, VIP 299.
Products: Starter Pack 49 (once, only after 10 minutes of play), cash packs 25/99/399, Trap The Giant That Got Away 15.

- Read prices at runtime with MarketplaceService. Never hard-code a price in the UI.
- Grant products only through ProcessReceipt, safe against duplicate receipts and server crashes.
- Offer an item when it is useful, for example extra slots when the pen is full. Maximum one offer per 10 minutes. No fake timers or fake discounts.
- No paid random items and no paid luck in version 1.
- Everything needed to finish the game must be reachable without paying.

Test every product, a failed purchase, and leaving during a purchase.
```

### Prompt 7: pregled pred objavo

```text
Act as a strict reviewer. Do not fix anything yet.

Check: exploitable remotes, data loss, duplicate rewards, receipt handling, memory growth over 30 minutes, low-end phone performance, text overflow, gamepad support, 6 simultaneous players, joining when all pens are taken.
Then play the first 10 minutes as a new player and log every reward, unlock and boring stretch with its timestamp.

Give me one table: verified (with evidence), failed, not tested. Then list the fixes by impact.
```

## 4. Prompt za tedensko posodobitev

```text
Here are this week's numbers: [play-through rate, first play bounce, D1, D7, session time, funnel, top 5 errors].

Find the single biggest leak in this order: first minute, D1, D7, monetization. Propose ONE change, say which number should move and by how much, and what result would prove you wrong.
Then plan this week's content drop using only existing systems: one new giant family, one event, one small quality of life fix.
```
