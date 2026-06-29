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
- Other markers to consider: objective markers, status/condition tokens,
  activation/action markers, faction ID markers.
- Design goals: legible at a glance, stackable/poker-chip-friendly, fast to
  print without supports where possible, distinguishable by shape *and* color
  (don't rely on color alone).
- Suggested unit: millimeters. Keep token diameters comfortable for handling
  (~20–30mm) and tabletop footprint small (2'×2' board is crowded).

### Unit cards
- One card per character/unit; group by faction.
- A card should contain (exact stat names TBD from rulebook — see Open
  questions): unit name, faction, point/Honour cost, the relevant
  Kinetic/Hacking/Stealth values, health/wounds, movement, weapon profile(s),
  gear/gadgets, special abilities, and the CodeBlade ability.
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

## Open questions / to confirm

These could not be confirmed from the public site and should be filled in from
the official rulebook before generating final cards:

- Exact unit **statline** fields and their names/ranges.
- The full **roster of units** per faction (and their costs).
- **Weapon/gear profile** format.
- Whether tokens beyond Honour have official **shapes/iconography** to match.
- Any **licensing/usage** constraints on official names, logos, and artwork
  for redistribution.

## Working notes

- Prefer a **data-driven** pipeline: keep unit/token data in `/data/` and
  generate cards/STLs from templates, so a rules update is a data edit, not a
  manual re-layout.
- Keep generated artifacts reproducible from source; check in source, and
  generate exports via a documented command.
