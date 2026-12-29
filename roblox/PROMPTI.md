# Prompti in skilli za izdelavo igre

Razlogi za odločitve so v [RESEARCH.md](RESEARCH.md). Prompti še niso preizkušeni v Roblox Studiu.

## 1. Kaj potrebuješ

Igra nastane v **Roblox Studiu na računalniku** (Windows ali Mac). Telefon in seja v oblaku zanj nista dovolj.

1. Namesti Roblox Studio in Claude Code (ali Claude Desktop).
2. V Studiu odpri **Assistant → … → Manage MCP Servers** in vklopi **Enable Studio as MCP server**.
3. Razširi **Quick connect** in vklopi Claude Code ali Claude Desktop. Nato Clauda znova zaženi.
4. V Claudu napiši: `List open Roblox Studio instances.` Če najde tvoj projekt, povezava deluje.

Povezani Claude lahko bere in spreminja vse projekte, ki jih lahko odpreš v Studiu, ne samo trenutno odprtega.

## 2. Skilli z GitHuba

| Paket | Vsebina | Mnenje |
|---|---|---|
| [RoDesignerAI/roblox-skills](https://github.com/RoDesignerAI/roblox-skills) | 27 skillov: potek izdelave, raziskava trga, videz s kockicami, efekti, objava | **Začni s tem.** Najbolj uporaben in posodobljen 29. 12. 2026. Mestoma oglašuje svoj plačljivi dodatek, ki ga ne potrebuješ |
| [nonlooped/roblox-suite](https://github.com/nonlooped/roblox-suite) | 17 skillov: shranjevanje, omrežje, nakupi, testi | Dober za kodo |
| [MSayib/roblox-dev-skill](https://github.com/MSayib/roblox-dev-skill) | En skill za strog Luau in varnost | Lažja možnost |
| [AshExplained/roblox-skills](https://github.com/AshExplained/roblox-skills) | 40 kratkih skillov | Bolj splošen, zadnjič posodobljen julija |

Namesti samo prvega. Če se pri kodi zatakne, dodaj drugega. Več paketov hkrati si lahko nasprotuje.

```bash
claude plugin marketplace add RoDesignerAI/roblox-skills
claude plugin install roblox-skills@roblox-skills
```

Vsi štirje imajo licenco MIT. Hitro iskanje po sumljivih ukazih ni našlo težav, celotne kode pa nisem pregledal.

**Previdno z modeli iz trgovine Creator Store:** lahko vsebujejo skrite skripte. Pred uporabo naj Claude v njih poišče vse skripte in jih odstrani.

## 3. Prompti po vrsti

Prompti so v angleščini, ker so v njej tudi vsi Robloxovi izrazi. Uporabi enega naenkrat. Naslednjega pošlji šele, ko prejšnji del deluje.

### Prompt 1: temelji

```text
We are building an original Roblox game, working title "Launch For Beasts".

PITCH: Launch yourself from a catapult, steer in the air, land on a beast and ride it home to your pen, where it earns coins every second.
CORE LOOP: train power -> launch -> steer -> land on a beast -> ride it home past the zone boss -> pen earns coins -> upgrade -> reach the next island.
AUDIENCE: all ages, phone first. Content must qualify for Minimal or Mild. No guns, no blood.
SERVER: 6 players, 6 pens, one lane of floating islands.

HARD RULES
- Server owns power, coins, rolls, inventory and purchases. The client only sends intent. Validate and rate-limit every remote.
- All balance numbers live in ModuleScripts under ReplicatedStorage/Config. No magic numbers in logic.
- Every animal, island, name, icon and UI element is original. Do not copy Snipe For Animals or any other game.
- Look up current APIs in the official docs before using them.
- Never say something works unless you ran a playtest and read the console.

First inspect the open place. Then write docs/brief.md and docs/plan.md with small tasks, each with a done-check. Do not build yet. Show me the plan.
```

### Prompt 2: občutek meta

```text
Build ONLY the launch feel, as a greybox with plain parts. No coins, no shop, no UI except the meter.

- Tap to start a power meter, tap again to launch. Green zone = PERFECT.
- The player's character flies in an arc for 3-4 seconds. Distance depends on power and meter accuracy.
- Light steering in the air: drag on phone, A/D on PC, thumbstick on gamepad. It must also work with no steering at all.
- Rings in the air give a small extra boost.
- Chase camera with a slight FOV kick at launch, then a short settle on landing.
- Land near a placeholder beast -> mount it -> ride home in 8-15 seconds.
- From landing back to the next possible launch: under 20 seconds in total.

Playtest on a phone preset and on PC. Report time from tap to landing, any console errors, and three things that feel weak. Then stop so I can try it.
```

### Prompt 3: denar, moč in ograda

```text
Add the economy on top of the approved launch.

- Training: pulling the catapult band adds power, with a visible +N popup on every pull.
- Pens: 8 slots at start. Beasts earn coins per second. The total is shown above each pen for everyone.
- 8 catapults, 2 islands, 12 beasts, 5 sizes, 4 mutations. One roll table drives the rolls, labels and effects.
- Offline earnings capped at 8 hours, with a "You earned ..." screen on return.
- Saving with session locking, retries and autosave. Test: play, leave, rejoin, compare all values.

Write a simulation script for three bots: active, casual (10 min/day) and idle. Targets:
- first upgrade before 0:25
- island 2 between 4 and 6 minutes
- the active bot never goes longer than 6 minutes without a purchase or unlock in the first hour
- the idle bot always earns less than the casual bot
Tune the config until all targets pass and show me the results table.
```

### Prompt 4: prva minuta

```text
Build the first-minute experience for a brand new save.

0-2s: spawn beside the catapult with one starter beast already earning in the pen.
3s: one big arrow and one word, "TAP!".
4-8s: first launch, guaranteed hit.
8-15s: ride home, coins burst out.
15-25s: the player has exactly enough for the first catapult. Arrow to the button.
25-45s: second launch goes visibly further.
45-60s: camera glances at the locked island 2 gate with a huge dragon silhouette behind it.
~3 min: one guaranteed Rare beast with a full reveal.

No popups, no daily reward, no sales offer in the first 3 minutes. Teach with arrows, not text. If a player is stuck for 8 seconds, show a hint.
Always show three goals: next 30 seconds, next 10 minutes, this week.
Log a funnel event for every step above with AnalyticsService.
Playtest with a fresh save and give me the real timestamp of each step.
```

### Prompt 5: videz

```text
Now replace the greybox with final art. Style: chunky, bright, studded toy look, floating islands in a blue sky.

- 6 islands, each with its own color family and one landmark visible from spawn: Meadow, Mushroom Forest, Ice Ridge, Volcano, Candy Land, Space.
- The far islands must be readable from the start line.
- Show me 3 style options for ONE island and ONE beast first. Wait for my choice before making the rest.
- Beasts: strong silhouettes, recognisable at 100 px. Bigger rarity = bigger shape and different silhouette, not only a new color.
- UI: rounded blocks, thick black outline, darker bottom lip, white bold text. Green = buy, red X = close. Large touch targets.
- Use StreamingEnabled and reuse meshes. Report frame rate on a low-end phone preset before and after.

Scan every inserted Creator Store asset for scripts and remove them before use.
```

### Prompt 6: razkritja in efekti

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

### Prompt 7: razlogi za vrnitev

```text
Add retention systems, all built on existing mechanics:

- Free chest every 5 minutes.
- A 3-minute server event every 15 minutes with a visible countdown: Golden Storm, Giant Beast, Low Gravity.
- An egg that hatches tomorrow, and 3 daily quests that take about 10 minutes in total.
- Index with rewards at 10, 20, 35 and 50 percent.
- Rebirth that unlocks a new ability each time, not only a multiplier.
- Friends: two players in one catapult fly further and both get a bonus. The game must stay complete for solo players.
- A server-side event panel, restricted to my UserId, to start events and spawn a special beast.

Missing a day must never take anything away from the player.
```

### Prompt 8: trgovina

```text
Build the shop.

Passes: x2 Coins 149, x2 Training 149, Auto Train 199, +4 Pen Slots 199, VIP 299.
Products: Starter Pack 49 (once, only after 10 minutes of play), coins 25/99/399, Recover Escaped Beast 15.

- Read prices at runtime with MarketplaceService. Never hard-code a price in the UI.
- Grant products only through ProcessReceipt, safe against duplicate receipts and server crashes.
- Offer an item when it is useful, for example extra slots when the pen is full. Maximum one offer per 10 minutes. No fake timers or fake discounts.
- No paid random items and no paid luck in version 1.
- Everything needed to finish the game must be reachable without paying.

Test every product, a failed purchase, and leaving during a purchase.
```

### Prompt 9: pregled pred objavo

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
Then plan this week's content drop using only existing systems: one new beast family, one event, one small quality of life fix.
```
