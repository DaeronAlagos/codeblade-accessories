#!/usr/bin/env python3
"""Data-driven CodeBlade unit-card generator.

Reads ../data/CodeBlade Characters.csv and emits HTML for double-sided
MTG/poker-size (63x88mm) cards:

  - cards/preview.html : on-screen grid of every side (front + back) for review
  - cards/print.html   : one card side per page, sized for print (front, back,
                         front, back, ...) ready for chromium --print-to-pdf

Usage:
    python3 generate.py                 # all 38 characters
    python3 generate.py is-soldier ...  # only the named file_name(s)

This script only builds HTML. Rendering to PDF/PNG is done by build.sh so the
heavy headless-chromium step stays explicit and reproducible.
"""
import csv
import html
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
CSV = ROOT / "data" / "CodeBlade Characters.csv"
OUT = ROOT / "cards"

# --- theming -------------------------------------------------------------
# Per-faction accent (keyed by file_name prefix).
FACTION = {
    "is": ("Iron Samurai",        "#b3122b"),
    "nu": ("Neon Underground",    "#d6189c"),
    "sl": ("Slummers",            "#7a8a1e"),
    "co": ("Compliance Officers", "#1f5fae"),
    "on": ("ONI",                 "#e06a16"),
    "sy": ("The Syndicate",       "#7a34b8"),
    "fr": ("Freelancers",         "#12968f"),
}

# Domain colours (shape+colour principle: K/H/S/M read at a glance).
# Each entry: (fill, name, text) — text colour chosen for >=4.5:1 on the fill.
INK = "#0a0d12"
DOMAIN = {
    "K": ("#c0392b", "Kinetic",  "#fff"),
    "H": ("#2470a3", "Hacking",  "#fff"),
    "S": ("#8e44ad", "Stealth",  "#fff"),
    "M": ("#27ae60", "Movement", INK),   # light green -> dark ink
}
CB_GOLD = "#c79a2e"
GOLD_TEXT = INK                          # gold is light -> dark ink

# Type label normalisation.
TYPE_LABEL = {
    "Opp.": "OPP", "React": "REACT", "Chal.": "CHAL",
    "Auto": "AUTO", "CB": "CB",
}


def esc(s):
    return html.escape((s or "").strip())


def profiles(row, prefix, n, name_key):
    """Collect filled equipment/ability profiles as dicts."""
    out = []
    def clean(v):
        v = (v or "").strip()
        return "" if v == "-" else v

    for i in range(1, n + 1):
        name = (row.get(f"{name_key}_{i}") or "").strip()
        if not name:
            continue
        out.append({
            "name": name,
            "type": (row.get(f"{prefix}_type_{i}") or "").strip(),
            "domain": (row.get(f"{prefix}_domain_{i}") or "").strip(),
            "range": (row.get(f"{prefix}_range_{i}") or "").strip(),
            "diff": (row.get(f"{prefix}_diff_{i}") or "").strip(),
            "effect": clean(row.get(f"{prefix}_effect_{i}")),
        })
    return out


def chips(p):
    typ = TYPE_LABEL.get(p["type"], p["type"]) or "-"
    dom = p["domain"] or "-"
    domcolor, _, domtext = DOMAIN.get(dom, ("#555", "", "#fff"))
    return f"""<div class="chips">
      <div class="chip"><span class="clab">TYPE</span><span class="cval">{esc(typ)}</span></div>
      <div class="chip dom" style="--dom:{domcolor};--tc:{domtext}"><span class="clab">DOM</span><span class="cval">{esc(dom or '-')}</span></div>
      <div class="chip"><span class="clab">RNG</span><span class="cval">{esc(p['range'] or '-')}</span></div>
      <div class="chip"><span class="clab">DIFF</span><span class="cval">{esc(p['diff'] or '-')}</span></div>
    </div>"""


def profile_row(p):
    dom = p["domain"]
    domcolor = DOMAIN.get(dom, ("#888", ""))[0]
    effect = f'<div class="peffect">{esc(p["effect"])}</div>' if p["effect"] else ""
    return f"""<div class="profile" style="--accent:{domcolor}">
      <div class="ptext"><div class="pname">{esc(p['name'])}</div>{effect}</div>
      {chips(p)}
    </div>"""


def hex_stat(label, value, color="#333", tcolor="#fff"):
    return f"""<div class="stat" style="--c:{color};--tc:{tcolor}">
      <span class="slab">{esc(label)}</span><span class="sval">{esc(str(value))}</span>
    </div>"""


def front(row):
    fac_prefix = row["file_name"].split("-")[0]
    fac_name, fac_color = FACTION.get(fac_prefix, (row.get("faction", ""), "#444"))

    statline = (
        hex_stat("M", row["move"], DOMAIN["M"][0], DOMAIN["M"][2])
        + hex_stat("K", row["kinetic"], DOMAIN["K"][0], DOMAIN["K"][2])
        + hex_stat("S", row["stealth"], DOMAIN["S"][0], DOMAIN["S"][2])
        + hex_stat("H", row["hacking"], DOMAIN["H"][0], DOMAIN["H"][2])
    )

    equip = profiles(row, "eq", 3, "equipment")
    abil_all = profiles(row, "ab", 4, "ability")
    abil = [a for a in abil_all if TYPE_LABEL.get(a["type"], a["type"]) != "CB"]

    equip_html = "".join(profile_row(p) for p in equip) or '<div class="empty">—</div>'
    abil_html = "".join(profile_row(p) for p in abil) or '<div class="empty">—</div>'

    return f"""<div class="card front" style="--faction:{fac_color}">
      <header class="head">
        <div class="ph stat" style="--c:{CB_GOLD};--tc:{GOLD_TEXT}"><span class="slab">PH</span><span class="sval">{esc(row['personal_honour'])}</span></div>
        <div class="title"><h1>{esc(row['character'])}</h1><div class="faction">{esc(fac_name)}</div></div>
      </header>
      <div class="statline">{statline}</div>
      <section class="block">
        <h2>Equipment</h2>
        <div class="profiles">{equip_html}</div>
      </section>
      <section class="block">
        <h2>Abilities</h2>
        <div class="profiles">{abil_html}</div>
      </section>
    </div>"""


def back(row):
    fac_prefix = row["file_name"].split("-")[0]
    fac_name, fac_color = FACTION.get(fac_prefix, (row.get("faction", ""), "#444"))
    abil_all = profiles(row, "ab", 4, "ability")
    cb = next((a for a in abil_all if TYPE_LABEL.get(a["type"], a["type"]) == "CB"), None)

    if cb:
        cb_block = f"""<div class="cb">
          <div class="cb-label">CODEBLADE · once per game</div>
          <div class="profile" style="--accent:{CB_GOLD}">
            <div class="ptext"><div class="pname">{esc(cb['name'])}</div>
              <div class="peffect">{esc(cb['effect'])}</div></div>
            {chips(cb)}
          </div>
        </div>"""
    else:
        cb_block = '<div class="cb none">No CodeBlade</div>'

    return f"""<div class="card back" style="--faction:{fac_color}">
      <div class="art"><span>ART</span></div>
      <div class="plate">
        <div class="brand">{esc(fac_name)}</div>
        <h1>{esc(row['character'])}</h1>
      </div>
      {cb_block}
    </div>"""


def page(css, body, screen=False):
    cls = "screen" if screen else "print"
    return f"""<!doctype html><html><head><meta charset="utf-8">
<style>{css}</style></head><body class="{cls}">{body}</body></html>"""


CSS = (HERE / "style.css").read_text()


def main():
    rows = list(csv.DictReader(open(CSV)))
    wanted = set(sys.argv[1:])
    if wanted:
        rows = [r for r in rows if r["file_name"] in wanted]
    if not rows:
        print("no matching characters", file=sys.stderr)
        sys.exit(1)

    OUT.mkdir(exist_ok=True)

    # preview: front+back side by side per character
    preview = []
    for r in rows:
        preview.append(f'<div class="pair">{front(r)}{back(r)}</div>')
    (OUT / "preview.html").write_text(page(CSS, "".join(preview), screen=True))

    # print: one side per page (front, back, ...)
    pages = []
    for r in rows:
        pages.append(f'<div class="page">{front(r)}</div>')
        pages.append(f'<div class="page">{back(r)}</div>')
    (OUT / "print.html").write_text(page(CSS, "".join(pages)))

    print(f"generated {len(rows)} card(s) -> {OUT/'preview.html'} and {OUT/'print.html'}")


if __name__ == "__main__":
    main()
