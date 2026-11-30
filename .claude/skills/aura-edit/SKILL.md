---
name: aura-edit
description: Change or extend a ForeverAuras HUD that lives as a file under auras/ (Paladin Protection, Rogue Combat) and keep it readable in combat. Use for "add <ability> to my aura", "I learned <spell>, update the HUD", "move/resize/recolour this aura", "the bar does not show", "make an aura set for <class>". Covers the slot map, the colour rules, a recipe per kind of display, lint, the import string and the in-game check.
---

# Aura edit

A HUD here is one Lua file of literals, `auras/<set>/<set>.lua`, turned into an import string by
`tools/foreverauras/fa.py`. The page for a set is `docs/auras/<set>.md`. It holds the slot map, the
colour table, the level roadmap and the open in-game checks. Read that page and the source file
before changing anything. `docs/foreverauras.md` says what an aura can read in combat.

Sets: `paladin-protection` (group "Paladin Protection", prefix `PP`), `rogue-combat` (group "Rogue
Combat", prefix `RC`).

## Steps

1. Read `docs/auras/<set>.md` and `auras/<set>/<set>.lua`.
2. Decide which zone the ability belongs to and take the next free slot (below). If no zone fits,
   the answer is usually "do not add it". Say so and why.
3. Get the Forever spell id and the level. Never from Classic memory. Wowhead's Forever pages
   (`wowhead.com/forever/spell=<id>`) are readable in the in-app browser. Use the rank 1 id for
   `spellName` and `spellknown`. List every rank's id for a buff.
4. Copy the nearest display of the same recipe, then change `id`, `uid`, offsets, spell ids. Add
   the new `id` to `controlledChildren`.
5. `python tools/foreverauras/fa.py lint auras/<set>/<set>.lua` until it prints `0 error(s)`. Add
   `--compile` (needs Docker, see `tools/foreverauras/README.md`) only when a custom code string
   changed. When the installed addon's `internalVersion` moved, read the new migrations in
   `ForeverAuras\Modernize.lua` before raising the number in the file.
6. `python tools/foreverauras/fa.py encode auras/<set>/<set>.lua -o auras/<set>/<set>.txt`.
7. Update the page: the layout map, the displays table, the roadmap row, a dated line in the check
   list for what the player should look at.
8. Give the player the string. With the game running they import it with `/fa`, Import, paste.
   Never write SavedVariables while the game runs. Then ask what they saw and record it on the page.

## The layout rules

These are what keep the HUD quiet. Break one only when the player asks for it.

- **The middle stays empty.** Nothing between x -126 and +111, nothing below y -120. The character,
  the pack and the damage numbers live there.
- **One slot per ability.** Ready, running and cooling down are the same place. A running buff is a
  second display ("Active" twin) at the same offsets, listed after its base display so it draws on
  top.
- **A slot never moves.** New abilities take the next free slot outward. Never reorder a row to
  follow a rotation priority, because the eye has learned the old places.
- **No words.** Position and the spell's own icon identify a display. Numbers are seconds or the
  resource.
- **A colour has one meaning.** Use the set's table. A new meaning needs a new colour and a row in
  the table. A new display rarely needs either.
- **One thing moves at a time.** Marching edges and pulses are for "act now" states only. Before
  adding one, count the ones that can show together. More than two is a redesign.
- **Show a choice, hide a non-choice.** A long cooldown that is ticking is not drawn. A short one
  you plan around keeps its swipe.
- **Load by spell known**, and `use_combat = true` unless the display is a running buff.

## Slots of Paladin Protection

Group offsets, +x right, +y up. Sizes in px.

| Zone | Size | Slots, in order | Taken |
|---|---|---|---|
| Threat (right top, y +40) | 30 | x 165, 199, 233, 267, 301 | Judgement, Holy Strike, Consecration, Holy Shield |
| Control (right bottom, y -81) | 28 | x 164, 196, 228 | Hammer of Justice |
| Survive (left bottom, y -81) | 28 | x -164, -196, -228, -260, -292 | Divine Protection, Lay on Hands, Blessing of Protection, Divine Shield |
| Strike now (left top) | 36, 48 | (-166, +37), (-156, +90), then (-208, +37) | Exorcism, Hammer of Wrath |
| Upkeep alarms | 26 | (+134, -113) under the seal, (+134, +74) above it, (-134, +74) above mana | Seal missing, Righteous Fury missing |
| Inner right gauge | 10 x 26 pips | x +117, y -82, -51, -20, +11, +42 | Free. For a counted buff if its stacks turn out readable |

The rogue set's slots are in `docs/auras/rogue-combat-v2-design.md`.

## Recipes

Copy the named display and change the ids. Every display keeps `internalVersion`, a fixed unique
`uid` (11 characters, set prefix first), `parent`, `zoom = 0.3` and the 1 px black `subborder`.

| You are adding | Copy | Trigger | What to keep |
|---|---|---|---|
| A button pressed all fight (cooldown up to about 15 s) | `PP Holy Strike` | `Cooldown Progress (Spell)`, `showAlways` | The three conditions: grey on cooldown, blue short on mana, red out of range. Drop the range one for a spell with no target |
| A long cooldown that is a choice when ready | `PP Lay on Hands` | `showOnReady` + player `Health`, `disjunctive = "all"` | Alpha 0.35 above half health for defensives. Offensive ones drop trigger 2 and the alpha condition |
| A buff of yours with a duration | `PP Divine Protection Active` | `secretAura`, `showOnActive`, every rank in `auraspellids` | 2 px Gilt edge, `%p` at 13, no `use_combat` |
| A buff that must never be missing | `PP Righteous Fury Missing` | `secretAura`, `showOnMissing` | `alphaPulse`, in combat only, an upkeep alarm slot |
| A proc or a conditional spell (usable only sometimes) | `PP Exorcism` | `spell`/`Action Usable` | Shows only while castable. Give it the marching edge only if it is rare and urgent |
| A gauge colour state | `PP Mana` conditions | Condition on `percentpower`, `power` or another spell's `insufficientResources` | Later conditions win. Never compare a resource in custom code |
| A debuff of yours on the target | `PP Divine Protection Active`, with `unit = "target"`, `debuffType = "HARMFUL"` | `secretAura` | Untested here. Record the result on the page |

## What breaks, and what it looks like

- **A buff bar that works in town and dies in a fight** uses `aura2`. Combat buffs go through
  `secretAura`.
- **A display that never loads** has a wrong `spellknown` id. Check the id on Wowhead Forever.
- **A condition that changes the wrong part** names `sub.N` after the sub-region list changed.
  Recount N. The list is 1-based in file order.
- **A secret value in custom code** throws in combat. Custom code may read `C_Spell.IsSpellUsable`,
  `IsSpellInRange`, combo points and `GetTime()`. Guard anything else with `issecretvalue()`.
- **A duplicate group after import** means a `uid` changed. Uids are fixed for the life of a
  display.
- **Remaining time of a `secretAura`** can only drive a text colour or a glow, with `<` or `>=`.

## A new set for another class

Start from the skeleton both sets share: resource gauge at x -134, upkeep gauge at x +134, both
14 x 150 at y -20, four icon zones at their ends. Left holds what you spend and what saves you,
right holds what you keep up and what you press. Pick five colours with one meaning each and write
them at the top of the file and on the page. Write the page first (what the class watches, the
layout map, the roadmap), then the file.
