# CodeBlade Accessories

Fan-made / DIY accessory resources for the tabletop miniatures game **CodeBlade**
(<https://codebladegame.com/>). This repository produces two kinds of physical
assets:

1. **3D-printable tokens** — STL files for the in-game tokens (primarily Honour,
   plus objective/status markers).
2. **Printable unit cards** — one card per playable character/unit, showing its
   stats, weapons, gear, and abilities for quick table reference.

> This is an unofficial accessory project. CodeBlade is miniature-agnostic by
> design, so these accessories are meant to complement any models the player
> already owns or has 3D printed.

## About the game (context for asset design)

CodeBlade is a cyberpunk skirmish/brawler wargame:

- **Footprint:** compact 2'×2' battlefield, ~5 models per side, games last ~3 turns.
- **Turn structure:** each turn a player performs two actions (move, stealth,
  use a gadget, kinetic attack, hack, etc.).
- **Three ability themes** that drive asymmetric matchups:
  - **Kinetic** — physical combat.
  - **Hacking** — objective manipulation.
  - **Stealth** — positioning and line-of-sight play.
- **Honour** is the core resource *and* victory metric. It is spent to boost
  actions/attacks, wagered for advantage, and can be stolen/destroyed by
  opponents. Win conditions: reach **20 Honour** first, force the opponent to
  **honour-out** (drop to 0), or complete objectives.
- **CodeBlades** — injectable shards of emergency code granting a powerful
  **once-per-game** ability with significant in-play consequences.
- **Dynamic objectives** shift each round based on AI-determined tasks.

### Factions (7)

| Faction | Playstyle |
|---|---|
| Iron Samurai | Aggressive combat; long-range guns, armor, drones, blades, medics |
| Neon Underground | Hacker-focused; manipulates objectives |
| Slummers | Stealth/theft; avoid detection, steal resources |
| Compliance Officers | Heavy defense; deny actions, dishonor enemies |
| ONI (Official News Inc.) | Resource destruction; debuff, destroy Honour |
| The Syndicate | Stealth control; line-of-sight asymmetry, gambling mechanics |
| Freelancers | Cheap support units (medics, hackers, muscle) |

## Asset types & conventions

### Tokens (STL)
- **Honour tokens** are the priority — they are handled constantly, in
  quantity (counts up to 20+ per player), and may be denominated (e.g. 1 / 5
  values) to reduce piece count.
- **Status/condition tokens** referenced by the character data (see
  `data/CodeBlade Characters.csv`): **FLOW**, **HONOURED**, **DISHONOURED**,
  **STUN**, **DOWNED**, **SPOTTED**, **HIDDEN**, **IN CYBERSPACE**,
  **DISCONNECTED**, **DEPLETED**, **POWERED UP**. Also AR Shield / HIDDEN
  bubble markers.
- Other markers to consider: objective markers, activation/action markers,
  faction ID markers.
- Design goals: legible at a glance, stackable/poker-chip-friendly, fast to
  print without supports where possible, distinguishable by shape *and* color
  (don't rely on color alone).
- Suggested unit: millimeters. Keep token diameters comfortable for handling
  (~20–30mm) and tabletop footprint small (2'×2' board is crowded).

### Unit cards
- One card per character/unit; group by faction. 38 characters across 7
  factions, sourced from `data/CodeBlade Characters.csv` (see Data model below).
- A card contains: character name, faction, Personal Honour (PH), the statline
  (Move / Kinetic / Stealth / Hacking), up to 3 equipment profiles, and up to 4
  abilities (the last of which is the CodeBlade `CB` once-per-game ability).
- This deck was previously generated with **Inkscape** using the CSV as a data
  source (data merge). The CSV column layout reflects that workflow.
- Standard print sizes to target: poker (2.5"×3.5") and/or tarot
  (2.75"×4.75"). Decide one canonical size before generating the deck.

## Suggested repository layout

```
/stl/            generated/exportable STL token files
/stl/src/        token source models (OpenSCAD/Blender/CAD source)
/cards/          generated printable card files (PDF/PNG/SVG)
/cards/src/      card templates + per-unit data
/data/           structured unit/faction/token data (e.g. YAML/JSON/CSV)
/assets/         shared fonts, icons, faction logos
```

(Adjust as the toolchain is chosen — directories are created on demand.)

## Data model

Source of truth for cards: `data/CodeBlade Characters.csv` — one row per
character (38 rows). Columns:

| Column | Meaning |
|---|---|
| `file_name` | kebab-case id / slug (faction-prefixed: `is-`, `nu-`, `sl-`, `co-`, `on-`, `sy-`, `fr-`) |
| `faction` | one of the 7 factions |
| `character` | display name |
| `personal_honour` | PH stat (0–3) |
| `move`, `kinetic`, `stealth`, `hacking` | the four statline values |
| `equipment_1..3` + `eq_*_1..3` | up to 3 equipment profiles |
| `ability_1..4` + `ab_*_1..4` | up to 4 abilities (last is the `CB` CodeBlade) |

Each equipment/ability block is `name / type / domain / range / diff / effect`:

- **type** (`*_type_*`): `Opp.` Opposed · `React` Reaction · `Chal.` Challenge ·
  `Auto` Automatic · `CB` CodeBlade (once-per-game)
- **domain** (`*_domain_*`): `K` Kinetic · `H` Hacking · `S` Stealth · `M` Movement
- **range** (`*_range_*`): `R n` ranged (inches) · `M n` melee · `B n` bubble ·
  `Self` · `-`
- **diff** (`*_diff_*`): difficulty modifier (e.g. `+2`, `+0`, `-1`), `Auto`, or `-`
- **effect** (`*_effect_*`): free text (may grant/remove status tokens)

Roster size per faction: Iron Samurai 5, Neon Underground 5, Slummers 6,
Compliance Officers 5, ONI 5, The Syndicate 6, Freelancers 6.

## Open questions / to confirm

- Whether tokens beyond Honour have official **shapes/iconography** to match.
- Any **licensing/usage** constraints on official names, logos, and artwork
  for redistribution.
- Card **artwork/portraits** per character (the CSV carries stats/text only).
- Reconcile minor data typos in the CSV (e.g. "Lethat", "Serup") against the
  rulebook before final printing.

## Working notes

- Prefer a **data-driven** pipeline: keep unit/token data in `/data/` and
  generate cards/STLs from templates, so a rules update is a data edit, not a
  manual re-layout.
- Keep generated artifacts reproducible from source; check in source, and
  generate exports via a documented command.
