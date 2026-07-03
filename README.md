# CodeBlade Accessories

Fan-made, **unofficial** DIY accessories for the tabletop miniatures game
[**CodeBlade**](https://codebladegame.com/). This repository produces two kinds of
physical asset:

- **Printable unit cards** — one card per playable character, showing its statline,
  equipment, and abilities for quick table reference.
- **3D-printable tokens** — STL files for the in-game tokens (the Honour token plus
  double-sided status/condition markers).

CodeBlade is miniature-agnostic by design, so these accessories are meant to
complement whatever models you already own or have printed.

## Download (no tools needed)

If you just want to print the cards and tokens, you don't need to build anything —
grab the latest ready-made bundle from the Releases page:

**➡ [Download the latest release](https://github.com/DaeronAlagos/codeblade-accessories/releases/latest)**

Each release attaches a single zip (`codeblade-accessories-<version>.zip`)
containing:

- `cards.pdf` — the full, print-ready deck (all cards, front and back).
- `<name>-front.png` / `<name>-back.png` — individual high-resolution images for
  each card, if you'd rather print or share them one at a time.
- `*.stl` — the token models, ready to load into your 3D-printer slicer.

> If the Releases page is empty, no versioned release has been published yet. The
> bundle is generated automatically once the maintainer tags a release — until
> then, you can build everything yourself (see [Build from source](#build-from-source)).

## What's inside

**38 unit cards across 7 factions:**

| Faction | Cards |
|---|---|
| Iron Samurai | 5 |
| Neon Underground | 5 |
| Slummers | 6 |
| Compliance Officers | 5 |
| ONI (Official News Inc.) | 5 |
| The Syndicate | 6 |
| Freelancers | 6 |

**Tokens:**

- A hexagonal **Honour** token (the game's core resource/victory marker).
- 5 double-sided round **status tokens**, one condition per face:
  FLOW / STUN · HONOURED / DISHONOURED · POWERED UP / DEPLETED ·
  HIDDEN / SPOTTED · IN CYBERSPACE / DISCONNECTED.

## Build from source

Everything is generated from the data and templates in this repo, so a rules
change is a data edit rather than a manual re-layout. Source of truth for the
cards is [`data/CodeBlade Characters.csv`](data/CodeBlade%20Characters.csv).

### Prerequisites

- **Cards:** `python3`, a Chromium/Chrome binary (`chromium`, `chromium-browser`,
  or `google-chrome-stable`), and `poppler` (for `pdftoppm`).
- **Tokens:** [`inkscape`](https://inkscape.org/) and
  [`openscad`](https://openscad.org/).

### Build the cards

```bash
bash cards/src/build.sh              # all 38 cards -> cards/cards.pdf (+ preview)
python3 cards/src/export-card-pngs.py # per-card front/back PNGs
```

Pass one or more `file_name` slugs to build a subset, e.g.
`bash cards/src/build.sh is-soldier`.

### Build the tokens

```bash
bash stl/src/build.sh                # status token STLs + hex Honour token -> stl/
```

Generated `cards/` and `stl/` outputs are gitignored — only the sources are
checked in. See the per-directory READMEs for details:
[`cards/src/`](cards/src/README.md), [`stl/src/`](stl/src/README.md),
[`data/`](data/README.md).

### Automated releases

Pushing a `v*` tag triggers
[`.github/workflows/release.yml`](.github/workflows/release.yml), which builds all
cards and tokens on CI and publishes them as the release zip described above.

## Repository layout

```
data/        source-of-truth unit/faction data (CodeBlade Characters.csv)
cards/       generated card output (gitignored)
cards/src/   card templates, styling, and build scripts
stl/         generated token STLs (gitignored)
stl/src/     token source models (OpenSCAD) + status-token SVG icons
assets/      shared fonts, icons, logos
```

## Disclaimer

This is an unofficial, fan-made accessory project. It is **not affiliated with,
endorsed by, or sponsored by** CodeBlade or its creators. All official game names,
logos, and artwork remain the property of their respective owners; this repository
distributes only community-made stat cards and token models for personal use.
