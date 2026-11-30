# Paladin Protection auras (ForeverAuras, Forever 1.60.1)

One group, **Paladin Protection**, built from `auras/paladin-protection/paladin-protection.lua`.
It is the protection paladin's version of the rogue HUD (`docs/auras/rogue-combat-v2-design.md`),
with the same skeleton: two slim gauges either side of the character, icon rows at their four
ends, the middle of the screen empty. Written for a level 24 character. Every display loads only
when its spell is known, so later abilities show up by themselves as they are trained.

What an aura may read in combat is in `docs/foreverauras.md`. To change this set, use the
`/aura-edit` skill. Built 2026-11-29 against ForeverAuras 1.4.13. Nobody has seen it in game yet,
so the check list at the bottom is still open.

## What a protection paladin watches

The Forever kit differs from Classic, so the set follows the Forever guides (Mobalytics, Subtle's
protection and leveling guides) and Wowhead's Forever spell data.

- **A seal is a 30 s buff.** Judgement does not consume it on Forever. Letting it drop costs threat
  and, with Seal of Fury, the absorb shield.
- **Judgement with Seal of Fury is the taunt**, on a 10 s cooldown and off the global cooldown.
- **Holy Strike** (10 s) and **Consecration** (8 s, from level 20) are the other two buttons pressed
  all fight. Consecration is the expensive one, and mana is thin at low level.
- **Righteous Fury** is a 30 minute buff that is easy to forget after a death.
- **Exorcism** only works on undead and demons. **Hammer of Wrath** (44) only under 20 % health.
- Divine Protection, Lay on Hands and Blessing of Protection are the whole defensive kit until
  Divine Shield at 34.

## Layout

Offsets are from screen centre, +x right, +y up. The character stands at about (0, -20). Move the
group in `/fa`, never the children.

```
 y
+90   ┌────────┐
      │ HAMMER │  (44)                       ┌──┐ Righteous Fury missing
      │of WRATH│                             └──┘
+40  ┌──────┐ ▮                            ▮ ┌────┐┌────┐┌────┐┌╌╌╌╌┐
     │Exorc.│ ▮                            ▮ │Judg││HStr││Cons││HShd│ (40)
     └──────┘ ▮                            ▮ └────┘└────┘└────┘└╌╌╌╌┘
              ▮        character           ▮
-20           ▮        kept clear          ▮
              ▮                            ▮
-81 ┌╌╌┐┌──┐┌──┐┌──┐▮                      ▮┌──┐┌╌╌┐┌╌╌┐
    │DS││BP││LH││DP│                        │HJ││  ││  │
    └╌╌┘└──┘└──┘└──┘                        └──┘└╌╌┘└╌╌┘
-110            843                        21.4
               mana                        seal

 x -260 -228 -196 -164 -134              +134 +165 +199 +233 +267
```

Dashed boxes are slots that stay empty at level 24.

| Zone | Where | Holds | Shown |
|---|---|---|---|
| Left gauge | x -134, y -95..+55 | Mana bar, number under it | In combat |
| Right gauge | x +134, y -95..+55 | Active seal, seconds under it | Whenever a seal is up; red slot in combat when none is |
| Strike now (left top) | (-166, +37), (-156, +90) | Exorcism, Hammer of Wrath | In combat, only while castable |
| Threat (right top) | y +40, x +165 then +34 each | Judgement, Holy Strike, Consecration, Holy Shield | In combat, always, with swipe |
| Survive (left bottom) | y -81, x -164 then -32 each | Divine Protection, Lay on Hands, Blessing of Protection, Divine Shield | In combat while ready |
| Control (right bottom) | y -81, x +164 then +32 each | Hammer of Justice | In combat, always, with swipe |
| Above the seal | (+134, +74) | Righteous Fury missing | In combat while missing |
| Kept empty | x -126..+111, and all below y -120 | Character, pack, damage numbers | Never drawn on |

Left is what keeps you standing (mana, bubbles). Right is what keeps the pack on you (seal, threat
buttons, the stun).

## Colour

Five colours, one meaning each. Everything else is a spell icon, a dark track or a number.

| Name | RGBA | Means |
|---|---|---|
| Lapis | 0.36, 0.62, 1.00 | Mana, and Consecration is affordable |
| Dusk | 0.50, 0.47, 0.62 | Mana, Consecration not affordable |
| Gilt | 0.98, 0.80, 0.34 | A holy buff of yours is running: seal fill, edge of a running bubble or Holy Shield |
| Bone | 0.94, 0.91, 0.82 | Every number |
| Alarm | 1.00, 0.26, 0.22 | Upkeep broken or about to break |

Alarm appears in five places: no seal in combat, seal under 5 s, no Righteous Fury in combat, mana
under 20 %, and a marching edge on Judgement when your target is not attacking you.

Icon tints multiply the icon art, as on the rogue set: short on mana (0.45, 0.55, 1), target out
of range (1, 0.35, 0.35). Grey means cooling down, or for the survival row, refused by the game
(Forbearance).

Type is Fira Sans Condensed Black with an outline, in Bone. Sizes 18 under the gauges and 13 on a
running icon. No labels anywhere.

## Displays

| Display | Trigger | Notes |
|---|---|---|
| PP Mana | `unit`/`Power` mana + Consecration's `insufficientResources` | Colour changes go through Conditions, so they work on secret mana |
| PP Seal | `secretAura`, every seal and rank, `showOnActive` | Under 5 s the seconds turn Alarm and an edge marches round the bar |
| PP Seal Missing, PP Seal Missing Icon | `secretAura`, `showOnMissing` | Pulsing red slot with the Seal of Fury icon under it |
| PP Righteous Fury Missing | `secretAura` 25780, `showOnMissing` | Pulsing icon with a red edge |
| PP Judgement | `Cooldown Progress (Spell)` 20271 `showAlways` + `unit`/`Threat Situation` on the target | Red marching edge when `aggro` is false |
| PP Holy Strike, PP Consecration, PP Holy Shield | `Cooldown Progress (Spell)`, `showAlways` | 679, 26573, 20925 |
| PP Holy Shield Active | `secretAura`, `showOnActive` | Gilt edge and seconds in the Holy Shield slot |
| PP Exorcism, PP Hammer of Wrath | `spell`/`Action Usable` | 879, 24275. Hammer of Wrath is 48 px with a Gilt marching edge |
| PP Divine Protection, PP Lay on Hands, PP Blessing of Protection, PP Divine Shield | `Cooldown Progress (Spell)` `showOnReady` + `unit`/`Health` | Alpha 0.35 at 50 % health or more. Grey when `spellUsable` is 0 |
| PP Divine Protection Active, PP Divine Shield Active | `secretAura`, `showOnActive` | Gilt edge and seconds |
| PP Hammer of Justice | `Cooldown Progress (Spell)` 853 `showAlways` | |

## Level roadmap

Spell ids and levels are from Wowhead's Forever data, read 2026-11-29.

| Level | Ability | Status |
|---|---|---|
| 24 | Judgement, Holy Strike, Consecration, Exorcism, seals, Righteous Fury, Divine Protection, Lay on Hands, Blessing of Protection, Hammer of Justice | Built, shown now |
| 30+ (talent) | Holy Shield 20925 | Built, appears when learned. Fourth threat slot |
| 34 | Divine Shield 642 | Built, appears when learned. Fourth survive slot |
| 44 | Hammer of Wrath 24275 | Built, appears when learned. Above Exorcism |
| talent | Swift Judgement 1310994 (id from ForeverAuras' rank table) | Not built: its cooldown is not known here. Fifth threat slot (+301, +40), `showAlways` |
| 20 | Voice of Truth 1310897 (6 s silence and interrupt immunity, 3 min) | Not built. Add to the control row if the dungeons call for it |
| 24 | Turn Undead 2878 | Not built. A cast-time fear is not a tank reflex |
| 46 | Blessing of Sacrifice 6940 | Not built. Third control slot (+228, -81) |
| talent | Redoubt, Reckoning | Not built. Passive procs with nothing to press |
| raid | Judgement debuffs on the target (Wisdom, Crusader, Light) | Not built. A `secretAura` on `target` with `debuffType = "HARMFUL"`, untested here |

## Left out on purpose

- **A health bar.** The player frame has one, and the survive row already brightens under half
  health.
- **Blessings and auras.** Long buffs that Pally Power tracks. Righteous Fury is the exception
  because losing it loses the pull.
- **A Consecration ground timer.** Its 8 s duration equals its 8 s cooldown, so the swipe says it.
- **Kick-style cast warnings.** Enemy cast info is secret.

## Install

1. `python tools/foreverauras/fa.py encode auras/paladin-protection/paladin-protection.lua -o auras/paladin-protection/paladin-protection.txt`
2. In game: `/fa`, Import, paste the whole string from `paladin-protection.txt`.
3. Importing again updates the group in place, because the uids are fixed.

After an edit made in the `/fa` window, `fa.py pull --group "Paladin Protection"` brings it back
into the source file.

## First in-game check

Note each result here with the date.

1. Import gives no error and 19 children under Paladin Protection.
2. Out of combat nothing shows except a running seal.
3. Pull a mob with no seal: red slot on the right, mana on the left, three threat buttons, Hammer
   of Justice, three faint survival icons.
4. Cast a seal: the Gilt bar replaces the red slot and drains over 30 s. Under 5 s the number turns
   red.
5. Drop Righteous Fury (right-click the buff) and enter combat: the icon above the seal pulses.
6. Target an undead: Exorcism appears at the left top. Target a beast: it does not.
7. Spend mana until Consecration is unaffordable: the bar turns Dusk. Under 20 % it turns red.
8. In a group, let someone pull off you: does the Judgement edge march red? If it never does,
   threat is secret in combat and the edge can be removed.
9. Under half health the survival icons go to full strength. After a bubble they turn grey
   (Forbearance) or vanish (cooldown).
10. `/fa`: copy the text of any warning triangle here.

## Risks, none checked in game

1. **Threat edge on Judgement.** FA's Threat Situation trigger returns nothing when threat values
   are secret. Then the edge stays off and nothing else breaks.
2. **Exorcism usability.** Assumes `C_Spell.IsSpellUsable` is false on a target that is neither
   undead nor demon. If it shows on every target, switch it to `showOnReady`.
3. **Seal buff ids.** Assumes a seal's buff carries the id of the spell cast, as in Classic. If the
   bar stays empty with a seal up, read the buff id with `/dump C_UnitAuras.GetPlayerAuraBySpellID`
   out of combat and add it to the three seal lists.
4. **`inverse` on running-buff icons.** ForeverAuras 1.4.13 changed its meaning for Aura (Modern)
   icons (migration 93). If a running bubble's swipe fills when it should drain, flip `inverse`.
5. **Mana number width.** A four-digit number at 18 pt is wider than the 14 px bar. Drop to 16 if
   it crowds the survive row.
6. **Position.** The same guess as the rogue set, from one 1080p screenshot. Large packs may want
   the two sides 20 px further out.
