#!/usr/bin/env bash
# Tests for lint_deck.py and the deck builder.
#
#   plugins/oracle-packs/skills/build/deck/tests/test_lint_deck.sh
#   PY=.venv/bin/python plugins/oracle-packs/skills/build/deck/tests/test_lint_deck.sh
#   KEEP=1 ...                                   # leave the work dir in place
#
# The linter's budgets are measured from the exemplar deck, so the suite holds it
# to these verdicts: clean on the exemplar itself (--reference), clean on the
# exemplar builder's fixture deck, RED on a copy whose cover lost its hero picture
# (the ink-only cover the owner rejected), and red on a copy broken the five ways the
# owner's review caught — the tier eyebrow back on the cover, the retired running
# header, a numeral where an industry icon belongs, a card with rounded corners,
# and a card pushed out of its ladder row. The proof slide gets its own pass: a
# variant brief that clears the customer's name and names a logo file builds with
# the logo on slide 5 and lints clean; the same brief with no file warns instead
# of failing; and a copy with a relabelled quadrant or an emptied stat tile comes
# back red. A linter that only ever passes is not a check.
#
# Exit 0 all assertions pass · 1 an assertion failed · 2 the suite cannot run
# (no python-pptx / PyYAML — a skipped check is not a check that passed).

set -u

cd "$(dirname "$0")" || exit 2
TESTS="$PWD"
SKILL="$(cd .. && pwd)"
PY="${PY:-python3}"
PASS=0
FAIL=0
LAST=""

say()  { printf '%s\n' "$*"; }
ok()   { PASS=$((PASS + 1)); printf '  ok   %s\n' "$1"; }
bad()  { FAIL=$((FAIL + 1)); printf '  FAIL %s\n' "$1"; printf '%s\n' "$LAST" | sed 's/^/       | /'; }

run_case() {
  label="$1"; want="$2"; shift 2
  LAST="$("$@" 2>&1)"; got=$?
  if [ "$got" = "$want" ]; then ok "$label (exit $got)"; else
    bad "$label — expected exit $want, got $got"; fi
}

expect() {
  label="$1"; shift
  for text in "$@"; do
    case "$LAST" in
      *"$text"*) ok "$label mentions \"$text\"" ;;
      *) bad "$label — \"$text\" missing from the output" ;;
    esac
  done
}

if ! "$PY" -c "import yaml, pptx, PIL" >/dev/null 2>&1; then
  say "test_lint_deck: $PY has no pyyaml / python-pptx / Pillow, so the suite"
  say "  cannot run.  python3 -m venv .venv \\"
  say "    && .venv/bin/pip install -r plugins/oracle-packs/requirements.txt"
  say "  then: PY=.venv/bin/python $0"
  exit 2
fi

WORK="$(mktemp -d "${TMPDIR:-/tmp}/deck-tests.XXXXXX")" || exit 2
trap '[ -n "${KEEP:-}" ] || rm -rf "$WORK"' EXIT
say "test_lint_deck: work dir $WORK"

SPEC="$TESTS/fixture-pack-spec.md"
EXEMPLAR="$SKILL/assets/exemplar/wfo-sales-deck.pptx"

# The one spec loader (shared/tools/packspec.py): the plugin's own.
SHARED_TOOLS="$(cd "$SKILL/../../../shared/tools" 2>/dev/null && pwd)"
[ -f "$SHARED_TOOLS/packspec.py" ] || { say "test_lint_deck: shared/tools/packspec.py not found"; exit 2; }
DECK="$WORK/v2/workforce-optimization-sales-deck.pptx"

say ""
say "the reference the budgets are measured from"
run_case "the exemplar deck passes its own checks" 0 \
  "$PY" "$SKILL/tools/lint_deck.py" "$EXEMPLAR" --reference
expect "reference mode" "the running header is not checked"

say ""
say "build_deck_v2.py (the builder the skill uses)"
run_case "the fixture builds with no box overflowing" 0 \
  "$PY" "$SKILL/tools/build_deck_v2.py" "$SPEC" --out "$WORK/v2" --channel partner_print
expect "the build" "10 slides from the exemplar" "architecture diagram"
run_case "the built deck is clean" 0 \
  "$PY" "$SKILL/tools/lint_deck.py" "$DECK" --spec "$SPEC" --channel partner_print
expect "the built deck" "the cover's hero"

say ""
say "a cover with no hero picture"
# The reference's cover layout carries the family's hero picture. A copy whose cover
# has lost it is exactly the ink-only cover the owner rejected: it must come back red.
"$PY" - "$DECK" "$WORK/no-hero.pptx" <<'PYNOHERO'
import sys
from pptx import Presentation
prs = Presentation(sys.argv[1])
cover = prs.slides[0]
for sp in list(cover.slide_layout.shapes) + list(cover.shapes):
    if sp.shape_type is not None and "PICTURE" in str(sp.shape_type):
        sp._element.getparent().remove(sp._element)
prs.save(sys.argv[2])
PYNOHERO
run_case "a cover with no hero fails" 1 \
  "$PY" "$SKILL/tools/lint_deck.py" "$WORK/no-hero.pptx" --spec "$SPEC" --channel partner_print
expect "the hero-less cover" "the cover has no hero picture" "build with the exemplar"

# --- break it the four ways the owner's review caught ------------------------
"$PY" - "$DECK" "$WORK/broken.pptx" <<'PYBREAK'
import sys
from pptx import Presentation
from pptx.util import Emu, Pt
from pptx.enum.shapes import MSO_SHAPE
from pptx.oxml.ns import qn

src, dst = sys.argv[1], sys.argv[2]
prs = Presentation(src)
slides = list(prs.slides)

# 1. the tier eyebrow back on the cover
tb = slides[0].shapes.add_textbox(Emu(502920), Emu(1325880), Emu(7315200), Emu(256032))
run = tb.text_frame.paragraphs[0].add_run()
run.text = "PoV Jumpstart · Integration · Scaling"
run.font.size = Pt(11.5)
run.font.name = "Replica LL TT"

# 2. the retired running header on slide 2
for ph in slides[1].placeholders:
    if ph.placeholder_format.idx == 34:
        ph.text_frame.text = "OCI AI Accelerators — Workforce optimization"
        break

# 3. a numeral where an industry icon belongs
tb = slides[2].shapes.add_textbox(Emu(457200), Emu(2286000), Emu(457200), Emu(457200))
tb.text_frame.text = "3"

# 4. a card with rounded corners, on the use-case slide the review flagged
card = slides[1].shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Emu(457200),
                                  Emu(4572000), Emu(2743200), Emu(1143000))
geom = card._element.find(".//" + qn("a:prstGeom"))
avLst = geom.find(qn("a:avLst"))
gd = avLst.makeelement(qn("a:gd"), {"name": "adj", "fmla": "val 50000"})
avLst.append(gd)

# 5. a card pushed out of its row on the technology-stack slide
s7 = slides[6]
rows = [sp for sp in s7.shapes if sp.shape_type == 1 and sp.width / 914400 >= 9.0
        and sp.height / 914400 >= 0.5]
top_row = min(rows, key=lambda r: r.top)
cards = [sp for sp in s7.shapes if sp.shape_type == 1 and 3.0 <= sp.width / 914400 <= 4.5
         and top_row.top <= sp.top + sp.height / 2 <= top_row.top + top_row.height]
cards[0].top = Emu(cards[0].top - 182880)   # 0.2 in up: over the band's edge

prs.save(dst)
print("broke the cover, the header, an industry card, a use-case card and a ladder card")
PYBREAK
[ $? -eq 0 ] || { say "test_lint_deck: could not build the broken copy"; exit 2; }

say ""
say "the five defects come back red"
run_case "the broken copy is caught" 1 \
  "$PY" "$SKILL/tools/lint_deck.py" "$WORK/broken.pptx" --spec "$SPEC" \
  --channel partner_print
expect "the broken copy" "a cover has no tier line" \
  "slide 2: the running header should read" \
  "where its industry's icon belongs" \
  "rounded corners" \
  "sticks out of its row"

# --- the proof slide: the delivered case, in the reference's composition ------
# The default fixture clears nothing, so its proof slide carries no logo and the
# linter has just passed that half of the rule. This variant is the other half:
# the customer's name cleared for the printed channel, a logo file, and the
# delivered case written with {Customer} where the name goes. The logo here is
# the SoftServe wordmark standing in for a customer's mark — this repo carries no
# real customer logo, and the point under test is that a picture reaches slide 5.
say ""
say "the proof slide — the delivered case, the logo, the four labels, three tiles"

VSPEC="$WORK/variant/pack-spec.md"
LOGO="$SKILL/../feature-list/assets/softserve-wordmark-ink.png"
mkdir -p "$WORK/variant" "$WORK/variant-nologo"
"$PY" - "$SPEC" "$VSPEC" "$LOGO" "$SHARED_TOOLS" <<'PYVARIANT'
import sys

src, dst, logo = sys.argv[1], sys.argv[2], sys.argv[3]
sys.path.insert(0, sys.argv[4])
import packspec
spec = packspec.load(src)[0]

spec["clearance"]["customer_name_allowed"]["partner_print"] = True
se = spec["meta"]["source_engagement"]
se["customer"] = "Northwind Appliances"          # fictional: no real customer is named in this repo
se["context"] = (
    "{Customer} dispatch about 900 engineers across three markets from a dozen planning "
    "desks. Zones, skills, working days and absences were maintained by hand in "
    "spreadsheets, and a region's four-week plan took two senior planners about two days "
    "to rebuild.")
se["delivered"] = (
    "A proof of value at {Customer}, on their own field-service data: zone and technician "
    "allocation computed by a GPU solver, reviewed on a live map by their own dispatchers, "
    "and exported to their field-service system. Three markets, one rule set, file-based "
    "import.")
spec["packages"]["value_for_partner"] = (
    "Recurring OCI GPU consumption under every optimization run, and an NVIDIA cuOpt "
    "attach on an Oracle field-service account. The same shape resells to any operator "
    "planning a mobile workforce.")
spec["packages"]["value_for_client"] = (
    "Planners review a plan instead of building one, and a new region opens without a "
    "senior planner's year of local knowledge. Capacity that was lost to uneven "
    "allocation goes back into the working day.")
spec["problem_solution"]["reframe_question"] = "What if dispatchers reviewed the plan?"
spec.setdefault("deck", {}).setdefault("images", {})["customer_logo"] = logo
spec["kpis"][0]["attribution"]["named_when_allowed"] = \
    "the proof of value at Northwind Appliances"

problems = packspec.roundtrip_problems(spec, dst)
if problems:
    sys.exit(problems[0])
with open(dst, "w", encoding="utf-8") as fh:
    fh.write(packspec.dump(spec))
print("wrote the variant brief: the name cleared, a logo file, the delivered case")
PYVARIANT
[ $? -eq 0 ] || { say "test_lint_deck: could not write the variant brief"; exit 2; }

cat > "$WORK/proof_pictures.py" <<'PYPICS'
import sys
from pptx import Presentation


def walk(shapes):
    for sp in shapes:
        yield sp
        if sp.__class__.__name__ == "GroupShape":
            yield from walk(sp.shapes)


slide = list(Presentation(sys.argv[1]).slides)[4]
pics = [sp for sp in walk(slide.shapes)
        if sp.shape_type is not None and "PICTURE" in str(sp.shape_type)]
print("pictures on the proof slide: %d" % len(pics))
PYPICS

VDECK="$WORK/v2-logo/workforce-optimization-sales-deck.pptx"
run_case "the variant builds" 0 \
  "$PY" "$SKILL/tools/build_deck_v2.py" "$VSPEC" --out "$WORK/v2-logo" --channel partner_print
run_case "the logo reached the proof slide" 0 "$PY" "$WORK/proof_pictures.py" "$VDECK"
expect "the variant build" "pictures on the proof slide: 1"
run_case "the variant deck is clean" 0 \
  "$PY" "$SKILL/tools/lint_deck.py" "$VDECK" --spec "$VSPEC" --channel partner_print

# Cleared, but no file given: a warning naming what is missing, not a failure.
NSPEC="$WORK/variant-nologo/pack-spec.md"
"$PY" - "$VSPEC" "$NSPEC" "$SHARED_TOOLS" <<'PYNOLOGO'
import sys
sys.path.insert(0, sys.argv[3])
import packspec
spec = packspec.load(sys.argv[1])[0]
spec["deck"]["images"].pop("customer_logo", None)
problems = packspec.roundtrip_problems(spec, sys.argv[2])
if problems:
    sys.exit(problems[0])
with open(sys.argv[2], "w", encoding="utf-8") as fh:
    fh.write(packspec.dump(spec))
print("wrote the same brief with no logo file")
PYNOLOGO
NDECK="$WORK/v2-nologo/workforce-optimization-sales-deck.pptx"
run_case "the same brief with no logo file builds" 0 \
  "$PY" "$SKILL/tools/build_deck_v2.py" "$NSPEC" --out "$WORK/v2-nologo" --channel partner_print
run_case "a cleared name with no logo file is a warning, not a failure" 0 \
  "$PY" "$SKILL/tools/lint_deck.py" "$NDECK" --spec "$NSPEC" --channel partner_print
expect "the missing logo" \
  "the customer's name is cleared for this audience but no logo file was given"

# Two slides sharing one speaker-notes page: what a cloned slide that keeps its
# source's notes link produces. PowerPoint asks to repair such a file on opening
# (found 2026-12-09 on every deck built until then), so the linter must stop it.
run_case "no slide of the built deck shares a notes page" 0 \
  "$PY" - "$DECK" <<'PYNOTES'
import sys
from pptx import Presentation
seen = {}
for i, s in enumerate(Presentation(sys.argv[1]).slides, 1):
    for rel in s.part.rels.values():
        if rel.reltype.endswith("/notesSlide"):
            seen.setdefault(str(rel._target.partname), []).append(i)
shared = {k: v for k, v in seen.items() if len(v) > 1}
if shared:
    sys.exit("shared notes pages: %s" % shared)
PYNOTES
"$PY" - "$DECK" "$WORK/shared-notes.pptx" <<'PYSHARE'
import sys
from pptx import Presentation
from pptx.opc.constants import RELATIONSHIP_TYPE as RT

src, dst = sys.argv[1], sys.argv[2]
prs = Presentation(src)
slides = list(prs.slides)
owner = next(s for s in slides if s.has_notes_slide)
other = next(s for s in slides if s is not owner and not s.has_notes_slide)
other.part.relate_to(owner.notes_slide.part, RT.NOTES_SLIDE)
prs.save(dst)
print("made two slides share one notes page")
PYSHARE
run_case "two slides sharing a notes page come back red" 1 \
  "$PY" "$SKILL/tools/lint_deck.py" "$WORK/shared-notes.pptx" --spec "$SPEC" --channel partner_print
expect "the shared notes page" "share one speaker-notes page"

# A logo of another shape, and a row whose levels are not the columns' defaults.
# The slot was drawn for the reference's wide wordmark: a squarer mark must keep its
# own shape, never stretch. And the marks in the package tables follow the brief's
# level per row (`capability_handling[].levels`), the same cell the one-pager draws:
# a row the brief marks "none" must not carry the column's default mark.
LSPEC="$WORK/levels/pack-spec.md"
mkdir -p "$WORK/levels"
"$PY" - "$VSPEC" "$LSPEC" "$SHARED_TOOLS" "$WORK/square-logo.png" <<'PYLEVELS'
import sys
from PIL import Image
sys.path.insert(0, sys.argv[3])
import packspec
Image.new("RGBA", (400, 300), (20, 20, 20, 255)).save(sys.argv[4])
spec = packspec.load(sys.argv[1])[0]
spec["deck"]["images"]["customer_logo"] = sys.argv[4]
spec["packages"]["capability_handling"][0]["levels"] = {
    "pov": "included", "integration": "none", "scaling": "advanced"}
problems = packspec.roundtrip_problems(spec, sys.argv[2])
if problems:
    sys.exit(problems[0])
with open(sys.argv[2], "w", encoding="utf-8") as fh:
    fh.write(packspec.dump(spec))
print("wrote a brief with a 4:3 logo and one row's own levels")
PYLEVELS
[ $? -eq 0 ] || { say "test_lint_deck: could not write the levels brief"; exit 2; }
LDECK="$WORK/v2-levels/workforce-optimization-sales-deck.pptx"
run_case "the brief with a 4:3 logo and its own levels builds" 0 \
  "$PY" "$SKILL/tools/build_deck_v2.py" "$LSPEC" --out "$WORK/v2-levels" --channel partner_print
run_case "the logo keeps its shape and the marks follow the levels" 0 \
  "$PY" - "$LDECK" <<'PYREAD'
import sys
from pptx import Presentation
slides = list(Presentation(sys.argv[1]).slides)
for n in (3, 4):                                   # today -> tomorrow, proof
    pics = [sp for sp in slides[n].shapes if "PICTURE" in str(sp.shape_type)]
    logo = min(pics, key=lambda sp: sp.top + sp.left)
    ratio = logo.width / logo.height
    if abs(ratio - 400 / 300) > 0.03:
        sys.exit("slide %d: the 4:3 logo is drawn %.2f:1" % (n + 1, ratio))
for n in (8, 9):                                   # the two package tables
    table = next(sp.table for sp in slides[n].shapes if sp.has_table)
    row = next(r for r in table.rows if r.cells[1].text.strip()[:1] in "◐●—"
               and r.cells[0].text.strip())
    marks = [c.text.strip().split()[0] for c in list(row.cells)[1:4]]
    if marks != ["●", "—", "●●"]:
        sys.exit("slide %d: the first capability row is marked %s" % (n + 1, marks))
print("logo 4:3 on both slides; marks ● — ●● on both tables")
PYREAD
expect "the levels deck" "marks ● — ●● on both tables"
run_case "the levels deck is clean" 0 \
  "$PY" "$SKILL/tools/lint_deck.py" "$LDECK" --spec "$LSPEC" --channel partner_print

# Three lines the builder used to write on its own, whatever the brief said: the
# application card's "Pre-built and reusable" lead (untrue while a pack's first
# engagement is still in delivery: the layer's `label` replaces it), a dash inside the
# architecture subline's review caption, and an indicative duration with no mark
# beside a marked indicative price. And a package line too long for its one-line caption
# is cut at a clause: never mid-phrase, never left on a comma.
WSPEC="$WORK/words/pack-spec.md"
mkdir -p "$WORK/words"
"$PY" - "$VSPEC" "$WSPEC" "$SHARED_TOOLS" <<'PYWORDS'
import sys
sys.path.insert(0, sys.argv[3])
import packspec
spec = packspec.load(sys.argv[1])[0]
for layer in spec["architecture"]["stack"]:      # the card's row is set by the layout, not a name
    layer["label"] = "Reusable"
tier = spec["packages"]["tiers"][1]
tier["duration_weeks"] = dict(tier.get("duration_weeks") or {"min": 12, "max": 20}, status="indicative")
tier["scope_line"] = "Live feeds, today's quotes and team capacity beside the history, access by team."
for step in spec["workflow"]["steps"]:           # short enough to ride the subline whole
    if step.get("failure_path") or step.get("human_in_the_loop"):
        step["failure_path"] = "Where a planner disagrees, the plan returns."
problems = packspec.roundtrip_problems(spec, sys.argv[2])
if problems:
    sys.exit(problems[0])
with open(sys.argv[2], "w", encoding="utf-8") as fh:
    fh.write(packspec.dump(spec))
print("wrote a brief with its own lead, an indicative duration and a review line")
PYWORDS
[ $? -eq 0 ] || { say "test_lint_deck: could not write the words brief"; exit 2; }
WDECK="$WORK/v2-words/workforce-optimization-sales-deck.pptx"
run_case "the brief with its own lead and an indicative duration builds" 0 \
  "$PY" "$SKILL/tools/build_deck_v2.py" "$WSPEC" --out "$WORK/v2-words" --channel partner_print
run_case "the deck prints the brief's lead, the duration's mark and a caption with no dash" 0 \
  "$PY" - "$WDECK" <<'PYREADWORDS'
import sys
from pptx import Presentation
slides = list(Presentation(sys.argv[1]).slides)
def texts(slide):
    out = []
    for sp in slide.shapes:
        if sp.has_text_frame:
            out.append(sp.text_frame.text)
        if getattr(sp, "has_table", False) and sp.has_table:
            out += [c.text for r in sp.table.rows for c in r.cells]
    return out
stack = " | ".join(texts(slides[6]))
if "Pre-built" in stack or "Reusable: " not in stack:
    sys.exit("slide 7: the application card does not carry the brief's lead")
caption = next((t for t in texts(slides[7]) if "disagrees" in t), "")
if not caption or " — " in caption or ": where a planner disagrees" not in caption:
    sys.exit("slide 8: the review caption reads %r" % caption)
timing = [t for t in texts(slides[8]) if "weeks" in t]
if not any(t.strip().endswith("*") for t in timing):
    sys.exit("slide 9: no indicative duration carries the mark: %s" % timing)
if "Live feeds, today's quotes and team capacity beside the history" not in texts(slides[5]):
    sys.exit("slide 6: a long package line is not cut at a clause: %s"
             % [t for t in texts(slides[5]) if t.startswith("Live feeds")])
print("lead from the brief; caption without a dash; indicative duration marked")
PYREADWORDS
expect "the words deck" "indicative duration marked"

# Relabel a quadrant and empty a stat tile — the two defects the owner's review
# caught on the delivered-case build, next to the missing logo.
"$PY" - "$VDECK" "$WORK/broken-proof.pptx" <<'PYBREAKPROOF'
import sys
from pptx import Presentation

src, dst = sys.argv[1], sys.argv[2]
prs = Presentation(src)
slide = list(prs.slides)[4]
E = 914400.0


def at(x, y, tol=0.25):
    near = [sp for sp in slide.shapes
            if abs(sp.left / E - x) <= tol and abs(sp.top / E - y) <= tol]
    if not near:
        raise SystemExit("no shape at %.3f, %.3f on the proof slide" % (x, y))
    return min(near, key=lambda sp: abs(sp.left / E - x) + abs(sp.top / E - y))


at(7.050, 4.750).text_frame.text = "WHY IT MATTERS"   # the reference says VALUE FOR CLIENT
at(4.778, 2.527).text_frame.text = ""                 # the middle tile's figure, emptied
prs.save(dst)
print("relabelled a quadrant and emptied a stat tile")
PYBREAKPROOF
[ $? -eq 0 ] || { say "test_lint_deck: could not break the proof slide"; exit 2; }

run_case "a relabelled quadrant and an emptied tile come back red" 1 \
  "$PY" "$SKILL/tools/lint_deck.py" "$WORK/broken-proof.pptx" --spec "$VSPEC" \
  --channel partner_print
expect "the broken proof slide" \
  "block is labelled \"WHY IT MATTERS\"" \
  "the reference labels it \"VALUE FOR CLIENT\"" \
  "stat tile 2 of 3 has no figure"

# --- the running header's separator: " · ", the executive summary's -----------
# A brief whose own header still carries " — {name}" prints with " · ", and the
# linter expects what the builder prints (one rule, the builder's).
say ""
say "a brief's dash header prints with the house separator"
DASHSPEC="$TESTS/fixture-pack-spec_v2-variability.md"
DASHDECK="$WORK/v2-dash/contract-intelligence-sales-deck.pptx"
run_case "the brief with a ' — {name}' header builds" 0 \
  "$PY" "$SKILL/tools/build_deck_v2.py" "$DASHSPEC" --out "$WORK/v2-dash" --channel partner_print
expect "the dash-header build" "printed with the house separator ' · '"
run_case "its deck lints clean against the brief" 0 \
  "$PY" "$SKILL/tools/lint_deck.py" "$DASHDECK" --spec "$DASHSPEC" --channel partner_print
run_case "the linter expects ' · ', not the brief's dash" 1 \
  "$PY" "$SKILL/tools/lint_deck.py" "$DASHDECK" \
  --header "Oracle AI & Data Solutions — Contract Intelligence" --channel partner_print

# --- the engine box, found the way the builder places it ---------------------
# An engine layer named for what it does ("Camera analysis on site") carries no
# word "engine". The linter still finds the engine by the architecture model's own
# engine names, so it checks the box instead of saying there is nothing to check;
# and a box that lost the product's name comes back red.
say ""
say "an engine layer whose name carries no \"engine\""
ESPEC="$WORK/engine-name/pack-spec.md"
mkdir -p "$WORK/engine-name"
"$PY" - "$SPEC" "$ESPEC" "$SHARED_TOOLS" <<'PYENGINE'
import sys
sys.path.insert(0, sys.argv[3])
import packspec
import build_diagram
spec = packspec.load(sys.argv[1])[0]
layer = build_diagram.engine_layer(spec)
layer["layer"] = "Route planning on site"
if "engine" in str(layer["layer"]).lower():
    sys.exit("the renamed layer still says engine")
problems = packspec.roundtrip_problems(spec, sys.argv[2])
if problems:
    sys.exit(problems[0])
with open(sys.argv[2], "w", encoding="utf-8") as fh:
    fh.write(packspec.dump(spec))
print("wrote a brief whose engine layer is called 'Route planning on site'")
PYENGINE
[ $? -eq 0 ] || { say "test_lint_deck: could not write the engine-name brief"; exit 2; }
EDECK="$WORK/v2-engine/workforce-optimization-sales-deck.pptx"
run_case "the brief with a renamed engine layer builds" 0 \
  "$PY" "$SKILL/tools/build_deck_v2.py" "$ESPEC" --out "$WORK/v2-engine" --channel partner_print
run_case "its deck lints clean" 0 \
  "$PY" "$SKILL/tools/lint_deck.py" "$EDECK" --spec "$ESPEC" --channel partner_print
case "$LAST" in
  *"names no product for the engine layer"*) bad "the linter lost the engine of a layer named without \"engine\"" ;;
  *) ok "the linter finds the engine of a layer named without \"engine\"" ;;
esac
"$PY" - "$EDECK" "$WORK/engine-unnamed.pptx" <<'PYUNNAME'
import sys
from pptx import Presentation
prs = Presentation(sys.argv[1])
slide = list(prs.slides)[7]
def walk(shapes):
    for sp in shapes:
        yield sp
        if sp.__class__.__name__ == "GroupShape":
            yield from walk(sp.shapes)
hit = 0
for sp in walk(slide.shapes):
    if sp.has_text_frame and "cuOpt" in sp.text_frame.text:
        sp.text_frame.text = "Optimization solver"
        hit += 1
if not hit:
    sys.exit("no engine box naming cuOpt on slide 8")
prs.save(sys.argv[2])
print("emptied the engine box of its product name")
PYUNNAME
[ $? -eq 0 ] || { say "test_lint_deck: could not unname the engine box"; exit 2; }
run_case "an engine box that names no product comes back red" 1 \
  "$PY" "$SKILL/tools/lint_deck.py" "$WORK/engine-unnamed.pptx" --spec "$ESPEC" --channel partner_print
expect "the unnamed engine" "the engine box names no product"

run_case "a deck that is not there is a usage error" 2 \
  "$PY" "$SKILL/tools/lint_deck.py" "$WORK/not-here.pptx" --spec "$SPEC"

say ""
if [ "$FAIL" -eq 0 ]; then
  say "test_lint_deck: $PASS passed, 0 failed"
  exit 0
fi
say "test_lint_deck: $PASS passed, $FAIL FAILED (work dir kept: $WORK)"
KEEP=1
exit 1
