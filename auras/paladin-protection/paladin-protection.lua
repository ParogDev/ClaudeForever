-- Paladin Protection "Bulwark": ForeverAuras source (WoW Forever 1.60.1, ForeverAuras 1.4.13).
-- Build the import string: python tools/foreverauras/fa.py encode auras/paladin-protection/paladin-protection.lua
-- Page, slot map and level roadmap: docs/auras/paladin-protection.md. How to change it: /aura-edit.
-- Same skeleton as Rogue Combat v2: two slim gauges either side of the character, icon rows at
-- their four ends, the centre kept clear. Offsets are from the group's centre; move the group.
-- uids are fixed so a re-import updates the installed copy instead of duplicating it.
-- Every display loads only if its spell is known, so abilities appear as the character learns them.
--
-- Colours, one meaning each:
--   Lapis  0.36 0.62 1.00  mana, Consecration affordable
--   Dusk   0.50 0.47 0.62  mana, Consecration not affordable
--   Gilt   0.98 0.80 0.34  a holy buff of yours is running (seal, Holy Shield, a bubble)
--   Bone   0.94 0.91 0.82  every number
--   Alarm  1.00 0.26 0.22  upkeep broken or about to break: no seal, seal under 5 s, no Righteous
--                          Fury, mana under 20 %, target not on you
-- Icon tints (multiply the art): short on mana 0.45 0.55 1, out of range 1 0.35 0.35.
return {
  d = {
    id = "Paladin Protection",
    uid = "ppGroup0001",
    internalVersion = 93,
    regionType = "group",
    anchorPoint = "CENTER", selfPoint = "CENTER", anchorFrameType = "SCREEN",
    xOffset = 0, yOffset = 0,
    controlledChildren = {
      "PP Mana", "PP Exorcism", "PP Hammer of Wrath",
      "PP Seal", "PP Seal Missing", "PP Seal Missing Icon", "PP Righteous Fury Missing",
      "PP Judgement", "PP Holy Strike", "PP Consecration", "PP Holy Shield", "PP Holy Shield Active",
      "PP Divine Protection", "PP Lay on Hands", "PP Blessing of Protection", "PP Divine Shield",
      "PP Divine Protection Active", "PP Divine Shield Active",
      "PP Hammer of Justice",
    },
    triggers = { { trigger = { type = "custom", custom_type = "status", check = "event", events = "", custom = "function() return false end" }, untrigger = {} } },
    load = {},
    conditions = {},
    information = { url = "", desc = "Protection paladin, Bulwark: mana gauge left of the character, seal gauge right, threat buttons at the right top, strike-now procs at the left top, survival at the left bottom, control at the right bottom. Abilities appear as they are learned. Forever 1.60.1." },
  },
  c = {
    -- ============================================================ left gauge: mana (x -134)
    {
      id = "PP Mana", uid = "ppMana00001", parent = "Paladin Protection", internalVersion = 93,
      regionType = "aurabar", width = 14, height = 150, xOffset = -134, yOffset = -20,
      orientation = "VERTICAL", texture = "Clean", spark = false, icon = false,
      barColor = { 0.36, 0.62, 1, 1 }, backgroundColor = { 0, 0, 0, 0.62 },
      triggers = {
        activeTriggerMode = 1, disjunctive = "any",
        { trigger = { type = "unit", event = "Power", unit = "player", use_unit = true, use_powertype = true, powertype = 0 }, untrigger = {} },
        -- Consecration's "not enough mana" flag: the dearest rotational button, exact for its rank, never secret.
        { trigger = { type = "spell", event = "Cooldown Progress (Spell)", spellName = 26573, use_exact_spellName = false, genericShowOn = "showAlways", track = "auto" }, untrigger = {} },
      },
      load = { use_combat = true, use_spellknown = true, spellknown = 20271 },
      subRegions = {
        { type = "subforeground" }, { type = "subbackground" },
        { type = "subborder", border_visible = true, border_edge = "Square Full White", border_size = 1, border_offset = 1, border_color = { 0, 0, 0, 0.9 } },
        { type = "subtext", text_text = "%p", text_font = "Fira Sans Condensed Black", text_fontSize = 18, text_fontType = "OUTLINE", text_color = { 0.94, 0.91, 0.82, 1 }, text_visible = true, anchor_point = "BOTTOM", text_selfPoint = "AUTO", anchorYOffset = -4, text_justify = "CENTER" },
      },
      conditions = {
        -- Order matters: a later match overrides an earlier one.
        { check = { trigger = 2, variable = "insufficientResources", op = "==", value = 1 }, changes = { { property = "barColor", value = { 0.50, 0.47, 0.62, 1 } } } },
        -- Mana is secret in combat; a Power condition runs through a colour curve, so this still works.
        { check = { trigger = 1, variable = "percentpower", op = "<=", value = "20" }, changes = { { property = "barColor", value = { 1, 0.26, 0.22, 1 } } } },
      },
    },
    -- ============================================================ strike now: left top
    -- Shown only while the game says the spell can be cast (usability is never secret).
    {
      id = "PP Exorcism", uid = "ppExorcis01", parent = "Paladin Protection", internalVersion = 93,
      -- Usable only on an undead or demon target, so it is absent on everything else.
      regionType = "icon", width = 36, height = 36, xOffset = -166, yOffset = 37,
      iconSource = -1, zoom = 0.3, cooldown = true, cooldownTextDisabled = true,
      triggers = { activeTriggerMode = 1, disjunctive = "any",
        { trigger = { type = "spell", event = "Action Usable", spellName = 879, use_exact_spellName = false }, untrigger = {} } },
      load = { use_combat = true, use_spellknown = true, spellknown = 879 },
      animation = {
        start = { type = "preset", preset = "fade", duration_type = "seconds" },
        main = { type = "none", duration_type = "seconds" },
        finish = { type = "none", duration_type = "seconds" },
      },
      subRegions = { { type = "subborder", border_visible = true, border_edge = "Square Full White", border_size = 1, border_offset = 1, border_color = { 0, 0, 0, 0.9 } } },
      conditions = {},
    },
    {
      id = "PP Hammer of Wrath", uid = "ppHamWrath1", parent = "Paladin Protection", internalVersion = 93,
      -- Level 44. Usable only on a target under 20 % health: the execute window. The largest thing
      -- in the HUD and the only proc with a marching edge.
      regionType = "icon", width = 48, height = 48, xOffset = -156, yOffset = 90,
      iconSource = -1, zoom = 0.3, cooldown = true, cooldownTextDisabled = true,
      triggers = { activeTriggerMode = 1, disjunctive = "any",
        { trigger = { type = "spell", event = "Action Usable", spellName = 24275, use_exact_spellName = false }, untrigger = {} } },
      load = { use_combat = true, use_spellknown = true, spellknown = 24275 },
      animation = {
        start = { type = "preset", preset = "shrink", duration_type = "seconds" },
        main = { type = "none", duration_type = "seconds" },
        finish = { type = "preset", preset = "fade", duration_type = "seconds" },
      },
      subRegions = {
        { type = "subglow", glow = true, glowType = "Pixel", useGlowColor = true, glowColor = { 0.98, 0.80, 0.34, 1 }, glowLines = 8, glowLength = 10, glowThickness = 2, glowFrequency = 0.25 },
        { type = "subborder", border_visible = true, border_edge = "Square Full White", border_size = 1, border_offset = 1, border_color = { 0, 0, 0, 0.9 } },
      },
      conditions = {},
    },
    -- ============================================================ right gauge: the active seal (x +134)
    -- One bar for whichever seal is up. Judgement does not consume the seal on Forever, so a seal
    -- is a 30 s buff to keep rolling.
    {
      id = "PP Seal", uid = "ppSeal00001", parent = "Paladin Protection", internalVersion = 93,
      regionType = "aurabar", width = 14, height = 150, xOffset = 134, yOffset = -20,
      orientation = "VERTICAL", texture = "Clean", spark = false, icon = false,
      barColor = { 0.98, 0.80, 0.34, 1 }, backgroundColor = { 0, 0, 0, 0.62 },
      triggers = { activeTriggerMode = 1, disjunctive = "any",
        -- Fury, Righteousness, the Crusader, Justice, Light, Wisdom, Command: every rank.
        { trigger = { type = "secretAura", unit = "player", debuffType = "HELPFUL", secretUseSpellIDs = true, auraspellids = {
          "1311649", "1311656", "20163", "20419", "20421", "20422", "20423",
          "20154", "21084", "20287", "20288", "20289", "20290", "20291", "20292", "20293",
          "21082", "20162", "20305", "20306", "20307", "20308",
          "20164", "20165", "20347", "20348", "20349", "20166", "20356", "20357",
          "20375", "20915", "20918", "20919", "20920",
        }, secretShowOn = "showOnActive" }, untrigger = {} } },
      load = { use_spellknown = true, spellknown = 20271 },
      subRegions = {
        { type = "subforeground" }, { type = "subbackground" },
        { type = "subborder", border_visible = true, border_edge = "Square Full White", border_size = 1, border_offset = 1, border_color = { 0, 0, 0, 0.9 } },
        -- sub.4 and sub.5 are named by the condition below: recount if this list changes.
        { type = "subtext", text_text = "%p", text_font = "Fira Sans Condensed Black", text_fontSize = 18, text_fontType = "OUTLINE", text_color = { 0.94, 0.91, 0.82, 1 }, text_visible = true, anchor_point = "BOTTOM", text_selfPoint = "AUTO", anchorYOffset = -4, text_justify = "CENTER" },
        { type = "subglow", glow = false, glowType = "Pixel", useGlowColor = true, glowColor = { 1, 0.26, 0.22, 1 }, glowLines = 6, glowLength = 8, glowThickness = 2, glowFrequency = 0.25, anchor_area = "bar" },
      },
      conditions = {
        -- Remaining time is secret in combat; FA lets it drive only a duration text colour or a glow.
        { check = { trigger = 1, variable = "faAuraRemaining", op = "<", value = 5 }, changes = { { property = "sub.4.text_color", value = { 1, 0.26, 0.22, 1 } }, { property = "sub.5.glow", value = true } } },
      },
    },
    {
      id = "PP Seal Missing", uid = "ppSealMiss1", parent = "Paladin Protection", internalVersion = 93,
      regionType = "aurabar", width = 14, height = 150, xOffset = 134, yOffset = -20,
      orientation = "VERTICAL", texture = "Clean", spark = false, icon = false,
      barColor = { 1, 0.26, 0.22, 0 }, backgroundColor = { 1, 0.26, 0.22, 0.55 },
      triggers = { activeTriggerMode = 1, disjunctive = "any",
        { trigger = { type = "secretAura", unit = "player", debuffType = "HELPFUL", secretUseSpellIDs = true, auraspellids = {
          "1311649", "1311656", "20163", "20419", "20421", "20422", "20423",
          "20154", "21084", "20287", "20288", "20289", "20290", "20291", "20292", "20293",
          "21082", "20162", "20305", "20306", "20307", "20308",
          "20164", "20165", "20347", "20348", "20349", "20166", "20356", "20357",
          "20375", "20915", "20918", "20919", "20920",
        }, secretShowOn = "showOnMissing" }, untrigger = {} } },
      load = { use_combat = true, use_spellknown = true, spellknown = 20271 },
      animation = {
        start = { type = "none", duration_type = "seconds" },
        main = { type = "preset", preset = "alphaPulse", duration_type = "seconds" },
        finish = { type = "none", duration_type = "seconds" },
      },
      subRegions = {
        { type = "subforeground" }, { type = "subbackground" },
        { type = "subborder", border_visible = true, border_edge = "Square Full White", border_size = 1, border_offset = 1, border_color = { 0, 0, 0, 0.9 } },
      },
      conditions = {},
    },
    {
      id = "PP Seal Missing Icon", uid = "ppSealMisI1", parent = "Paladin Protection", internalVersion = 93,
      -- Where the seconds would be. Seal of Fury first in the list, so its icon is the sample drawn.
      regionType = "icon", width = 26, height = 26, xOffset = 134, yOffset = -113,
      iconSource = -1, zoom = 0.3, cooldown = false,
      triggers = { activeTriggerMode = 1, disjunctive = "any",
        { trigger = { type = "secretAura", unit = "player", debuffType = "HELPFUL", secretUseSpellIDs = true, auraspellids = {
          "1311649", "1311656", "20163", "20419", "20421", "20422", "20423",
          "20154", "21084", "20287", "20288", "20289", "20290", "20291", "20292", "20293",
          "21082", "20162", "20305", "20306", "20307", "20308",
          "20164", "20165", "20347", "20348", "20349", "20166", "20356", "20357",
          "20375", "20915", "20918", "20919", "20920",
        }, secretShowOn = "showOnMissing" }, untrigger = {} } },
      load = { use_combat = true, use_spellknown = true, spellknown = 20271 },
      animation = {
        start = { type = "none", duration_type = "seconds" },
        main = { type = "preset", preset = "alphaPulse", duration_type = "seconds" },
        finish = { type = "none", duration_type = "seconds" },
      },
      subRegions = { { type = "subborder", border_visible = true, border_edge = "Square Full White", border_size = 1, border_offset = 1, border_color = { 0, 0, 0, 0.9 } } },
      conditions = {},
    },
    {
      id = "PP Righteous Fury Missing", uid = "ppRFMissng1", parent = "Paladin Protection", internalVersion = 93,
      -- Above the seal gauge, in combat only: a tank without Righteous Fury loses the pack.
      regionType = "icon", width = 26, height = 26, xOffset = 134, yOffset = 74,
      iconSource = -1, zoom = 0.3, cooldown = false,
      triggers = { activeTriggerMode = 1, disjunctive = "any",
        { trigger = { type = "secretAura", unit = "player", debuffType = "HELPFUL", secretUseSpellIDs = true, auraspellids = { "25780" }, secretShowOn = "showOnMissing" }, untrigger = {} } },
      load = { use_combat = true, use_spellknown = true, spellknown = 25780 },
      animation = {
        start = { type = "none", duration_type = "seconds" },
        main = { type = "preset", preset = "alphaPulse", duration_type = "seconds" },
        finish = { type = "none", duration_type = "seconds" },
      },
      subRegions = { { type = "subborder", border_visible = true, border_edge = "Square Full White", border_size = 2, border_offset = 1, border_color = { 1, 0.26, 0.22, 1 } } },
      conditions = {},
    },
    -- ============================================================ threat: right top (y +40)
    -- The buttons pressed all fight long, always shown with their swipe. Grey = cooling down,
    -- blue = not enough mana, red = target out of range. New ones are added outward (x +34 each).
    {
      id = "PP Judgement", uid = "ppJudgemnt1", parent = "Paladin Protection", internalVersion = 93,
      regionType = "icon", width = 30, height = 30, xOffset = 165, yOffset = 40,
      iconSource = -1, zoom = 0.3, cooldown = true, cooldownSwipe = true, cooldownTextDisabled = true,
      triggers = { activeTriggerMode = 1, disjunctive = "any",
        { trigger = { type = "spell", event = "Cooldown Progress (Spell)", spellName = 20271, use_exact_spellName = false, genericShowOn = "showAlways", track = "auto" }, untrigger = {} },
        -- Judgement of Fury is the taunt. This trigger has a state only while you are on the
        -- target's threat table; if threat is secret it has none and the edge never lights.
        { trigger = { type = "unit", event = "Threat Situation", unit = "target", use_unit = true }, untrigger = {} } },
      load = { use_combat = true, use_spellknown = true, spellknown = 20271 },
      subRegions = {
        { type = "subborder", border_visible = true, border_edge = "Square Full White", border_size = 1, border_offset = 1, border_color = { 0, 0, 0, 0.9 } },
        -- sub.2 is named by the last condition below: recount if this list changes.
        { type = "subglow", glow = false, glowType = "Pixel", useGlowColor = true, glowColor = { 1, 0.26, 0.22, 1 }, glowLines = 8, glowLength = 8, glowThickness = 2, glowFrequency = 0.25 },
      },
      conditions = {
        { check = { trigger = 1, variable = "onCooldown", op = "==", value = 1 }, changes = { { property = "desaturate", value = true } } },
        { check = { trigger = 1, variable = "insufficientResources", op = "==", value = 1 }, changes = { { property = "color", value = { 0.45, 0.55, 1, 1 } } } },
        { check = { trigger = 1, variable = "spellInRange", op = "==", value = 0 }, changes = { { property = "color", value = { 1, 0.35, 0.35, 1 } } } },
        { check = { trigger = 2, variable = "aggro", op = "==", value = 0 }, changes = { { property = "sub.2.glow", value = true } } },
      },
    },
    {
      id = "PP Holy Strike", uid = "ppHolyStrk1", parent = "Paladin Protection", internalVersion = 93,
      regionType = "icon", width = 30, height = 30, xOffset = 199, yOffset = 40,
      iconSource = -1, zoom = 0.3, cooldown = true, cooldownSwipe = true, cooldownTextDisabled = true,
      triggers = { activeTriggerMode = 1, disjunctive = "any",
        { trigger = { type = "spell", event = "Cooldown Progress (Spell)", spellName = 679, use_exact_spellName = false, genericShowOn = "showAlways", track = "auto" }, untrigger = {} } },
      load = { use_combat = true, use_spellknown = true, spellknown = 679 },
      subRegions = { { type = "subborder", border_visible = true, border_edge = "Square Full White", border_size = 1, border_offset = 1, border_color = { 0, 0, 0, 0.9 } } },
      conditions = {
        { check = { trigger = 1, variable = "onCooldown", op = "==", value = 1 }, changes = { { property = "desaturate", value = true } } },
        { check = { trigger = 1, variable = "insufficientResources", op = "==", value = 1 }, changes = { { property = "color", value = { 0.45, 0.55, 1, 1 } } } },
        { check = { trigger = 1, variable = "spellInRange", op = "==", value = 0 }, changes = { { property = "color", value = { 1, 0.35, 0.35, 1 } } } },
      },
    },
    {
      id = "PP Consecration", uid = "ppConsecra1", parent = "Paladin Protection", internalVersion = 93,
      -- Level 20. No range tint: it is cast on the ground under you.
      regionType = "icon", width = 30, height = 30, xOffset = 233, yOffset = 40,
      iconSource = -1, zoom = 0.3, cooldown = true, cooldownSwipe = true, cooldownTextDisabled = true,
      triggers = { activeTriggerMode = 1, disjunctive = "any",
        { trigger = { type = "spell", event = "Cooldown Progress (Spell)", spellName = 26573, use_exact_spellName = false, genericShowOn = "showAlways", track = "auto" }, untrigger = {} } },
      load = { use_combat = true, use_spellknown = true, spellknown = 26573 },
      subRegions = { { type = "subborder", border_visible = true, border_edge = "Square Full White", border_size = 1, border_offset = 1, border_color = { 0, 0, 0, 0.9 } } },
      conditions = {
        { check = { trigger = 1, variable = "onCooldown", op = "==", value = 1 }, changes = { { property = "desaturate", value = true } } },
        { check = { trigger = 1, variable = "insufficientResources", op = "==", value = 1 }, changes = { { property = "color", value = { 0.45, 0.55, 1, 1 } } } },
      },
    },
    {
      id = "PP Holy Shield", uid = "ppHolyShld1", parent = "Paladin Protection", internalVersion = 93,
      -- Protection talent (level 30+, the guide takes it at the level-40 respec).
      regionType = "icon", width = 30, height = 30, xOffset = 267, yOffset = 40,
      iconSource = -1, zoom = 0.3, cooldown = true, cooldownSwipe = true, cooldownTextDisabled = true,
      triggers = { activeTriggerMode = 1, disjunctive = "any",
        { trigger = { type = "spell", event = "Cooldown Progress (Spell)", spellName = 20925, use_exact_spellName = false, genericShowOn = "showAlways", track = "auto" }, untrigger = {} } },
      load = { use_combat = true, use_spellknown = true, spellknown = 20925 },
      subRegions = { { type = "subborder", border_visible = true, border_edge = "Square Full White", border_size = 1, border_offset = 1, border_color = { 0, 0, 0, 0.9 } } },
      conditions = {
        { check = { trigger = 1, variable = "onCooldown", op = "==", value = 1 }, changes = { { property = "desaturate", value = true } } },
        { check = { trigger = 1, variable = "insufficientResources", op = "==", value = 1 }, changes = { { property = "color", value = { 0.45, 0.55, 1, 1 } } } },
      },
    },
    {
      id = "PP Holy Shield Active", uid = "ppHolyShAc1", parent = "Paladin Protection", internalVersion = 93,
      -- Running twin in the same slot: gilt edge and seconds while the block buff is up.
      regionType = "icon", width = 30, height = 30, xOffset = 267, yOffset = 40,
      iconSource = -1, zoom = 0.3, cooldown = true, cooldownSwipe = true, inverse = true, cooldownTextDisabled = true,
      triggers = { activeTriggerMode = 1, disjunctive = "any",
        { trigger = { type = "secretAura", unit = "player", debuffType = "HELPFUL", secretUseSpellIDs = true, auraspellids = { "20925", "20927", "20928", "1239570" }, secretShowOn = "showOnActive" }, untrigger = {} } },
      load = { use_spellknown = true, spellknown = 20925 },
      subRegions = {
        { type = "subborder", border_visible = true, border_edge = "Square Full White", border_size = 2, border_offset = 1, border_color = { 0.98, 0.80, 0.34, 1 } },
        { type = "subtext", text_text = "%p", text_font = "Fira Sans Condensed Black", text_fontSize = 13, text_fontType = "OUTLINE", text_color = { 0.94, 0.91, 0.82, 1 }, text_visible = true, anchor_point = "CENTER", text_justify = "CENTER" },
      },
      conditions = {},
    },
    -- ============================================================ survive: left bottom (y -81)
    -- Shown in combat while ready. Faint above half health, full under it (a Health condition may
    -- change alpha in combat). Grey = ready but refused by the game (Forbearance).
    {
      id = "PP Divine Protection", uid = "ppDivProt01", parent = "Paladin Protection", internalVersion = 93,
      regionType = "icon", width = 28, height = 28, xOffset = -164, yOffset = -81,
      iconSource = -1, zoom = 0.3, cooldown = true, cooldownTextDisabled = true,
      triggers = { activeTriggerMode = 1, disjunctive = "all",
        { trigger = { type = "spell", event = "Cooldown Progress (Spell)", spellName = 498, use_exact_spellName = false, genericShowOn = "showOnReady", track = "auto" }, untrigger = {} },
        { trigger = { type = "unit", event = "Health", unit = "player", use_unit = true }, untrigger = {} } },
      load = { use_combat = true, use_spellknown = true, spellknown = 498 },
      subRegions = { { type = "subborder", border_visible = true, border_edge = "Square Full White", border_size = 1, border_offset = 1, border_color = { 0, 0, 0, 0.9 } } },
      conditions = {
        { check = { trigger = 2, variable = "percenthealth", op = ">=", value = "50" }, changes = { { property = "alpha", value = 0.35 } } },
        { check = { trigger = 1, variable = "spellUsable", op = "==", value = 0 }, changes = { { property = "desaturate", value = true } } },
      },
    },
    {
      id = "PP Lay on Hands", uid = "ppLayHands1", parent = "Paladin Protection", internalVersion = 93,
      regionType = "icon", width = 28, height = 28, xOffset = -196, yOffset = -81,
      iconSource = -1, zoom = 0.3, cooldown = true, cooldownTextDisabled = true,
      triggers = { activeTriggerMode = 1, disjunctive = "all",
        { trigger = { type = "spell", event = "Cooldown Progress (Spell)", spellName = 633, use_exact_spellName = false, genericShowOn = "showOnReady", track = "auto" }, untrigger = {} },
        { trigger = { type = "unit", event = "Health", unit = "player", use_unit = true }, untrigger = {} } },
      load = { use_combat = true, use_spellknown = true, spellknown = 633 },
      subRegions = { { type = "subborder", border_visible = true, border_edge = "Square Full White", border_size = 1, border_offset = 1, border_color = { 0, 0, 0, 0.9 } } },
      conditions = {
        { check = { trigger = 2, variable = "percenthealth", op = ">=", value = "50" }, changes = { { property = "alpha", value = 0.35 } } },
        { check = { trigger = 1, variable = "spellUsable", op = "==", value = 0 }, changes = { { property = "desaturate", value = true } } },
      },
    },
    {
      id = "PP Blessing of Protection", uid = "ppBlessPro1", parent = "Paladin Protection", internalVersion = 93,
      regionType = "icon", width = 28, height = 28, xOffset = -228, yOffset = -81,
      iconSource = -1, zoom = 0.3, cooldown = true, cooldownTextDisabled = true,
      triggers = { activeTriggerMode = 1, disjunctive = "all",
        { trigger = { type = "spell", event = "Cooldown Progress (Spell)", spellName = 1022, use_exact_spellName = false, genericShowOn = "showOnReady", track = "auto" }, untrigger = {} },
        { trigger = { type = "unit", event = "Health", unit = "player", use_unit = true }, untrigger = {} } },
      load = { use_combat = true, use_spellknown = true, spellknown = 1022 },
      subRegions = { { type = "subborder", border_visible = true, border_edge = "Square Full White", border_size = 1, border_offset = 1, border_color = { 0, 0, 0, 0.9 } } },
      conditions = {
        { check = { trigger = 2, variable = "percenthealth", op = ">=", value = "50" }, changes = { { property = "alpha", value = 0.35 } } },
        { check = { trigger = 1, variable = "spellUsable", op = "==", value = 0 }, changes = { { property = "desaturate", value = true } } },
      },
    },
    {
      id = "PP Divine Shield", uid = "ppDivShld01", parent = "Paladin Protection", internalVersion = 93,
      -- Level 34.
      regionType = "icon", width = 28, height = 28, xOffset = -260, yOffset = -81,
      iconSource = -1, zoom = 0.3, cooldown = true, cooldownTextDisabled = true,
      triggers = { activeTriggerMode = 1, disjunctive = "all",
        { trigger = { type = "spell", event = "Cooldown Progress (Spell)", spellName = 642, use_exact_spellName = false, genericShowOn = "showOnReady", track = "auto" }, untrigger = {} },
        { trigger = { type = "unit", event = "Health", unit = "player", use_unit = true }, untrigger = {} } },
      load = { use_combat = true, use_spellknown = true, spellknown = 642 },
      subRegions = { { type = "subborder", border_visible = true, border_edge = "Square Full White", border_size = 1, border_offset = 1, border_color = { 0, 0, 0, 0.9 } } },
      conditions = {
        { check = { trigger = 2, variable = "percenthealth", op = ">=", value = "50" }, changes = { { property = "alpha", value = 0.35 } } },
        { check = { trigger = 1, variable = "spellUsable", op = "==", value = 0 }, changes = { { property = "desaturate", value = true } } },
      },
    },
    {
      id = "PP Divine Protection Active", uid = "ppDivPrAc01", parent = "Paladin Protection", internalVersion = 93,
      regionType = "icon", width = 28, height = 28, xOffset = -164, yOffset = -81,
      iconSource = -1, zoom = 0.3, cooldown = true, cooldownSwipe = true, inverse = true, cooldownTextDisabled = true,
      triggers = { activeTriggerMode = 1, disjunctive = "any",
        { trigger = { type = "secretAura", unit = "player", debuffType = "HELPFUL", secretUseSpellIDs = true, auraspellids = { "498", "5573" }, secretShowOn = "showOnActive" }, untrigger = {} } },
      load = { use_spellknown = true, spellknown = 498 },
      subRegions = {
        { type = "subborder", border_visible = true, border_edge = "Square Full White", border_size = 2, border_offset = 1, border_color = { 0.98, 0.80, 0.34, 1 } },
        { type = "subtext", text_text = "%p", text_font = "Fira Sans Condensed Black", text_fontSize = 13, text_fontType = "OUTLINE", text_color = { 0.94, 0.91, 0.82, 1 }, text_visible = true, anchor_point = "CENTER", text_justify = "CENTER" },
      },
      conditions = {},
    },
    {
      id = "PP Divine Shield Active", uid = "ppDivShAc01", parent = "Paladin Protection", internalVersion = 93,
      regionType = "icon", width = 28, height = 28, xOffset = -260, yOffset = -81,
      iconSource = -1, zoom = 0.3, cooldown = true, cooldownSwipe = true, inverse = true, cooldownTextDisabled = true,
      triggers = { activeTriggerMode = 1, disjunctive = "any",
        { trigger = { type = "secretAura", unit = "player", debuffType = "HELPFUL", secretUseSpellIDs = true, auraspellids = { "642", "1020" }, secretShowOn = "showOnActive" }, untrigger = {} } },
      load = { use_spellknown = true, spellknown = 642 },
      subRegions = {
        { type = "subborder", border_visible = true, border_edge = "Square Full White", border_size = 2, border_offset = 1, border_color = { 0.98, 0.80, 0.34, 1 } },
        { type = "subtext", text_text = "%p", text_font = "Fira Sans Condensed Black", text_fontSize = 13, text_fontType = "OUTLINE", text_color = { 0.94, 0.91, 0.82, 1 }, text_visible = true, anchor_point = "CENTER", text_justify = "CENTER" },
      },
      conditions = {},
    },
    -- ============================================================ control: right bottom (y -81)
    -- Always shown in combat: a stun you plan around. Next slots: x 196, 228.
    {
      id = "PP Hammer of Justice", uid = "ppHamJust01", parent = "Paladin Protection", internalVersion = 93,
      regionType = "icon", width = 28, height = 28, xOffset = 164, yOffset = -81,
      iconSource = -1, zoom = 0.3, cooldown = true, cooldownSwipe = true, cooldownTextDisabled = true,
      triggers = { activeTriggerMode = 1, disjunctive = "any",
        { trigger = { type = "spell", event = "Cooldown Progress (Spell)", spellName = 853, use_exact_spellName = false, genericShowOn = "showAlways", track = "auto" }, untrigger = {} } },
      load = { use_combat = true, use_spellknown = true, spellknown = 853 },
      subRegions = { { type = "subborder", border_visible = true, border_edge = "Square Full White", border_size = 1, border_offset = 1, border_color = { 0, 0, 0, 0.9 } } },
      conditions = {
        { check = { trigger = 1, variable = "onCooldown", op = "==", value = 1 }, changes = { { property = "desaturate", value = true } } },
        { check = { trigger = 1, variable = "insufficientResources", op = "==", value = 1 }, changes = { { property = "color", value = { 0.45, 0.55, 1, 1 } } } },
        { check = { trigger = 1, variable = "spellInRange", op = "==", value = 0 }, changes = { { property = "color", value = { 1, 0.35, 0.35, 1 } } } },
      },
    },
  },
}
