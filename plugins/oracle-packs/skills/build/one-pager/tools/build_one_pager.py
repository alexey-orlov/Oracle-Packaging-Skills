#!/usr/bin/env python3
"""Build the Oracle accelerator-pack sales one-pager: pack spec -> HTML -> one A4 PDF.

Reads a signed-off pack spec (shared/schema/pack-spec.md), renders
assets/one-pager-template.html, then prints the page to PDF with headless Chrome
and asserts the result is exactly one A4 page. More than one page is a failure,
not a warning: the one-pager is always one A4 page (Alex, 2026-09-18), so the
tool exits non-zero and names the blocks that are over their word budget, for the
skill to propose cuts.

Both files say which spec they were built from (shared/tools/spec_stamp.py): the HTML in
<meta name="pack-spec">, the PDF in its /PackSpec metadata, written with pypdf after the
page count.

Usage
    build_one_pager.py <pack-spec.md> --out <dir> [--channel partner_print|internal]
                       [--hero <image>] [--no-pdf]

Exit codes
    0  one A4 page, clearance clean
    1  usage / spec error (missing required key, unresolvable capability level)
    2  clearance violation (a name this channel may not carry reached the page)
    3  the PDF is longer than one page  -> cut content, see the listed blocks
    4  no Chrome/Chromium found; the HTML was written but nothing was verified

Dependencies: pyyaml, pypdf (see plugins/oracle-packs/requirements.txt).
"""

from __future__ import annotations

import argparse
import base64
import html
import mimetypes
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

try:
    import yaml
except ImportError:  # pragma: no cover
    sys.exit("build_one_pager: pyyaml is required -- pip install -r plugins/oracle-packs/requirements.txt")

HERE = Path(__file__).resolve().parent
TEMPLATE = HERE.parent / "assets" / "one-pager-template.html"

for _up in range(2, 6):                     # the spec stamp: the plugin's shared/tools
    _shared = HERE.parents[_up] / "shared" / "tools" if len(HERE.parents) > _up else None
    if _shared is not None and (_shared / "spec_stamp.py").is_file():
        sys.path.insert(0, str(_shared))
        break
import spec_stamp  # noqa: E402  (which spec the page was built from: the HTML's meta, the PDF's /PackSpec)
for _up in range(2, 6):                     # the spec loader: the plugin's shared/tools
    _shared = HERE.parents[_up] / "shared" / "tools" if len(HERE.parents) > _up else None
    if _shared is not None and (_shared / "packspec.py").is_file():
        sys.path.insert(0, str(_shared))
        break
import packspec  # noqa: E402  (the one spec loader: every tool reads the spec through it)
import specfmt  # noqa: E402  (how a price prints: the same on every artifact)

STAMP_META = re.compile(r"""<meta\b[^>]*\bname\s*=\s*["']pack-spec["']""", re.IGNORECASE)

CHANNELS = ("partner_print", "internal")

# ---------------------------------------------------------------------------
# Word budgets, measured block by block on the Workforce Optimization reference
# one-pager (2026-07-17). The reference count is in references/one-pager-anatomy.md;
# the budget here is that count plus a little headroom. Whole page: 450 words.
# ---------------------------------------------------------------------------
BUDGETS = {
    "hero.h1": 4,
    "hero.h1-sub": 5,
    "hero.sub": 20,
    "problem.para": 22,
    "problem.bullets": 34,
    "solution.heading": 10,
    "solution.para": 38,
    "solution.chips": 12,
    # Raised from 40 on 2026-09-23: the strip now carries EVERY source and every
    # destination the deck draws (it used to drop destination-only systems), so the
    # cap is measured on a two-source, two-destination picture, not the reference's
    # single pipe. A pack of that shape lands near 63 words.
    "data-flow": 70,
    "sell.bullets": 54,
    "sell.chips": 22,
    "proof.story": 48,
    "proof.stats": 50,
    "proof.caveat": 14,
    "packages.table": 95,
    "packages.notes": 16,
    "disclaimer": 16,
    "cta.q": 10,
    "cta.a": 18,
    "PAGE TOTAL": 470,
}

GLYPH = {
    "none": ('&mdash;', "dot none"),
    "partial": ('&#9680;', "dot"),          # ◐
    "included": ('&#9679;', "dot"),         # ●
    "advanced": ('&#9679;&#9679;', "dot"),  # ●●
}
GLYPH_BY_CHAR = {"—": "none", "-": "none", "–": "none", "○": "none",
                 "◐": "partial", "●●": "advanced", "●": "included"}
LEGEND = "&#9680; partial &nbsp;&nbsp; &#9679; included &nbsp;&nbsp; &#9679;&#9679; multi-region / advanced"
TIER_TH_CLASS = ["t-s", "t-m", "t-l"]


class SpecError(Exception):
    """A required value is missing or unusable -- send the user back to /oracle-packs:spec."""


# ---------------------------------------------------------------------------
# Template renderer: {{ x }} escaped, {{& x }} raw, {{# x }}..{{/ x }} section,
# {{^ x }}..{{/ x }} inverted section, {{ . }} the current scalar item.
# ---------------------------------------------------------------------------
TOKEN = re.compile(r"\{\{\s*([#^/&]?)\s*([\w.]+|\.)\s*\}\}")


def _truthy(value):
    if value is None or value is False:
        return False
    if isinstance(value, (list, tuple, dict, str)):
        return len(value) > 0
    return True


def _lookup(stack, path):
    if path == ".":
        return stack[-1].get(".") if isinstance(stack[-1], dict) else stack[-1]
    head, _, rest = path.partition(".")
    for frame in reversed(stack):
        if isinstance(frame, dict) and head in frame:
            value = frame[head]
            for part in (rest.split(".") if rest else []):
                if not isinstance(value, dict) or part not in value:
                    return None
                value = value[part]
            return value
    return None


def _section_body(template, start, path):
    """Return (body, index after the matching {{/path}}), honouring nested sections."""
    depth, pos = 1, start
    while True:
        match = TOKEN.search(template, pos)
        if match is None:
            raise SpecError(f"template: unclosed section {{{{#{path}}}}}")
        kind = match.group(1)
        if kind in ("#", "^"):
            depth += 1
        elif kind == "/":
            depth -= 1
            if depth == 0:
                if match.group(2) != path:
                    raise SpecError(f"template: {{{{/{match.group(2)}}}}} closes {{{{#{path}}}}}")
                return template[start:match.start()], match.end()
        pos = match.end()


def render(template: str, context: dict) -> str:
    """Mustache-lite: {{ x }} escaped, {{& x }} raw, {{# x }}..{{/ x }}, {{^ x }}..{{/ x }}, {{ . }}."""
    return _render(template, [context])


def _render(template, stack):
    out, pos = [], 0
    while True:
        match = TOKEN.search(template, pos)
        if match is None:
            out.append(template[pos:])
            return "".join(out)
        out.append(template[pos:match.start()])
        kind, path = match.group(1), match.group(2)
        if kind in ("#", "^"):
            body, pos = _section_body(template, match.end(), path)
            value = _lookup(stack, path)
            if kind == "^":
                if not _truthy(value):
                    out.append(_render(body, stack))
            elif _truthy(value):
                for item in (value if isinstance(value, list) else [value]):
                    stack.append(item if isinstance(item, dict) else {".": item})
                    out.append(_render(body, stack))
                    stack.pop()
            continue
        if kind == "/":
            raise SpecError(f"template: stray {{{{/{path}}}}}")
        value = _lookup(stack, path)
        if value not in (None, False):
            text = str(value)
            out.append(text if kind == "&" else html.escape(text, quote=True))
        pos = match.end()


# ---------------------------------------------------------------------------
# Spec helpers
# ---------------------------------------------------------------------------
def dig(spec, path, default=None):
    node = spec
    for part in path.split("."):
        if not isinstance(node, dict) or part not in node:
            return default
        node = node[part]
    return node if node is not None else default


def need(spec, path):
    value = dig(spec, path)
    if value in (None, "", [], {}):
        raise SpecError(f"pack spec is missing `{path}` -- confirm it in /oracle-packs:spec before building")
    return value


def as_points(raw):
    """Accept a list of strings ('Label: text') or of {label, text} mappings."""
    points = []
    for item in raw or []:
        if isinstance(item, dict):
            points.append({"label": item.get("label"), "text": item.get("text") or item.get("body") or ""})
        else:
            label, sep, text = str(item).partition(":")
            points.append({"label": label.strip(), "text": text.strip()} if sep else {"label": None, "text": str(item)})
    return points


# An absent price or duration is one grey label-sized line, never the value's own type:
# "to be defined" set in bold price type read as a price (the DHL one-pager, 2026-09-23).
# The words are the deck's and the editorial card's, capital and all (2026-12-10).
TBD = '<span class="tbd">To be defined</span>'


NBSP = "\u00a0"


def bind_tail(text, words: int = 3, at_least: int = 8):
    """Keep a paragraph's last words on one line (no one- or two-word last line): the last
    `words` words are joined by no-break spaces. Short lines are left alone."""
    if not isinstance(text, str):
        return text
    parts = text.split(" ")
    if len(parts) < at_least:
        return text
    return " ".join(parts[:-words]) + " " + NBSP.join(parts[-words:])


def bind_points(points):
    return [dict(p, text=bind_tail(p.get("text"), at_least=6)) if isinstance(p, dict) else p
            for p in (points or [])]


def money(block, footnote_mark="*"):
    """{value|range, currency, status, footnote} -> '~€2K*' / '€300–500K' / TBD.
    The amount is shared/tools/specfmt.py's, the same text the deck and the executive summary print."""
    if not isinstance(block, dict):
        return html.escape(str(block)) if block else ""
    status = (block.get("status") or "").lower()
    body = specfmt.money_text(block)
    if status == "tbd" or body is None:
        return TBD
    approx = "~" if status in ("indicative", "estimate") else ""
    mark = f'<sup class="fnmark">{footnote_mark}</sup>' if block.get("footnote") or status in ("indicative", "estimate") else ""
    return f"{approx}{html.escape(body)}{mark}"


def duration(tier, footnote_mark="*"):
    """A package's duration, as every artifact prints it (shared/tools/specfmt.py).
    An indicative length carries the same mark as an indicative price, as on the deck."""
    text = specfmt.duration_text(tier)
    if not text or text.strip().rstrip(".").casefold() == "to be defined":
        # a label that only says the length is not set yet prints as the price cells
        # beside it do, not as a duration (2026-12-10: "To be defined" under "to be defined")
        return TBD
    mark = f'<sup class="fnmark">{footnote_mark}</sup>' if specfmt.duration_is_indicative(tier) else ""
    return f"{html.escape(text)}{mark}"


def prints_mark(block) -> bool:
    """True when money() prints this block with a footnote mark (a stated amount, not a TBD)."""
    if not isinstance(block, dict):
        return False
    status = (block.get("status") or "").lower()
    if status == "tbd" or specfmt.money_text(block) is None:
        return False
    return bool(block.get("footnote") or status in ("indicative", "estimate"))


def level_for(entry, tier_id, label):
    """Resolve the ◐ ● ●● cell for one capability area x tier."""
    levels = entry.get("levels") or {}
    if tier_id in levels:
        return _normalise_level(levels[tier_id], label, tier_id)
    value = entry.get(tier_id)
    if isinstance(value, dict) and "level" in value:
        return _normalise_level(value["level"], label, tier_id)
    if isinstance(value, str):
        stripped = value.strip()
        for chars in ("●●", "◐", "●", "○", "—", "–"):
            if stripped.startswith(chars):
                return GLYPH_BY_CHAR[chars]
        first = stripped.split()[0].lower().strip(".,:;") if stripped else ""
        if first in GLYPH:
            return first
    if value in (None, "", False):
        return "none"
    raise SpecError(
        f"packages.capability_handling[{label!r}].{tier_id} does not say which cell to draw. "
        f"Give it a glyph prefix (◐ / ● / ●●), or set its level: packspec.py set <spec> "
        f"\"packages.capability_handling[{label}].levels.{tier_id}\" partial|included|advanced|none."
    )


def _normalise_level(value, label, tier_id):
    key = str(value).strip().lower()
    key = {"full": "included", "yes": "included", "no": "none", "multi-region": "advanced"}.get(key, key)
    if key not in GLYPH:
        raise SpecError(f"packages.capability_handling[{label!r}].{tier_id}: unknown level {value!r} "
                        f"(use none | partial | included | advanced)")
    return key


def data_uri(path: Path) -> str:
    kind = mimetypes.guess_type(path.name)[0] or "application/octet-stream"
    return f"data:{kind};base64," + base64.b64encode(path.read_bytes()).decode("ascii")


# ---------------------------------------------------------------------------
# Spec -> template context
# ---------------------------------------------------------------------------
def build_context(spec: dict, channel: str, hero: Path | None) -> tuple[dict, list[str]]:
    """Return (context, forbidden_strings) for this channel."""
    name_allowed = bool(dig(spec, f"clearance.customer_name_allowed.{channel}", False))
    customer = dig(spec, "meta.source_engagement.customer")
    descriptor = dig(spec, "clearance.anonymized_descriptor", "the delivery customer")

    variants = dig(spec, "meta.name_variants", {}) or {}
    if channel == "internal":
        name = variants.get("internal_slide") or need(spec, "meta.name")
        subheading = None
    else:
        name = variants.get("external") or need(spec, "meta.name")
        subheading = variants.get("external_subheading")

    op = dig(spec, "one_pager", {}) or {}          # optional per-artifact overrides
    ps = need(spec, "problem_solution")
    reframe = op.get("reframe") or ps.get("reframe")   # the page's own short form, when the deck's would wrap

    # --- solution chips: explicit, else the KPI names with a direction arrow
    chips = []
    for chip in op.get("kpi_chips") or dig(spec, "one_liner.kpi_chips") or []:
        if isinstance(chip, dict):
            chips.append({"label": chip.get("label", ""), "arrow": _arrow(chip.get("direction", "up"))})
        else:
            text = str(chip)
            arrow = _arrow("down" if text.rstrip().endswith(("down", "↓")) else "up")
            chips.append({"label": re.sub(r"\s*(up|down|↑|↓)\s*$", "", text), "arrow": arrow})
    if not chips:
        for kpi in sales_kpis(spec)[:3]:
            chip = str(kpi.get("chip") or "").strip()
            if chip:   # the deck's chip: its own arrow, or none at all
                m = re.search(r"\s*([↑↓])\s*$", chip)
                chips.append({"label": re.sub(r"\s*[↑↓]\s*$", "", chip), "arrow": m.group(1) if m else ""})
            else:
                chips.append({"label": kpi.get("chip_label") or kpi.get("name", ""), "arrow": _arrow(kpi.get("direction", "up"))})

    # --- data-flow line: explicit block, else derived from architecture
    flow = op.get("data_flow") or _flow_from_architecture(spec, channel)
    if flow:
        if flow.get("destination") and not flow.get("destinations"):
            flow["destinations"] = [flow.pop("destination")]   # an older explicit block
        for index, box in enumerate(flow.get("platform", {}).get("boxes", [])):
            box["sep"] = index > 0
            box.setdefault("role", "app" if index == 0 else "engine")   # the template styles the two apart

    # --- proof strip: one metric set, business metrics only, attribution by channel
    kpis = sales_kpis(spec)
    if technical_kpis(spec):
        print(f"build_one_pager: {len(technical_kpis(spec))} technical criterion(s) are kept "
              f"off the proof strip and the chips — they print in the packages table as the "
              f"PoV's \"Proof accepted when …\" line.", file=sys.stderr)
    stats, caveats = [], []
    for kpi in kpis:
        if not has_figure(kpi):
            continue
        stats.append({
            "figure": str(kpi["figure"]),
            "prefix": kpi.get("figure_prefix"),
            "suffix": kpi.get("figure_suffix"),
            "label": kpi.get("one_pager_label") or kpi.get("label") or kpi.get("name", ""),
        })
        if kpi.get("caveat"):
            caveats.append(kpi["caveat"])
    attribution = ""
    for kpi in kpis:
        attr = kpi.get("attribution") or {}
        attribution = (attr.get("named_when_allowed") if name_allowed else attr.get("otherwise")) or attribution
        if attribution:
            break
    who = customer if name_allowed and customer else descriptor
    story = op.get("proof_story") if name_allowed else (op.get("proof_story_anonymized") or op.get("proof_story"))
    if not story:
        delivered = _fill_customer(dig(spec, "meta.source_engagement.delivered", ""), who)
        lead = "Delivered with" if stats else "In delivery with"   # no cleared figure: contracted, not delivered
        story = f"{lead} {who}: {delivered}" if delivered else ""
    story = _fill_customer(story, who)
    if not stats and kpis:
        # No cleared figure yet: the strip names the metrics the proof of value measures,
        # where the figures will stand (as the deck does) — never an empty strip.
        for kpi in kpis[:3]:
            chip = re.sub(r"\s*[↑↓]\s*$", "", str(kpi.get("chip") or kpi.get("name") or "")).strip()
            label = str(kpi.get("one_pager_label") or kpi.get("label") or kpi.get("name", "")).strip()
            # the tile's headline already names the metric: its caption never repeats it,
            # and a caption that only extends the name keeps just the extension
            if label.casefold() == chip.casefold():
                label = ""
            elif label.casefold().startswith(chip.casefold() + " "):
                label = label[len(chip) + 1:]
            stats.append({"figure": chip, "prefix": None, "suffix": None, "text": True,
                          "label": label})
        if not caveats:
            caveats.append(specfmt.FIGURELESS_CAVEAT)   # once, under the strip, not per tile; the executive summary's words
        # The figure-less tiles name the metrics where the figures will stand; the
        # solution's chips would name the same ones a second time on the same page, so
        # they go and the tiles keep the names (2026-12-10). Chips that say something
        # the tiles do not are kept.
        named = {str(st["figure"]).casefold() for st in stats}
        if stats and chips and all(str(c["label"]).strip().casefold() in named for c in chips):
            chips = []
    # A caveat every tile's label already carries in brackets ("… (estimated)") is not
    # said again under the strip; the page's own override always prints.
    caveat = op.get("proof_caveat") or (caveats[0] if caveats else None)
    if (caveat and not op.get("proof_caveat")
            and specfmt.caveat_in_labels(caveat, [st.get("label") for st in stats])):
        caveat = None
    logo = op.get("proof_logo") if name_allowed else None
    if name_allowed and not logo:
        deck_logo = dig(spec, "deck.images.customer_logo", None)   # the deck's cleared logo: one file for both
        logo = deck_logo.get("file") if isinstance(deck_logo, dict) else deck_logo
    if logo and not Path(logo).is_absolute():
        logo = str((SPEC_DIR / logo).resolve())

    # --- packages table
    tiers_raw = need(spec, "packages.tiers")
    success = pov_success_line(spec)
    tiers, tier_ids = [], []
    for index, tier in enumerate(tiers_raw):
        tier_ids.append(tier.get("id") or f"tier{index}")
        scope = ((op.get("tier_scope") or {}).get(tier.get("id") or "")   # the page's own shorter line, when the deck's costs a row
                 or tier.get("scope_line") or (tier.get("what_you_get") or [None])[0])
        # The technical acceptance criteria belong here, on the proof's own tier, and
        # nowhere else on the page: they say when the proof of value is done.
        if success and str(tier.get("id") or "").strip() == "pov":
            scope = (str(scope).rstrip(". ") + ". " + success) if scope else success
        tiers.append({
            "name": tier.get("name") or tier.get("id", ""),
            "size_tag": tier.get("size_tag") if channel == "internal" or tier.get("show_size_tag", True) else None,
            "scope_line": scope,
            "th_class": TIER_TH_CLASS[index] if index < len(TIER_TH_CLASS) else TIER_TH_CLASS[-1],
        })

    rows, footnote = [], None
    if any(t.get("infra_price_monthly") for t in tiers_raw):
        rows.append({"label": op.get("infra_row_label", "Infrastructure price (monthly, consumption&#8209;based)"),
                     "blk_top": False,
                     "cells": [{"css": "val price", "text": money(t.get("infra_price_monthly"))} for t in tiers_raw]})
    if any(t.get("services_price") for t in tiers_raw):
        rows.append({"label": op.get("services_row_label", "Services price (one-time)"),
                     "blk_top": bool(rows),
                     "cells": [{"css": "val price", "text": money(t.get("services_price"))} for t in tiers_raw]})
    rows.append({"label": "Timeline", "blk_top": not rows,
                 "cells": [{"css": "val", "text": duration(t)} for t in tiers_raw]})
    # The footnote belongs to the price that carries the mark: the first stated amount's
    # own note. A "to be defined" cell prints no mark, so its note never wins.
    marked = [block for tier in tiers_raw
              for block in (tier.get("services_price"), tier.get("infra_price_monthly"))
              if prints_mark(block)]
    for block in marked:
        if block.get("footnote"):
            footnote = "* " + str(block["footnote"]).lstrip("* ")
            break
    indicative_length = any(specfmt.duration_is_indicative(t) and specfmt.duration_text(t)
                            for t in tiers_raw)
    if footnote is None and (marked or indicative_length):
        footnote = "* Indicative; depends on usage and configuration complexity"

    handling = dig(spec, "packages.capability_handling") or []
    for index, entry in enumerate(handling):
        label = entry.get("label") or entry.get("area") or f"capability {index + 1}"
        cells = []
        for tier_id in tier_ids:
            glyph, css = GLYPH[level_for(entry, tier_id, label)]
            cells.append({"css": css, "text": glyph})
        rows.append({"label": html.escape(label), "blk_top": index == 0, "cells": cells})

    contact = dig(spec, f"contacts.{channel}", {}) or {}
    if not contact:
        raise SpecError(f"pack spec is missing `contacts.{channel}` -- the CTA needs a named owner for this channel")
    cta = op.get("cta") or {}

    verticals = []
    for vertical in dig(spec, "verticals") or []:
        verticals.append({"name": vertical.get("name", ""), "line": vertical.get("one_pager_line")})

    context = {
        "doc_title": f"{name} - Sales one-pager - Oracle",
        "hero_image": data_uri(hero) if hero else None,
        "hero": {"eyebrow": eyebrow(op, spec),   # the family name as on the site; a retired one is refused
                 "name": name, "subheading": subheading,
                 "one_liner": bind_tail((dig(spec, "one_liner.short") if op.get("sub") == "short" else None)
                                        or need(spec, "one_liner.full"))},   # `one_pager.sub: short` — the deck cover's line, when the full one costs a row
        "problem": {"heading": op.get("problem_heading", "The problem"),
                    "text": bind_tail(ps.get("problem", "")),
                    "points": bind_points(as_points(ps.get("problem_points"))),
                    "has_points": bool(ps.get("problem_points"))},
        "solution": {"heading": f"The solution: {reframe}" if reframe else "The solution",
                     "text": bind_tail(ps.get("solution", "")),
                     "chips": chips, "has_chips": bool(chips)},
        "data_flow": flow,
        "sell": {"heading": op.get("sell_heading", "Why it sells: for Oracle account teams"),
                 "points": bind_points(as_points(dig(spec, "packages.why_it_sells_for_the_partner"))),
                 "has_points": bool(dig(spec, "packages.why_it_sells_for_the_partner"))},
        "verticals": {"label": op.get("verticals_label", "Where it applies"),
                      "items": verticals, "show": bool(verticals),
                      "as_chips": not any(v["line"] for v in verticals)},
        # the attribution is printed as a run-in prefix only when neither the logo nor the story
        # already carries it -- printing it twice costs words the page does not have
        "proof": {"show": bool(stats), "story": bind_tail(story), "logo": data_uri(Path(logo)) if logo else None,
                  "attribution": attribution,
                  "attribution_inline": bool(attribution) and not logo
                  and str(customer if name_allowed and customer else descriptor).lower() not in (story or "").lower(),
                  "stats": stats, "stat_columns": max(1, len(stats)),
                  "caveat": caveat},
        "packages": {"heading": op.get("packages_heading", "Service packages"),
                     "tiers": tiers, "rows": rows, "footnote": footnote,
                     "legend": (html.escape(str(dig(spec, "packages.capability_handling_legend", ""))).replace(" · ", " &nbsp;&nbsp; ")
                                or LEGEND)},   # the brief's own legend, in the page's spacing
        "disclaimer": op.get("disclaimer") or dig(spec, "clearance.disclaimer"),
        "cta": {"question": cta.get("question", "See the fit in one of your accounts?"),
                "answer": cta.get("answer", ""),
                "contact": {"name": contact.get("name", ""),
                            "org": ", ".join(x for x in (contact.get("title"), contact.get("org", "SoftServe")) if x),
                            "email": contact.get("email") or contact.get("mailbox", "")}},
    }

    forbidden = [] if name_allowed else [s for s in ([customer] + (dig(spec, "clearance.forbidden_strings") or [])) if s]
    return context, forbidden


def _arrow(direction):
    return "&#8595;" if str(direction).lower() in ("down", "lower", "reduce", "↓") else "&#8593;"


# The family name on every print artifact, as the mini-site's lockup carries it.
# The default was already right; what was not is that a brief could override it with
# the retired lockup, and the page then printed it (the owner, 2026-09-23). The
# override still works for anything else — it just cannot reinstate a retired name.
HEADER_BRAND = "Oracle AI & Data Solutions"
RETIRED_HEADER = re.compile(r"OCI\s+AI\s+Accelerators?|OCI\s+accelerators?", re.IGNORECASE)


def eyebrow(op: dict, spec: dict) -> str:
    value = op.get("eyebrow", dig(spec, "meta.eyebrow",
                                  dig(spec, "deck.running_header", HEADER_BRAND)))
    text = str(value or "").strip() or HEADER_BRAND
    m = RETIRED_HEADER.search(text)
    if m:
        rewritten = RETIRED_HEADER.sub(HEADER_BRAND, text)
        print(f"build_one_pager: the brief's eyebrow carries the retired '{m.group(0)}' "
              f"lockup — printed as '{rewritten}'. Fix it in the brief.", file=sys.stderr)
        text = rewritten
    return text



# The spec writes `-` for "defined and measured per engagement, no cleared number"
# (shared/schema/pack-spec.md). A `-` stat tile is an empty container reading as
# content, so such a metric is simply not printed.
EMPTY_FIGURES = {"-", "--", "\u2014", "\u2013", "n/a"}


SPEC_DIR = Path(".")


def _fill_customer(text, who: str) -> str:
    """`{customer}` / `{Customer}` in a spec string become what this channel may call the customer."""
    text = str(text or "")
    cap = (who[0].upper() + who[1:]) if who else ""
    return text.replace("{Customer}", cap).replace("{customer}", who or "")


def has_figure(kpi) -> bool:
    fig = str((kpi or {}).get("figure") or "").strip()
    return bool(fig) and fig.lower() not in EMPTY_FIGURES


# `kind` decides where a metric may print (shared/schema/pack-spec.md): business on
# the page's chips and proof strip, leading only beside its business metric, technical
# never — a proof-of-value acceptance criterion belongs to the PoV package's success
# line in the table below. Absent means business (2026-09-23).
def kpi_kind(kpi) -> str:
    value = str((kpi or {}).get("kind") or "").strip().lower()
    return value if value in ("business", "leading", "technical") else "business"


def sales_kpis(spec) -> list:
    return [k for k in (dig(spec, "kpis") or []) if kpi_kind(k) != "technical"]


def technical_kpis(spec) -> list:
    return [k for k in (dig(spec, "kpis") or []) if kpi_kind(k) == "technical"]


def pov_success_line(spec) -> str:
    """"Proof accepted when … and …." — the technical criteria as one sentence, as the
    deck and the summary print it (deckkit's `pov_success_line`)."""
    bits = []
    for kpi in technical_kpis(spec):
        name = str(kpi.get("name") or "").strip()
        figure = str(kpi.get("figure") or "").strip()
        if not name:
            continue
        bits.append(f"{name} {figure}" if has_figure(kpi) else name)
    if not bits:
        return ""
    listed = bits[0] if len(bits) == 1 else ", ".join(bits[:-1]) + " and " + bits[-1]
    return f"Proof accepted when {listed}."

def architecture_model(spec, channel="partner_print"):
    """The pack's ONE architecture model, built from the spec by the function the deck
    and the mini-site also call (shared/tools/build_diagram.py), never stored. This page
    never derives its own node list: the strip below is the model at the deck's level of
    detail — `name` and `line`, never `detail`, which belongs to the mini-site.
    """
    import build_diagram  # beside packspec in shared/tools, already on the path
    try:
        return build_diagram.build_model(spec, channel)
    except build_diagram.DiagramError as err:
        raise SpecError(f"the architecture picture cannot be drawn: {err}")


MAX_DEST_BOXES = 2          # what the strip's left column holds without crushing the boxes


def _prose_words(spec):
    """Every word the brief writes in lower case in its prose. Ids, slugs, file names and
    addresses are left out (a word joined to a hyphen, underscore, dot or digit is not prose)."""
    words, stack = set(), [spec]
    while stack:
        item = stack.pop()
        if isinstance(item, dict):
            stack.extend(item.values())
        elif isinstance(item, list):
            stack.extend(item)
        elif isinstance(item, str) and " " in item:
            words.update(re.findall(r"(?<![\w.@/-])[a-z]+(?![\w.@/-])", item))
    return words


def _inline_name(name, prose_words):
    """A system's name inside a sentence ("with tills, site controllers and …"). Its
    first letter goes to lower case only where the brief itself writes that word in lower
    case: a common noun then reads as one, while a product name, which the brief always
    capitalizes, keeps its capital (2026-12-10: "with Tills, site controllers …")."""
    first = re.match(r"[A-Za-z]+", name or "")
    words = re.findall(r"[A-Za-z]+", name or "")
    # A Title Case name is a proper name whatever its first word: "Customer Data
    # Management" keeps its capital though the brief writes "customer" (2026-12-10).
    proper = any(w[:1].isupper() for w in words[1:])
    if first and first.group(0)[1:].islower() and first.group(0).lower() in prose_words and not proper:
        return name[0].lower() + name[1:]
    return name


def _flow_from_architecture(spec, channel="partner_print"):
    """The architecture strip: source box(es) left, every destination-only system
    stacked under them, two labelled pipes, the OCI box right holding the app and
    the engine.

    This composition is the pack's reference picture — the deck and the mini-site are
    the same model at their own scale, so the strip carries the same systems and the
    same edge labels the deck does; only the descriptive lines get shorter. Nothing is
    computed here but the layout.
    """
    model = architecture_model(spec, channel)
    if not model or not model.get("sources") or not model.get("destinations"):
        return None
    notes_on = dig(spec, "one_pager.data_flow_notes", True)

    # -- the sources. The strip has one pipe in, so the sources after the first ride
    # the box's own line with what they send: an unnamed source is a dropped box.
    sources = model["sources"]
    prose = _prose_words(spec)
    others = [f"{_inline_name(s['name'], prose)}: {s['data']}" if (s["data"] and notes_on)
              else _inline_name(s["name"], prose)   # names only when the page's notes are off; a colon, never an em-dash, in printed copy
              for s in sources[1:]]
    source = {"name": sources[0]["name"],
              "note": ("with " + "; ".join(others)) if others else None}

    # -- the destinations. Every system that only receives gets its own box, with the
    # data it receives on it; a system the pack also reads is a write-back and keeps
    # the source box, as on the deck. The primary write-back is the box's own system
    # where that system is one.
    writebacks = [d for d in model["destinations"] if d["writeback"]]
    writeback = next((d for d in writebacks if d["name"] == sources[0]["name"]),
                     writebacks[0] if writebacks else None)
    only_receive = [d for d in model["destinations"] if not d["writeback"]]
    # The return pipe carries the primary result's label (the write-back's, else the first
    # destination's): that destination's box does not say it a second time.
    piped = None if writeback else (model["destinations"][0] if model["destinations"] else None)
    if piped is not None and piped in only_receive:
        # the box the return arrow ends at sits last in the column, level with that arrow
        only_receive = [d for d in only_receive if d is not piped] + [piped]
    destinations = [{"name": d["name"],
                     "note": (d["data"] or None) if (notes_on and d is not piped) else None}
                    for d in only_receive[:MAX_DEST_BOXES]]
    if len(only_receive) > MAX_DEST_BOXES:
        # Folded into the last box rather than dropped: the picture may be tight,
        # it may not be short of a system the deck draws.
        extra = only_receive[MAX_DEST_BOXES:]
        last = destinations[-1]
        last["name"] += "".join(f" · {d['name']}" for d in extra)
        last["note"] = "; ".join(x for x in [last["note"]] + [d["data"] for d in extra] if x)
        print(f"build_one_pager: the strip holds {MAX_DEST_BOXES} destination boxes and the "
              f"pack has {len(only_receive)}; "
              + ", ".join(d["name"] for d in extra)
              + " share the last box. Say so to the owner, or shorten the pack's outputs.",
              file=sys.stderr)

    # The return pipe carries the pack's primary result: the write-back where the pack
    # has one (the pipe then ends in the source box), otherwise the first destination's.
    primary = writeback or model["destinations"][0]
    back_label = primary["data"]
    if len(writebacks) > 1:
        # Every write-back rides the one return pipe, which ends in the source box: a
        # write-back left off it is an output the picture drops (2026-12-10: four of a
        # pack's five fell off). Each is named, the box's own system first, then in the
        # order the box names them: an unnamed first part read as no system's.
        order = {s["name"]: i for i, s in enumerate(sources)}
        rest = sorted((d for d in writebacks if d is not primary),
                      key=lambda d: order.get(d["name"], len(order)))
        def named(d):
            return f"{d['name']}: {d['data']}" if d["data"] else d["name"]
        back_label = "; ".join(named(d) for d in [primary] + rest)

    boxes = [{"name": model["app"]["name"],
              "note": model["app"]["line"] if notes_on else None},
             {"name": model["engine"]["name"],
              "note": model["engine"]["line"] if notes_on else None}]
    # An engine the pack does not host stands under the platform box, never inside it
    # (architecture-diagram.md): the box then holds the app alone.
    outside = boxes.pop() if model["engine"].get("outside") else None
    if outside:
        outside["role"] = "engine"
    platform_label = "<br>".join(
        html.escape(part) for part in
        (model["platform"]["label"], ", ".join(model["platform"]["services"])) if part
    ).replace(" ", "&nbsp;").replace(",&nbsp;", ", ")   # a service name never breaks across lines; the list breaks between names

    return {
        "source": source,
        "destinations": destinations,
        "to_dest": bool(piped is not None and len(only_receive) <= MAX_DEST_BOXES),   # the arrow back ends at its own box
        "to_platform_label": sources[0]["data"],
        "from_platform_label": back_label,
        "platform": {"label": platform_label, "boxes": boxes, "outside": outside},
        "engine_out": bool(outside),
    }


# ---------------------------------------------------------------------------
# Render QA: word budgets, PDF, page count
# ---------------------------------------------------------------------------
# Measurement is region-scoped: first cut the page into its five regions, then match blocks
# inside one region only. A page-wide regex leaks across regions (the pitch column's bullet
# pattern also matches the sell card's) and reports counts nobody can act on.
REGIONS = {
    "pitch-left": r'<div class="pitch-left">(.*?)</div>\s*</section>|<div class="pitch-left">(.*?)<aside',
    "sell": r'<aside class="sell-card">(.*?)</aside>',
    "hero": r'<header class="hero">(.*?)</header>',
    "proof": r'<section class="proof">(.*?)</section>',
    "packages": r'<section class="packages">(.*?)</section>',
    "cta": r'<footer class="cta">(.*?)</footer>',
}

BLOCK_PATTERNS = [
    ("hero.h1", "hero", r"<h1>(.*?)</h1>"),
    ("hero.h1-sub", "hero", r'<div class="h1-sub">(.*?)</div>'),
    ("hero.sub", "hero", r'<p class="sub">(.*?)</p>'),
    ("problem.para", "pitch-left", r'<h2 class="sec">(?!The solution)[^<]*</h2>\s*<p>(.*?)</p>'),
    ("problem.bullets", "pitch-left", r'<ul class="dash">(.*?)</ul>'),
    ("solution.heading", "pitch-left", r'<h2 class="sec">(The solution.*?)</h2>'),
    ("solution.chips", "pitch-left", r'<div class="kpis">(.*?)</div>\s*<p>'),
    ("solution.para", "pitch-left", r'<h2 class="sec">The solution[^<]*</h2>\s*(?:<div class="kpis">.*?</div>\s*)?<p>(.*?)</p>'),   # with or without the chips
    ("data-flow", "pitch-left", r'<div class="arch(?: [\w-]+)*">(.*)'),
    ("sell.bullets", "sell", r'<ul class="dash">(.*?)</ul>'),
    ("sell.chips", "sell", r'<div class="(?:chips|vert-lines)">(.*)'),
    ("proof.story", "proof", r'<div class="proof-head">.*?<p>(.*?)</p>'),
    ("proof.stats", "proof", r'<div class="stats">(.*?)<p class="caveat">|<div class="stats">(.*)'),
    ("proof.caveat", "proof", r'<p class="caveat">(.*?)</p>'),
    ("packages.table", "packages", r'(<table class="pk">.*?</table>)'),
    ("packages.notes", "packages", r'<div class="pk-notes">(.*?)</div>'),
    ("disclaimer", "disclaimer", r'<p class="disclaimer">(.*?)</p>'),
    ("cta.q", "cta", r'<div class="q">(.*?)</div>'),
    ("cta.a", "cta", r'<div class="a">(.*?)</div>'),
]


def _words(fragment: str) -> int:
    text = html.unescape(re.sub(r"<[^>]+>", " ", fragment or ""))
    return len([w for w in text.split() if re.search(r"[\w€$£%+~]", w)])


def _first(pattern: str, text: str) -> str:
    match = re.search(pattern, text, re.S)
    return next((g for g in match.groups() if g), "") if match else ""


def measure(rendered: str) -> list[tuple[str, int, int]]:
    body = re.sub(r"<svg.*?</svg>", "", rendered.split("<body>", 1)[-1], flags=re.S)
    regions = {name: _first(pattern, body) for name, pattern in REGIONS.items()}
    # the pitch column ends where the sell card starts
    regions["pitch-left"] = regions["pitch-left"].split("<aside")[0]
    # the disclaimer sits inside .pk-notes; measure it once, as itself, not again as part of the row
    regions["disclaimer"] = regions["packages"]
    regions["packages"] = re.sub(r'<p class="disclaimer">.*?</p>', "", regions["packages"], flags=re.S)
    measured, total = [], 0
    for name, region, pattern in BLOCK_PATTERNS:
        count = sum(_words(m if isinstance(m, str) else next((g for g in m if g), ""))
                    for m in re.findall(pattern, regions.get(region, ""), re.S))
        total += count
        measured.append((name, count, BUDGETS.get(name, 0)))
    measured.append(("PAGE TOTAL", total, BUDGETS["PAGE TOTAL"]))
    return measured


def find_chrome() -> str | None:
    """CHROME_BIN, then the macOS and Windows default install paths, then PATH. A CHROME_BIN that
    is not runnable falls through with a warning rather than failing the build with a
    FileNotFoundError."""
    override = os.environ.get("CHROME_BIN")
    if override:
        if os.access(override, os.X_OK):
            return override
        print(f"build_one_pager: CHROME_BIN={override} is not executable; looking elsewhere", file=sys.stderr)
    defaults = ["/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
                "C:/Program Files/Google/Chrome/Application/chrome.exe",
                "C:/Program Files (x86)/Google/Chrome/Application/chrome.exe"]
    if os.environ.get("LOCALAPPDATA"):            # a per-user Chrome install on Windows
        defaults.append(os.path.join(os.environ["LOCALAPPDATA"], "Google", "Chrome",
                                     "Application", "chrome.exe"))
    for default in defaults:
        if Path(default).exists():
            return default
    for name in ("google-chrome", "google-chrome-stable", "chromium", "chromium-browser"):
        found = shutil.which(name)
        if found:
            return found
    for extra in ("/Applications/Chromium.app/Contents/MacOS/Chromium",
                  "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge"):
        if Path(extra).exists():
            return extra
    return None


def print_pdf(chrome: str, html_path: Path, pdf_path: Path, timeout: int = 90) -> None:
    """Print the page with headless Chrome.

    Chrome writes the PDF and then, on macOS, often lingers instead of exiting. So poll for the
    file to appear and stop growing, then stop the process -- waiting on exit can hang for minutes.
    """
    if pdf_path.exists():
        pdf_path.unlink()
    with tempfile.TemporaryDirectory(prefix="one-pager-chrome-") as profile:
        cmd = [chrome, "--headless", f"--print-to-pdf={pdf_path}", "--no-pdf-header-footer",
               "--disable-gpu", "--no-sandbox", "--no-first-run", "--no-default-browser-check",
               "--disable-extensions", "--disable-sync", f"--user-data-dir={profile}",
               "--run-all-compositor-stages-before-draw", "--virtual-time-budget=6000",
               html_path.as_uri()]
        try:
            proc = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
        except OSError as err:
            raise SpecError(f"could not run {chrome}: {err}") from err
        deadline, last_size = time.monotonic() + timeout, -1
        try:
            while time.monotonic() < deadline:
                if proc.poll() is not None:
                    break
                size = pdf_path.stat().st_size if pdf_path.exists() else -1
                if size > 0 and size == last_size:
                    break                       # written and stable -> done
                last_size = size
                time.sleep(0.4)
        finally:
            if proc.poll() is None:
                proc.terminate()
                try:
                    proc.wait(timeout=10)
                except subprocess.TimeoutExpired:
                    proc.kill()
            stderr = (proc.stderr.read() if proc.stderr else "") or ""
    if not pdf_path.exists() or pdf_path.stat().st_size == 0:
        raise SpecError("headless Chrome produced no PDF:\n" + (stderr.strip()[-1200:] or "no output"))


def page_report(pdf_path: Path):
    try:
        from pypdf import PdfReader
    except ImportError:
        return None, None
    reader = PdfReader(str(pdf_path))
    box = reader.pages[0].mediabox
    return len(reader.pages), (round(float(box.width), 2), round(float(box.height), 2))


def ensure_stamp_meta(rendered: str, stamp: str) -> str:
    """The shipped template carries <meta name="pack-spec">; a --template that does not gets it
    after its <head>, so every one-pager says which spec it was built from."""
    if STAMP_META.search(rendered):
        return rendered
    head = re.search(r"<head\b[^>]*>", rendered, re.IGNORECASE)
    if not head:
        print("build_one_pager: the template has no <head> -- the HTML carries no spec stamp",
              file=sys.stderr)
        return rendered
    tag = f'\n<meta name="pack-spec" content="{html.escape(stamp, quote=True)}">'
    return rendered[:head.end()] + tag + rendered[head.end():]


def stamp_pdf(pdf_path: Path, stamp: str) -> bool:
    """Write the spec stamp into the printed PDF's metadata as /PackSpec, keeping Chrome's own.

    Runs after the page count. Without pypdf the PDF goes unstamped with one note on stderr;
    the HTML twin carries the stamp either way.
    """
    try:
        from pypdf import PdfReader, PdfWriter
    except ImportError:
        print("build_one_pager: pypdf is not installed -- the PDF carries no spec stamp "
              "(the HTML does)", file=sys.stderr)
        return False
    tmp = pdf_path.with_name(pdf_path.name + ".stamping")
    try:
        writer = PdfWriter(clone_from=PdfReader(str(pdf_path)))
        writer.add_metadata({"/PackSpec": stamp})
        with open(tmp, "wb") as fh:
            writer.write(fh)
        os.replace(tmp, pdf_path)
    except Exception as err:                    # noqa: BLE001 - say so; the build itself stands
        tmp.unlink(missing_ok=True)
        print(f"build_one_pager: could not write the spec stamp into the PDF ({err}); "
              f"the HTML carries it", file=sys.stderr)
        return False
    return True


# ---------------------------------------------------------------------------
def main(argv=None) -> int:
    parser = argparse.ArgumentParser(
        prog="build_one_pager.py",
        description="Build the sales one-pager (HTML -> one A4 PDF) from a pack spec.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="Exit codes: 0 ok | 1 spec error | 2 clearance violation | 3 more than one page | 4 no Chrome.",
    )
    parser.add_argument("spec", type=Path, help="path to packs/<slug>/pack-spec.md")
    parser.add_argument("--out", type=Path, required=True, help="output directory (created if missing)")
    parser.add_argument("--channel", choices=CHANNELS, default="partner_print",
                        help="naming, attribution and contact rules to apply (default: partner_print)")
    parser.add_argument("--hero", type=Path, default=None,
                        help="hero image; embedded as a data: URI. Omitted -> the hero renders without a photo.")
    parser.add_argument("--template", type=Path, default=TEMPLATE, help="override the HTML template")
    parser.add_argument("--no-pdf", action="store_true", help="write the HTML only; skip Chrome and the page check")
    args = parser.parse_args(argv)

    if not args.spec.exists():
        print(f"build_one_pager: no such spec: {args.spec}", file=sys.stderr)
        return 1
    if args.hero and not args.hero.exists():
        print(f"build_one_pager: no such hero image: {args.hero}", file=sys.stderr)
        return 1

    try:
        spec, _lines = packspec.load(args.spec)
    except packspec.SpecError as err:
        print(f"build_one_pager: the spec does not parse: {err}", file=sys.stderr)
        return 1

    global SPEC_DIR

    SPEC_DIR = Path(args.spec).resolve().parent
    built_from = spec_stamp.stamp(args.spec)    # which spec this page reflects (CON006 / CON007)
    try:
        context, forbidden = build_context(spec, args.channel, args.hero)
        context["spec_stamp"] = built_from
        rendered = ensure_stamp_meta(render(args.template.read_text(encoding="utf-8"), context),
                                     built_from)
    except SpecError as err:
        print(f"build_one_pager: {err}", file=sys.stderr)
        return 1

    args.out.mkdir(parents=True, exist_ok=True)
    slug = dig(spec, "meta.slug", "pack")
    stem = f"{slug}-one-pager-{args.channel}"
    html_path = args.out / f"{stem}.html"
    html_path.write_text(rendered, encoding="utf-8")
    print(f"HTML  {html_path}  ({len(rendered) // 1024} KB)")
    print(f"      spec stamp: {built_from}")

    # clearance guard: a name this channel may not carry must not reach the page
    visible = html.unescape(re.sub(r"<[^>]+>", " ", rendered))
    leaked = [s for s in forbidden if re.search(rf"\b{re.escape(str(s))}\b", visible, re.I)]
    if leaked:
        print(f"build_one_pager: CLEARANCE -- {', '.join(leaked)} appears on the page, but "
              f"clearance.customer_name_allowed.{args.channel} is false. Use the anonymized descriptor "
              f"({dig(spec, 'clearance.anonymized_descriptor', '-')}) in one_pager.proof_story_anonymized "
              f"and in kpis[].attribution.otherwise.", file=sys.stderr)
        return 2

    measured = measure(rendered)
    over = [(n, c, b) for n, c, b in measured if b and c > b and n != "PAGE TOTAL"]

    if args.no_pdf:
        _print_budget(measured)
        return 0

    chrome = find_chrome()
    if not chrome:
        print("build_one_pager: no Chrome/Chromium found -- set CHROME_BIN, or install Google Chrome. "
              "The HTML is written but the one-page rule was NOT verified.", file=sys.stderr)
        return 4

    pdf_path = args.out / f"{stem}.pdf"
    try:
        print_pdf(chrome, html_path, pdf_path)
    except SpecError as err:
        print(f"build_one_pager: {err}", file=sys.stderr)
        return 1

    pages, size = page_report(pdf_path)
    if pages is None:
        print(f"PDF   {pdf_path}  (pypdf not installed -- page count NOT verified, and the PDF "
              f"carries no spec stamp)", file=sys.stderr)
        return 4
    stamp_pdf(pdf_path, built_from)
    print(f"PDF   {pdf_path}  ({pages} page{'s' if pages != 1 else ''}, {size[0]} x {size[1]} pt)")

    if pages > 1:
        print(f"\nbuild_one_pager: the one-pager must be ONE A4 page; this render is {pages}. "
              f"Cut content and rebuild -- longest blocks first:", file=sys.stderr)
        # blocks over their budget first, then simply the biggest blocks -- when nothing is over
        # budget the page is over for layout reasons, and the cut has to come from the long blocks
        ranked = sorted([m for m in measured if m[0] != "PAGE TOTAL"],
                        key=lambda m: (max(0, m[1] - m[2]), m[1]), reverse=True)
        for name, count, budget in ranked[:8]:
            flag = "OVER" if budget and count > budget else "    "
            print(f"  {flag}  {name:<18} {count:>4} words   budget {budget}", file=sys.stderr)
        total = next(m for m in measured if m[0] == "PAGE TOTAL")
        print(f"        {'PAGE TOTAL':<18} {total[1]:>4} words   budget {total[2]} "
              f"(reference one-pager: 450)", file=sys.stderr)
        print("  Propose the cuts to the owner rather than shrinking type: the type scale is the brand.",
              file=sys.stderr)
        return 3

    if over:
        print("\nOne page, but these blocks are over their reference budget -- tighten on the next pass:")
        for name, count, budget in over:
            print(f"  {name:<18} {count:>4} words   budget {budget}")
    _print_budget(measured, only_total=True)
    return 0


def _print_budget(measured, only_total=False):
    rows = [m for m in measured if m[0] == "PAGE TOTAL"] if only_total else measured
    for name, count, budget in rows:
        mark = "OVER" if budget and count > budget else "ok"
        print(f"  {name:<18} {count:>4} words   budget {budget:>4}   {mark}")


if __name__ == "__main__":
    sys.exit(main())
