#!/usr/bin/env bash
# Tests for shared/tools: lint_spec.py, lint_artifact.py, check_consistency.py, and the
# tools and builders around them — the spec loader and writer (packspec.py), the resolver,
# the pack layout (pack_paths.py, the repo's .gitignore), the spec stamp (spec_stamp.py),
# the diagram model, the listing tools.
#
#   tests/run_tests.sh                            # runs every tool through the plugin's shared/tools/py
#   PY=.venv/bin/python tests/run_tests.sh        # or through a given interpreter
#   KEEP=1 tests/run_tests.sh                     # leave the work dir in place
#
# It runs the three tools on fixtures/pack-spec.valid.md, on deliberately broken
# variants generated from it, and on the artifact fixtures, and asserts the exit code
# and the rule codes of every run.
#
# Exit 0 all assertions pass · 1 an assertion failed · 2 PyYAML is missing (the
# suite cannot run; a skipped check is not a check that passed).
#
# The broken variants are GENERATED from the valid fixture rather than committed, so
# they cannot drift from it: each loads the fixture through packspec.py, changes the
# data and writes it back through the writer. The deny-listed customer name the
# clearance tests need is read from denylist.txt instead of being committed to this
# repo. The fixture is a minimal spec valid against shared/schema/pack-spec.md;
# its engagement, figures and prices are invented and its customer is a fictional
# stand-in — no real engagement is named in this repo.

set -u

cd "$(dirname "$0")" || exit 2
TESTS="$PWD"
REPO="$(cd .. && pwd)"
PLUGIN="$REPO/plugins/oracle-packs"
TOOLS="$PLUGIN/shared/tools"
FIX="$TESTS/fixtures"
PY="${PY:-$TOOLS/py}"
PASS=0
FAIL=0
LAST=""

say()  { printf '%s\n' "$*"; }
ok()   { PASS=$((PASS + 1)); printf '  ok   %s\n' "$1"; }
bad()  { FAIL=$((FAIL + 1)); printf '  FAIL %s\n' "$1"; printf '%s\n' "$LAST" | sed 's/^/       | /'; }
# warn <line> — not a failure, but repeated just above the final report so it is seen
WARNINGS=""
warn() { WARNINGS="${WARNINGS}$1
"; printf '  %s\n' "$1"; }

# run_case <label> <expected exit> <command...>
run_case() {
  label="$1"; want="$2"; shift 2
  LAST="$("$@" 2>&1)"; got=$?
  if [ "$got" = "$want" ]; then ok "$label (exit $got)"; else
    bad "$label — expected exit $want, got $got"; fi
}

# expect <label> <CODE>... — every code must appear in the last run's output
expect() {
  label="$1"; shift
  for code in "$@"; do
    case "$LAST" in
      *"$code"*) ok "$label prints $code" ;;
      *) bad "$label — $code missing from the output" ;;
    esac
  done
}

# expect_absent <label> <CODE>...
expect_absent() {
  label="$1"; shift
  for code in "$@"; do
    case "$LAST" in
      *"$code"*) bad "$label — $code should not fire here" ;;
      *) ok "$label is silent on $code" ;;
    esac
  done
}

# ---------------------------------------------------------------- dependencies
if ! "$PY" -c "import yaml" >/dev/null 2>&1; then
  say "run_tests: PyYAML is not importable through $PY, so the suite cannot run."
  say "  shared/tools/py --check says which interpreter it found and what it lacks;"
  say "  or point PY= at an interpreter that has plugins/oracle-packs/requirements.txt."
  say ""
  say "Checking the dependency guard itself instead:"
  LAST="$("$PY" "$TOOLS/lint_spec.py" "$FIX/pack-spec.valid.md" 2>&1)"; got=$?
  [ "$got" = 2 ] && say "  ok   lint_spec exits 2 without PyYAML" \
                 || say "  FAIL lint_spec exited $got without PyYAML, expected 2"
  exit 2
fi

WORK="$(mktemp -d "${TMPDIR:-/tmp}/packlint-tests.XXXXXX")" || exit 2
trap '[ -n "${KEEP:-}" ] || rm -rf "$WORK"' EXIT
say "run_tests: work dir $WORK"

# ------------------------------------------------------ the interpreter resolver
# Every skill runs its tools as `shared/tools/py <tool>.py`. py takes the first
# interpreter that imports the five packages — $ORACLE_PACKS_PY, the root's .venv,
# the managed venv (provisioned when missing), python3 — and with none anywhere exits
# 2 with one line saying what to run, never a traceback. The failure case runs a
# copy of py whose root has no .venv, with PATH, HOME and ORACLE_PACKS_VENV pointed
# at an empty folder, an empty home and a path no venv can be created at, so no
# interpreter on this machine can leak into it.
say ""
say "the interpreter resolver"
RESOLVER="$TOOLS/py"
run_case "shared/tools/py is executable" 0 test -x "$RESOLVER"
run_case "--which resolves an interpreter" 0 "$RESOLVER" --which
WHICH="$(printf '%s\n' "$LAST" | tail -n 1)"
run_case "the interpreter --which printed runs" 0 "$WHICH" -c "import sys"
run_case "--check" 0 "$RESOLVER" --check
expect "--check" "interpreter:" PyYAML python-docx python-pptx Pillow pypdf
run_case "a broken ORACLE_PACKS_PY falls through" 0 \
  env ORACLE_PACKS_PY=/nonexistent/python "$RESOLVER" --which
expect "the fall-through" "ORACLE_PACKS_PY=/nonexistent/python"
run_case "a tool runs through it with its arguments intact" 0 \
  "$RESOLVER" -c 'import sys; sys.exit(0 if sys.argv[1:] == ["a", "b c"] else 1)' a "b c"

BARE="$WORK/bare/shared/tools"
mkdir -p "$BARE" "$WORK/empty-bin" "$WORK/empty-home"
cp "$RESOLVER" "$BARE/py"
cp "$PLUGIN/requirements.txt" "$WORK/bare/requirements.txt"
run_case "with no Python anywhere it exits 2" 2 \
  env -u ORACLE_PACKS_PY PATH="$WORK/empty-bin" HOME="$WORK/empty-home" \
      ORACLE_PACKS_VENV=/dev/null/venv "$BASH" "$BARE/py" --which
expect "no Python anywhere" "python3 -m venv /dev/null/venv" "pip install -r"
expect_absent "no Python anywhere" Traceback
run_case "and says so in one line" 0 test "$(printf '%s\n' "$LAST" | grep -c .)" -eq 1

# ---------------------------------------------------- API keys, the environment first
# The picture tools read a key from the environment variable of its name, and only on
# a Mac fall back to the Keychain entry of that name — so a key works on any machine.
# The Keychain itself is not exercised here: a locked entry can raise a dialog, and an
# unattended suite must never wait on one.
say ""
say "API keys from the environment"
VISUALS_TOOLS="$PLUGIN/skills/visuals/tools"
run_case "keychain() returns PEXELS_API_KEY from the environment" 0 \
  env PEXELS_API_KEY=test-key "$PY" -c 'import sys
sys.path.insert(0, sys.argv[1])
from visuals_common import keychain
value = keychain("PEXELS_API_KEY")
print(value)
sys.exit(0 if value == "test-key" else 1)' "$VISUALS_TOOLS"
expect "the key" "test-key"

# The contact sheet heads each row in the owner's words, never the slot's code: the
# industries by their names from the spec, the photographs by what they are for.
run_case "the contact sheet names its rows, never their codes" 0 \
  "$PY" -c 'import sys
sys.path.insert(0, sys.argv[1])
from visuals_common import slot_title
spec = {"verticals": [{"name": "Utilities"}, {"name": "Public sector"}]}
got = [slot_title("vertical:0", spec), slot_title("vertical:1", spec), slot_title("vertical:3", spec),
       slot_title("vertical:0"), slot_title("today"), slot_title("tomorrow")]
want = ["The icon for Utilities", "The icon for Public sector", "The icon for industry 4",
        "The icon for industry 1", "Before: the work today", "After: the work with the solution"]
assert got == want, got
print("row titles ok")' "$VISUALS_TOOLS"
expect "row titles" "row titles ok"

# A photo is measured on the file it downloaded, not on the listing: a copy narrower than the
# minimum is dropped, and a StockSnap photo comes through the page's Free Download at full size,
# never its 960-px preview (2026-12-10: every pack's photos so far were those previews).
run_case "a photo is measured on the file, and StockSnap comes at full size" 0 \
  "$PY" -c 'import io, os, sys, tempfile
sys.path.insert(0, sys.argv[1])
import search_photos as sp
from PIL import Image
def jpeg(w, h):
    buf = io.BytesIO()
    Image.effect_noise((w, h), 64).convert("RGB").save(buf, "JPEG", quality=75)
    return buf.getvalue()
calls = []
def fake_get(url, timeout=40):
    calls.append(("get", url))
    return jpeg(960, 640)
def fake_form(page):
    calls.append(("form", page))
    return jpeg(2400, 1600)
sp.http_get, sp.stocksnap_full = fake_get, fake_form
out = tempfile.mkdtemp()
listing = dict(title="Preview only", source="Openverse / wikimedia", source_url="https://example.org/p",
               download_url="https://example.org/p.jpg", width=5000, height=3000, creator="-")
assert sp.download(dict(listing), out, "today", "A", 1600) is None
rec = dict(listing, title="Full size", source="Openverse / stocksnap",
           source_url="https://stocksnap.io/photo/x-ABC",
           download_url="https://cdn.stocksnap.io/img-thumbs/960w/ABC.jpg")
path = sp.download(rec, out, "today", "B", 1600)
assert path and os.path.exists(path), path
assert (rec["width"], rec["height"]) == (2400, 1600), (rec["width"], rec["height"])
assert ("form", "https://stocksnap.io/photo/x-ABC") in calls, calls
assert not any(url.endswith("ABC.jpg") for _kind, url in calls), calls
print("photo size ok")' "$VISUALS_TOOLS"
expect "photo size" "photo size ok"

# ------------------------------- the feature list's page count: verified, or said so
# The page count is verified by Pages on a Mac, else by LibreOffice, and the report
# names which. With neither, the report must carry a WARNING line — a build that stays
# quiet about an unverified count is the silent degradation this guards against. The
# renderer list is patched so no real Pages or LibreOffice runs here (Pages can wait on
# an automation prompt); a stand-in `soffice` on PATH drives the real LibreOffice code
# path — its command line, the file it writes, the pypdf count.
say ""
say "build_feature_list.py — the page count, verified or said so"
FL_TOOLS="$PLUGIN/skills/build/feature-list/tools"
FL_FIX="$PLUGIN/skills/build/one-pager/tests/fixture-pack-spec.md"
run_case "with no renderer the build still writes the file" 0 \
  "$PY" -c 'import sys
sys.path.insert(0, sys.argv[1])
import build_feature_list as bfl
bfl.RENDERERS = ()
sys.exit(bfl.main([sys.argv[2], "--out", sys.argv[3]]))' "$FL_TOOLS" "$FL_FIX" "$WORK/fl-none"
expect "no renderer" "WARNING: page count NOT verified — install LibreOffice"
# The title takes the deck's " · " and the legend a colon: what the builder writes itself
# carries no em dash (the owner, 2026-12-11). The fixture's own intro still has some, which
# the lint_artifact tests below use as the brief-text case.
run_case "the builder's title and legend carry no em dash" 0 \
  "$PY" -c 'import re, sys, zipfile
xml = zipfile.ZipFile(sys.argv[1]).read("word/document.xml").decode("utf-8")
paras = ["".join(re.findall(r"<w:t[^>]*>([^<]*)</w:t>", p))
         for p in re.findall(r"<w:p[ >].*?</w:p>", xml, re.S)]
title = next(p for p in paras if p.endswith("Feature list"))
legend = next(p for p in paras if "available" in p and "roadmap:" in p)
assert title.endswith(" · Feature list"), title
assert "—" not in title + legend, legend
assert "available: provided out of the box" in legend, legend
print("title and legend ok")' "$WORK/fl-none/workforce-optimization-feature-list.docx"
expect "title and legend" "title and legend ok"
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*) say "  (the stand-in soffice is skipped on Windows: it is a shell script)" ;;
  *)
    mkdir -p "$WORK/fake-bin"
    cat > "$WORK/fake-bin/soffice" <<'EOF'
#!/bin/sh
# a stand-in for LibreOffice: checks the command line, writes a one-page PDF where soffice would
case "$*" in *"-env:UserInstallation=file:"*"--headless --convert-to pdf --outdir "*) ;;
  *) echo "unexpected soffice command line: $*" >&2; exit 3 ;; esac
out=""; last=""
while [ $# -gt 0 ]; do
  case "$1" in --outdir) out="$2"; shift 2; continue ;; esac
  last="$1"; shift
done
stem=$(basename "$last" .docx)
printf '%%PDF-1.4\n1 0 obj <</Type/Catalog/Pages 2 0 R>> endobj\n2 0 obj <</Type/Pages/Kids[3 0 R]/Count 1>> endobj\n3 0 obj <</Type/Page/Parent 2 0 R/MediaBox[0 0 595 842]>> endobj\ntrailer <</Root 1 0 R>>\n%%%%EOF\n' > "$out/$stem.pdf"
EOF
    chmod +x "$WORK/fake-bin/soffice"
    run_case "LibreOffice verifies the count where Pages is absent" 0 \
      "$PY" -c 'import os, sys
os.environ["PATH"] = sys.argv[4] + os.pathsep + os.environ.get("PATH", "")
sys.path.insert(0, sys.argv[1])
import build_feature_list as bfl
bfl.RENDERERS = tuple(r for r in bfl.RENDERERS if r[0] == "LibreOffice")
sys.exit(bfl.main([sys.argv[2], "--out", sys.argv[3]]))' "$FL_TOOLS" "$FL_FIX" "$WORK/fl-lo" "$WORK/fake-bin"
    expect "LibreOffice" "page count verified with LibreOffice: 1"
    expect_absent "LibreOffice" "WARNING"
    ;;
esac
# The Area column holds its longest word with 6pt to spare on every rung: Pages broke
# "Investigatio / n" at 1pt (2026-12-10).
run_case "the Area column leaves 6pt past its longest word" 0 \
  "$PY" -c 'import sys
sys.path.insert(0, sys.argv[1])
import build_feature_list as bfl
m = bfl.Measurer()
rows = [{"area": "Investigation"}, {"area": "Change drafting"}]
for mode, tier in (("compact", False), ("full", True), ("full", False)):
    _headers, widths = bfl.layout(mode, tier, rows, m, 7.5)
    word = m.length("Investigation", 7.5, bfl.BODY_FONT, True) * 20
    room = widths[0] - bfl.CELL_MAR["left"] - bfl.CELL_MAR["right"] - word
    assert room >= 119, (mode, tier, widths[0], round(room))
    assert sum(widths) == 10250, (mode, tier, sum(widths))
print("area column ok")' "$FL_TOOLS"
expect "area column" "area column ok"

# A compact row carries every feature's customization line, not the first one's: the
# first-only row hid the priced "built per engagement" lines (2026-12-10).
run_case "a compact row keeps each feature's customization line" 0 \
  "$PY" -c 'import sys
sys.path.insert(0, sys.argv[1])
import build_feature_list as bfl
row = lambda feature, scope: {"area": "A", "category": "C", "feature": feature, "scope": scope}
rows = [row("one", ["Reusable"]), row("two", ["Built per engagement: a connector per till"]),
        row("three", ["Reusable; thresholds set per site"]), row("four", ["Reusable"])]
[group] = bfl.compact_rows(rows)
assert group["scope"] == ["Built per engagement: a connector per till",
                          "Reusable; thresholds set per site"], group["scope"]
print("compact scope ok")' "$FL_TOOLS"
expect "compact scope" "compact scope ok"

# The first deny-list entry, used wherever a test needs a name that must not ship.
DENY_NAME="$(sed -e 's/#.*//' -e 's/^~//' -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' \
             "$TOOLS/denylist.txt" | grep -v '/' | grep -v '^$' | head -1)"
[ -n "$DENY_NAME" ] || { say "run_tests: denylist.txt has no usable entry"; exit 2; }

sed "s|__DENY__|$DENY_NAME|g" "$FIX/artifact-broken.md" > "$WORK/artifact-broken.md"
cp "$FIX/artifact-clean.md" "$FIX/artifact-inconsistent.md" "$WORK/"

# --------------------------------------------- the two broken spec variants
# Each variant is the fixture's data with a few values changed, written through the writer;
# a variant whose own round trip is not exact is refused before any lint runs on it.
"$PY" - "$TOOLS" "$FIX/pack-spec.valid.md" "$WORK" "$DENY_NAME" <<'PYGEN'
import copy, sys
sys.path.insert(0, sys.argv[1])
import packspec
spec, _ = packspec.load(sys.argv[2])
work, deny = sys.argv[3], sys.argv[4]

def swap(node, old, new):
    """The same data with `old` replaced by `new` inside every string value."""
    if isinstance(node, dict):
        return {k: swap(v, old, new) for k, v in node.items()}
    if isinstance(node, list):
        return [swap(v, old, new) for v in node]
    return node.replace(old, new) if isinstance(node, str) else node

def write(data, name):
    problems = packspec.roundtrip_problems(data, name)
    if problems:
        sys.exit("%s: %s" % (name, problems[0]))
    open("%s/%s" % (work, name), "w", encoding="utf-8").write(packspec.dump(data))

def item(items, key, value):
    return next(x for x in items if x.get(key) == value)

# Variant A — clearance and sourcing: a deny-listed name in customer-facing copy,
# a clearance channel missing, and first-order sources that are not `user:`.
a = swap(spec, "user:2026-09-18", "call-note 2026-09-18")
del a["clearance"]["customer_name_allowed"]["demo"]
a = swap(a, "Re-plan technician zones", "Re-plan %s technician zones" % deny)
a["kpis"][0]["attribution"]["otherwise"] = "proof of value at %s" % deny
write(a, "pack-spec.broken-clearance.md")

# Variant B — packages and metrics: a PoV over the hard cap, a renamed tier, a
# second metric set, an off-catalog product, an unknown roadmap id, no open_questions.
b = copy.deepcopy(spec)
item(b["packages"]["tiers"], "id", "pov")["duration_weeks"]["max"] = 12
item(b["packages"]["tiers"], "id", "scaling")["name"] = "Scale"
b["meta"]["roadmap_item_id"] = "technician-shift-scheduling"
products = b["oracle_products"]
item(products, "id", "oci-object-storage")["id"] = "oci-object-store"
# the engine pushed into oracle_products, where only Oracle products belong (SPEC018)
products.insert(products.index(item(products, "id", "oracle-fusion-field-service")),
                {"id": "nvidia-cuopt", "role": "required", "why": "the solver"})
# an off-catalog id on the stack layer, the other half of SPEC004
item(b["architecture"]["stack"], "catalog_id", "nvidia-cuopt")["catalog_id"] = "nvidia-cu-opt"
b["kpis"].append({"name": "Planning cycle time",
                  "formula": "Time from demand freeze to approved plan",
                  "baseline": "~2 days manual", "figure": "~2 h",
                  "attribution": {"otherwise": "modeled"}})
del b["open_questions"]
write(b, "pack-spec.broken-packages.md")
print("generated two broken spec variants")
PYGEN
[ $? -eq 0 ] || { say "run_tests: could not generate the broken variants"; exit 2; }

# Variant D — the metric set is proof criteria only: technical names, no `kind`, no
# `owner_role`. SPEC025/026/027 must all fire, or a pack ships acceptance criteria as
# its sales tiles (the DHL one-pager, 2026-09-23). The retired family name rides along
# in the eyebrow, where SPEC028 has to refuse it.
"$PY" - "$FIX/pack-spec.valid.md" "$WORK" "$TOOLS" <<'PYMETRICS'
import sys
src, work = sys.argv[1], sys.argv[2]
sys.path.insert(0, sys.argv[3])
import packspec
spec = packspec.load(src)[0]
spec["meta"]["eyebrow"] = "OCI AI Accelerators"
spec["kpis"] = [
    {"name": "Reviewer agreement", "formula": "Share of decisions two reviewers agree on",
     "baseline": "not measured", "figure": "> 85%", "figure_status": "pov_result",
     "attribution": {"otherwise": "proof of value"}, "caveat": "Illustrative, not contractual"},
    {"name": "Documents processed", "formula": "Documents run through the pipeline",
     "baseline": "-", "figure": "12,000", "figure_status": "pov_result",
     "attribution": {"otherwise": "proof of value"}, "caveat": "Illustrative, not contractual"},
]
problems = packspec.roundtrip_problems(spec)
if problems:
    sys.exit(problems[0])
open(work + "/pack-spec.technical-metrics.md", "w", encoding="utf-8").write(packspec.dump(spec))
print("generated the technical-metrics variant")
PYMETRICS
[ $? -eq 0 ] || { say "run_tests: could not generate the technical-metrics variant"; exit 2; }

# Variant C — a workflow of 8 steps: mechanics promoted to steps (SPEC019).
"$PY" - "$FIX/pack-spec.valid.md" "$WORK" "$TOOLS" <<'PYSTEPS'
import sys, copy
src, work = sys.argv[1], sys.argv[2]
sys.path.insert(0, sys.argv[3])
import packspec
spec = packspec.load(src)[0]
steps = spec["workflow"]["steps"]
while len(steps) < 8:
    s = copy.deepcopy(steps[-1]); s["n"] = len(steps) + 1
    s["name"] = "Mechanics promoted to a step %d" % s["n"]; steps.append(s)
problems = packspec.roundtrip_problems(spec)
if problems:
    sys.exit(problems[0])
open(work + "/pack-spec.broken-workflow.md", "w", encoding="utf-8").write(packspec.dump(spec))
print("generated the 8-step workflow variant")
PYSTEPS
[ $? -eq 0 ] || { say "run_tests: could not generate the workflow variant"; exit 2; }

# Variant E — a one-liner that names the implementation instead of the business value: the
# engine, the platform and the data architecture in the full line, a model in the short one
# (SPEC031; the owner's rule of 2026-09-29, the site checker's round 19).
"$PY" - "$FIX/pack-spec.valid.md" "$WORK" "$TOOLS" <<'PYONELINER'
import sys
src, work = sys.argv[1], sys.argv[2]
sys.path.insert(0, sys.argv[3])
import packspec
spec = packspec.load(src)[0]
spec["one_liner"]["full"] = ("Technician zones re-planned on NVIDIA cuOpt, from one governed gold "
                             "layer on Oracle OCI.")
spec["one_liner"]["short"] = "Dispatchers approve what the LLMs drafted."
problems = packspec.roundtrip_problems(spec)
if problems:
    sys.exit(problems[0])
open(work + "/pack-spec.tech-one-liner.md", "w", encoding="utf-8").write(packspec.dump(spec))
print("generated the tech one-liner variant")
PYONELINER
[ $? -eq 0 ] || { say "run_tests: could not generate the one-liner variant"; exit 2; }

# ------------------------------------------- generated .docx / .pptx artifacts
"$PY" - "$WORK" <<'PYOFFICE'
import sys, zipfile
out = sys.argv[1]
W = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
A = "http://schemas.openxmlformats.org/drawingml/2006/main"
P = "http://schemas.openxmlformats.org/presentationml/2006/main"
pw = lambda t: "<w:p><w:r><w:t>%s</w:t></w:r></w:p>" % t
pa = lambda t: "<a:p><a:r><a:t>%s</a:t></a:r></a:p>" % t
with zipfile.ZipFile(out + "/feature-list.docx", "w") as z:
    z.writestr("word/document.xml",
               '<w:document xmlns:w="%s"><w:body>%s</w:body></w:document>'
               % (W, "".join(pw(t) for t in [
                   "Workforce Optimization App",
                   "PoV Jumpstart runs 4-8 weeks on your own data.",
                   "Services from EUR 90K, indicative."])))
with zipfile.ZipFile(out + "/deck.pptx", "w") as z:
    z.writestr("ppt/slides/slide1.xml",
               '<p:sld xmlns:p="%s" xmlns:a="%s"><a:txBody>%s</a:txBody></p:sld>'
               % (P, A, "".join(pa(t) for t in ["Workforce optimization", "Quick Start tier"])))
    z.writestr("ppt/notesSlides/notesSlide1.xml",
               '<p:notes xmlns:p="%s" xmlns:a="%s"><a:txBody>%s</a:txBody></p:notes>'
               % (P, A, pa("Speaker note: the PoV runs 12 weeks.")))
print("generated feature-list.docx and deck.pptx")
PYOFFICE

CAT="$FIX/catalog.yaml"
ROAD="$FIX/roadmap.csv"
VALID="$FIX/pack-spec.valid.md"

# ------------------------------------------------------------------ lint_spec
say ""
say "lint_spec.py"
run_case "valid fixture is clean" 0 \
  "$PY" "$TOOLS/lint_spec.py" "$VALID" --catalog "$CAT" --roadmap "$ROAD"
expect "valid fixture" "17 of 17 components complete"
expect_absent "valid fixture" SPEC019 SPEC020
# the business-metric rule is silent on a set that already passes it
expect_absent "valid fixture" SPEC025 SPEC026 SPEC027 SPEC028
# and the one-liner rule on a one-liner that sells the value
expect_absent "valid fixture" SPEC031
# the site's name in sentence case, as the site sets every string since the 2026 rebrand
expect_absent "valid fixture" SPEC017
cp "$VALID" "$WORK/pack-spec.title-site.md"
"$PY" "$TOOLS/packspec.py" set "$WORK/pack-spec.title-site.md" meta.name_variants.site \
  "Workforce Optimization" >/dev/null
run_case "a Title case site name is a warning" 0 \
  "$PY" "$TOOLS/lint_spec.py" "$WORK/pack-spec.title-site.md" --catalog "$CAT" --roadmap "$ROAD"
expect "a Title case site name" SPEC017 "derives \`Workforce optimization\`"
rm -f "$WORK/pack-spec.title-site.md"

run_case "valid fixture is clean under --strict" 0 \
  "$PY" "$TOOLS/lint_spec.py" "$VALID" --catalog "$CAT" --roadmap "$ROAD" --strict

run_case "broken variant A (clearance and sourcing)" 1 \
  "$PY" "$TOOLS/lint_spec.py" "$WORK/pack-spec.broken-clearance.md" \
  --catalog "$CAT" --roadmap "$ROAD"
expect "variant A" SPEC003 SPEC010 SPEC013

run_case "broken variant B (packages and metrics)" 1 \
  "$PY" "$TOOLS/lint_spec.py" "$WORK/pack-spec.broken-packages.md" \
  --catalog "$CAT" --roadmap "$ROAD"
expect "variant B" SPEC004 SPEC005 SPEC007 SPEC008 SPEC009 SPEC011 SPEC012 SPEC014 SPEC018
expect "variant B" "architecture.stack[2].catalog_id"

run_case "broken variant C (workflow of 8 steps)" 1 \
  "$PY" "$TOOLS/lint_spec.py" "$WORK/pack-spec.broken-workflow.md" \
  --catalog "$CAT" --roadmap "$ROAD"
expect "variant C" SPEC019

run_case "broken variant D (proof criteria as the metric set)" 1 \
  "$PY" "$TOOLS/lint_spec.py" "$WORK/pack-spec.technical-metrics.md" \
  --catalog "$CAT" --roadmap "$ROAD"
expect "variant D" SPEC025 SPEC026 SPEC027 SPEC028
expect "variant D" "no business metric in the set" "Oracle AI & Data Solutions"

run_case "broken variant E (a one-liner that names the implementation)" 1 \
  "$PY" "$TOOLS/lint_spec.py" "$WORK/pack-spec.tech-one-liner.md" \
  --catalog "$CAT" --roadmap "$ROAD"
expect "variant E" "SPEC031 one_liner.full names the implementation" \
  "SPEC031 one_liner.short names the implementation"
expect "variant E" '(`NVIDIA`, `cuOpt`, `gold layer`, `Oracle`, `OCI`)' '(`LLMs`)'

# The words are matched as the site's checker matches them: any case, on word boundaries,
# plural allowed — never inside another word ("storage" is not "rag", "capital" not "api").
run_case "the implementation words: word-bounded, any case, plural allowed" 0 \
  "$PY" -c 'import sys
sys.path.insert(0, sys.argv[1])
import lint_spec as L
cases = [
    ("Capital tied up in storage, vectoring the budget", []),
    ("Runs on GPUs behind two APIs", ["GPUs", "APIs"]),
    ("An Oracle-native plan, and Oracle again", ["Oracle"]),
    ("AI-Q answers from the semantic layer", ["AI-Q", "semantic layer"]),
    ("A replacement paid for only when the rules require one", []),
]
bad = ["%r gives %r, not %r" % (t, L.implementation_terms(t), w)
       for t, w in cases if L.implementation_terms(t) != w]
print("\n".join(bad) or "as the site matches them")
sys.exit(1 if bad else 0)' "$TOOLS"

# The list is the mini-site checker's own (IMPLEMENTATION_TERMS in its tools/check-grammar.js),
# since one_liner.full becomes the site's oneLiner verbatim. With a site checkout at hand the two
# are compared; a difference is a WARNING, like the live exemplar below: the site moves on its
# own schedule and must not block an unrelated release, but the spec would then pass a line the
# site fails.
GRAMMAR="${ORACLE_SITE_ROOT:-$HOME/Documents/GitHub/Oracle-Solutions-Site}/tools/check-grammar.js"
if [ -f "$GRAMMAR" ]; then
  LAST="$("$PY" -c 'import re, sys
sys.path.insert(0, sys.argv[1])
import lint_spec as L
m = re.search(r"IMPLEMENTATION_TERMS\s*=\s*\[(.*?)\]", open(sys.argv[2], encoding="utf-8").read(), re.S)
if not m:
    sys.exit("no IMPLEMENTATION_TERMS list in the site checker")
site, ours = re.findall(r"\"([^\"]*)\"", m.group(1)), list(L.IMPLEMENTATION_TERMS)
extra, missing = [t for t in site if t not in ours], [t for t in ours if t not in site]
if extra or missing:
    sys.exit("the site only: %s; lint_spec only: %s" % (", ".join(extra) or "-", ", ".join(missing) or "-"))
print("%d terms" % len(ours))' "$TOOLS" "$GRAMMAR" 2>&1)"; got=$?
  if [ "$got" = 0 ]; then
    ok "the one-liner's words are the site checker's ($LAST)"
  else
    printf '%s\n' "$LAST" | sed 's/^/       | /'
    warn "WARNING: lint_spec's IMPLEMENTATION_TERMS differs from the site checker's — bring lint_spec.py to the site's list"
  fi
else
  say "  (the site checker's word list skipped: no site root)"
fi

# No spec the plugin ships as an example or a builder fixture teaches a one-liner that names
# the implementation: a model adapting one copies its one-liner's register with it. Only
# SPEC031 is asserted — a builder fixture may be partial on purpose.
for spec in "$REPO"/examples/*/pack-spec.md \
            "$REPO"/plugins/*/skills/*/tests/fixture-pack-spec*.md \
            "$REPO"/plugins/*/skills/*/*/tests/fixture-pack-spec*.md; do
  [ -f "$spec" ] || continue
  LAST="$("$PY" "$TOOLS/lint_spec.py" "$spec" 2>&1)"; got=$?
  if [ "$got" -le 1 ]; then
    expect_absent "${spec#"$REPO"/}" SPEC031
  else
    bad "${spec#"$REPO"/} — lint_spec exited $got"
  fi
done

run_case "a missing spec is a usage error" 2 \
  "$PY" "$TOOLS/lint_spec.py" "$WORK/not-here.md"

# ----------------------------------------------------- packspec.py, the spec in Markdown
# The one spec loader and writer. Every spec in the repo — the packs,
# the worked example, the fixtures — round-trips exactly: load(dump(d)) == d, and a file
# already in the canonical form re-renders to itself. A structural slip is a finding on its
# own line, never a guess; a key the layout does not know is kept and named.
say ""
say "packspec.py — the spec in Markdown"
PACKSPEC="$TOOLS/packspec.py"
for spec in "$REPO"/packs/*/pack-spec.md \
            "$REPO"/examples/*/pack-spec.md "$FIX"/pack-spec.valid.md \
            "$REPO"/plugins/*/skills/*/tests/fixture-pack-spec*.md \
            "$REPO"/plugins/*/skills/*/*/tests/fixture-pack-spec*.md; do
  [ -f "$spec" ] || continue
  run_case "${spec#"$REPO"/} round-trips exactly" 0 "$PY" -c 'import sys
sys.path.insert(0, sys.argv[1])
import packspec
path = sys.argv[2]
data, _ = packspec.load(path)
problems = packspec.roundtrip_problems(data, path)
if path.endswith(".md") and packspec.dump(data) != open(path, encoding="utf-8").read():
    problems.append("the file is not in the canonical form (packspec.py check names the lines)")
print("; ".join(problems) or "exact")
sys.exit(1 if problems else 0)' "$TOOLS" "$spec"
done

# The schema's template is the writer's own output (its `<` shown bare), so it cannot drift
# from the layout; and every key the layout knows is in the template or named in the contract,
# so a key added to the layout without a line in the schema fails here.
run_case "shared/schema/pack-spec.md: the template is canonical and every key is documented" 0 \
  "$PY" -c 'import re, sys
sys.path.insert(0, sys.argv[1])
import packspec
doc = open(sys.argv[2], encoding="utf-8").read()
m = re.search(r"\n```markdown\n(.*?\n)```\n", doc, re.S)
if not m:
    sys.exit("no ```markdown template block")
shown = m.group(1)
head, sep, body = shown.partition("\n---\n")          # the front matter is YAML: no escapes
text = head + sep + re.sub(r"(?<!\\)<", r"\\<", body)
data, _ = packspec.loads(text, "the template")
problems = packspec.roundtrip_problems(data, "the template")
if packspec.dump(data) != text:
    problems.append("the template is not in the canonical form (packspec.py check names the lines)")
carried = set()
def walk(v):
    if isinstance(v, dict):
        carried.update(k for k in v if isinstance(k, str))
        for x in v.values():
            walk(x)
    elif isinstance(v, list):
        for x in v:
            walk(x)
walk(data)
contract = doc[m.end():]
spans = re.findall(r"`([^`]+)`", contract)
named = lambda k: any(re.search(r"(^|[^A-Za-z0-9_])%s($|[^A-Za-z0-9_])" % re.escape(k), s) for s in spans)
missing = sorted({"%s.%s" % (p, k) if p else k for p, fields in packspec.SCHEMA.items()
                  for k in fields if k not in carried and not named(k)})
if missing:
    problems.append("keys neither in the template nor in the contract: " + ", ".join(missing))
print("; ".join(problems) or "canonical; every key documented")
sys.exit(1 if problems else 0)' "$TOOLS" "$PLUGIN/shared/schema/pack-spec.md"

# Four slips a hand edit makes, each named on its own line: a row with a cell missing, an
# unknown section, a `|` inside a cell not written `\|`, a price that does not read.
STRICT="$WORK/strict"
mkdir -p "$STRICT"
"$PY" - "$TOOLS" "$VALID" "$STRICT" <<'PYSTRICT'
import sys
sys.path.insert(0, sys.argv[1])
import packspec
data, _ = packspec.load(sys.argv[2])
out = sys.argv[3]
lines = packspec.dump(data).split("\n")
at = lambda prefix: next(i for i, ln in enumerate(lines) if ln.startswith(prefix))
cases = []
def write(name, new, line):
    open("%s/%s.md" % (out, name), "w", encoding="utf-8").write("\n".join(new))
    cases.append("%s %d" % (name, line))
row = at("| oci-gpu-instances |")
cut = lines[row][:lines[row].rstrip("|").rstrip().rfind("|")].rstrip() + " |"
write("missing-cell", lines[:row] + [cut] + lines[row + 1:], row + 1)
head = at("## Workflow")
write("unknown-heading", lines[:head] + ["## Timeline", ""] + lines[head:], head + 1)
write("unescaped-pipe", lines[:row] + [lines[row].replace("Runs the optimization engine",
                                                         "Runs the | engine")] + lines[row + 1:], row + 1)
price = at("- **Services price:** €90K")
write("malformed-money", lines[:price] + [lines[price].replace("€90K", "€90Q")] + lines[price + 1:], price + 1)
open(out + "/lines.txt", "w").write("\n".join(cases) + "\n")
print("wrote %d broken Markdown specs" % len(cases))
PYSTRICT
[ $? -eq 0 ] || { say "run_tests: could not write the broken Markdown specs"; exit 2; }
for name in missing-cell unknown-heading unescaped-pipe malformed-money; do
  line="$(sed -n "s/^$name //p" "$STRICT/lines.txt")"
  run_case "packspec check: a $name fails" 1 "$PY" "$PACKSPEC" check "$STRICT/$name.md"
  expect "$name" "$name.md:$line:"
  case "$name" in
    unknown-heading) expect "the unknown heading" "unknown section \`## Timeline\`" ;;
    missing-cell|unescaped-pipe) expect "$name" "cells and the header" ;;
    malformed-money) expect "$name" "is not a price" ;;
  esac
done
line="$(sed -n "s/^malformed-money //p" "$STRICT/lines.txt")"
run_case "lint_spec: a spec that does not parse is a finding on its line" 1 \
  "$PY" "$TOOLS/lint_spec.py" "$STRICT/malformed-money.md" --catalog "$CAT" --roadmap "$ROAD"
expect "the parse finding" "malformed-money.md:$line: SPEC029" "is not a price"

# The command line, on a clean copy of the valid fixture: check is clean on what the writer
# wrote; set re-renders through the writer, takes a typed key in its own syntax and sets the
# sibling source; get prints JSON.
CLI="$WORK/cli"
mkdir -p "$CLI"
"$PY" - "$TOOLS" "$VALID" "$CLI/pack-spec.md" <<'PYCLI'
import sys
sys.path.insert(0, sys.argv[1])
import packspec
data, _ = packspec.load(sys.argv[2])
data["workflow"]["inputs"] = [{"system": "Oracle Fusion Field Service",
                               "data": "work orders, technicians, zones"}]
packspec.save(sys.argv[3], data)
print("wrote a clean copy of the valid fixture")
PYCLI
run_case "check is clean on what the writer wrote" 0 "$PY" "$PACKSPEC" check "$CLI/pack-spec.md"
run_case "get prints a value as JSON" 0 "$PY" "$PACKSPEC" get "$CLI/pack-spec.md" meta.slug
expect "get" '"workforce-optimization"'
run_case "set takes a price in its own syntax" 0 \
  "$PY" "$PACKSPEC" set "$CLI/pack-spec.md" "packages.tiers[pov].services_price" "€95K · indicative"
run_case "and get reads it back as data" 0 \
  "$PY" "$PACKSPEC" get "$CLI/pack-spec.md" "packages.tiers[0].services_price"
expect "the price" '"value": 95000' '"currency": "EUR"' '"status": "indicative"'
run_case "set --source sets the sibling source" 0 \
  "$PY" "$PACKSPEC" set "$CLI/pack-spec.md" one_liner.short "Plan the week in minutes." \
  --source user:2026-09-24
run_case "the source is set" 0 "$PY" "$PACKSPEC" get "$CLI/pack-spec.md" one_liner.source
expect "the source" '"user:2026-09-24"'
run_case "set --source on the name sets meta.name_source" 0 \
  "$PY" "$PACKSPEC" set "$CLI/pack-spec.md" meta.name "Workforce Optimization" \
  --source user:2026-09-25
run_case "the name's source is set" 0 "$PY" "$PACKSPEC" get "$CLI/pack-spec.md" meta.name_source
expect "the name's source" '"user:2026-09-25"'
run_case "set refuses a malformed price" 1 \
  "$PY" "$PACKSPEC" set "$CLI/pack-spec.md" "packages.tiers[0].services_price" "€95Q · indicative"
expect "the refused price" "is not a price"
run_case "the file is still canonical after the sets" 0 "$PY" "$PACKSPEC" check "$CLI/pack-spec.md"
run_case "set writes Markdown specs only" 2 \
  "$PY" "$PACKSPEC" set "$CLI/source.yaml" meta.status draft
expect "the refusal" "a pack spec is a .md file"
# A new pack's spec starts with its first value: set creates the file, and only there.
mkdir -p "$CLI/new-pack"
run_case "the first set creates a new spec" 0 \
  "$PY" "$PACKSPEC" set "$CLI/new-pack/pack-spec.md" meta.slug new-pack
expect "the new spec" "(a new spec)"
run_case "and the next one adds to it, with its source" 0 \
  "$PY" "$PACKSPEC" set "$CLI/new-pack/pack-spec.md" one_liner.full \
  "Plan the week in minutes." --source user:2026-09-24
run_case "the new spec is canonical" 0 "$PY" "$PACKSPEC" check "$CLI/new-pack/pack-spec.md"
run_case "no spec is started in a folder that does not exist" 2 \
  "$PY" "$PACKSPEC" set "$CLI/no-such-folder/pack-spec.md" meta.slug nowhere
"$PY" -c 'import sys
text = open(sys.argv[1], encoding="utf-8").read()
open(sys.argv[2], "w", encoding="utf-8").write(text.replace("\n## Workflow\n", "\n\n\n## Workflow\n"))' \
  "$CLI/pack-spec.md" "$CLI/spaced.md"
run_case "check names a line that is not canonical" 1 "$PY" "$PACKSPEC" check "$CLI/spaced.md"
expect "not canonical" "not canonical"
"$PY" - "$TOOLS" "$CLI/pack-spec.md" "$CLI/unknown.md" <<'PYUNKNOWN'
import sys
sys.path.insert(0, sys.argv[1])
import packspec
data, _ = packspec.load(sys.argv[2])
data["architecture"]["outputs"] = [{"system": "BI", "data": "KPIs per plan", "technicians": None}]
data["verticals"][0]["zones"] = None
data["packages"]["tiers"][1]["weeks"] = "12"
data["kpis"][0]["approve"] = None
open(sys.argv[3], "w", encoding="utf-8").write(packspec.dump(data))
print("wrote a spec with keys the layout does not know")
PYUNKNOWN
run_case "check names each key the layout does not know" 1 "$PY" "$PACKSPEC" check "$CLI/unknown.md"
expect "the unknown keys" "architecture.outputs[0].technicians" "verticals[0].zones" \
  "packages.tiers[1].weeks" "kpis[0].approve"
run_case "SPEC024 names them in every record list (a warning)" 0 \
  "$PY" "$TOOLS/lint_spec.py" "$CLI/unknown.md" --catalog "$CAT" --roadmap "$ROAD"
expect "SPEC024" "SPEC024 architecture.outputs[0]" "SPEC024 verticals[0]" \
  "SPEC024 packages.tiers[1]" "SPEC024 kpis[0]"

# The visuals tool records a picture through the same writer: the key lands and the file
# stays canonical. The decisions log goes to a work folder under $WORK, never ~/oracle-packs.
say ""
say "apply_choice.py — a picture recorded through the writer"
AC="$WORK/ac"
mkdir -p "$AC/demo-pack"
cp "$CLI/pack-spec.md" "$AC/demo-pack/pack-spec.md"      # the clean copy the CLI tests wrote
LOGO_FILE="$PLUGIN/skills/build/feature-list/assets/softserve-wordmark-ink.png"
run_case "a supplied logo is recorded" 0 \
  env ORACLE_PACKS_OUT="$WORK/ac-out" "$PY" "$VISUALS_TOOLS/apply_choice.py" \
  "$AC/demo-pack/pack-spec.md" --slot customer_logo --file "$LOGO_FILE"
run_case "its key is in the spec" 0 \
  "$PY" "$PACKSPEC" get "$AC/demo-pack/pack-spec.md" deck.images.customer_logo.file
expect "the recorded logo" '"visuals/'
run_case "and the spec is still canonical" 0 "$PY" "$PACKSPEC" check "$AC/demo-pack/pack-spec.md"

# A chosen icon: its provenance lands on the spec entry and nowhere else in the repo — no
# sidecar and no credits file beside the picture (2026-09-24: a sidecar once carried a
# scratchpad path with a user name into the shared repo).
mkdir -p "$AC/cand"
cp "$LOGO_FILE" "$AC/cand/vertical-0-gear-ink.png"
cp "$LOGO_FILE" "$AC/cand/vertical-0-gear-white.png"
printf '{"slot": "vertical:0", "kind": "icon", "file": "/tmp/scratch/vertical-0-gear-ink.png", "title": "gear", "creator": "Tabler Icons", "source": "Tabler Icons", "source_url": "https://tabler.io/icons/icon/gear", "licence": "mit", "licence_name": "MIT"}\n' \
  > "$AC/cand/vertical-0-gear-ink.json"
run_case "a chosen icon is recorded" 0 \
  env ORACLE_PACKS_OUT="$WORK/ac-out" "$PY" "$VISUALS_TOOLS/apply_choice.py" \
  "$AC/demo-pack/pack-spec.md" --slot vertical:0 --file "$AC/cand/vertical-0-gear-ink.png"
run_case "its entry carries the creator and the page" 0 \
  "$PY" "$PACKSPEC" get "$AC/demo-pack/pack-spec.md" "verticals[0].icon"
expect "the icon's provenance" '"creator": "Tabler Icons"' '"source_url": "https://tabler.io/icons/icon/gear"' '"file_white"'
run_case "no sidecar or credits file lands in the pack" 1 \
  sh -c 'ls "$1"/*.json "$1"/credits.md 2>/dev/null | grep -q .' _ "$AC/demo-pack/visuals"
run_case "the decision is logged in the work folder" 0 \
  grep -q "picture for \*\*vertical:0\*\*" "$WORK/ac-out/demo-pack/decisions.md"

# The owner's two build answers live in the spec, so the build reads them on any machine
# instead of a local intake note; the linter holds them to the values the build knows.
say ""
say "the build settings in the spec"
BS="$WORK/build-settings.md"
cp "$CLI/pack-spec.md" "$BS"
run_case "the artifacts and the audience are written" 0 \
  sh -c '"$1" "$2" set "$3" build.artifacts "[\"deck\", \"one-pager\"]" --source user:2026-09-24 && "$1" "$2" set "$3" build.audience internal' \
  _ "$PY" "$PACKSPEC" "$BS"
run_case "and read back" 0 "$PY" "$PACKSPEC" get "$BS" build
expect "the settings" '"deck"' '"one-pager"' '"internal"'
run_case "the linter accepts them" 0 "$PY" "$TOOLS/lint_spec.py" "$BS"
expect_absent "no build finding" SPEC030
"$PY" "$PACKSPEC" set "$BS" build.audience sellers >/dev/null 2>&1
"$PY" "$PACKSPEC" set "$BS" build.artifacts '["deck", "brochure"]' >/dev/null 2>&1
run_case "an unknown audience or artifact fails" 1 "$PY" "$TOOLS/lint_spec.py" "$BS"
expect "both named" "SPEC030 build.audience is \`sellers\`" "SPEC030 build.artifacts has \`brochure\`"

# -------------------------------------------------------------- lint_artifact
say ""
say "lint_artifact.py"
run_case "clean listing on customer_site" 0 \
  "$PY" "$TOOLS/lint_artifact.py" "$WORK/artifact-clean.md" --channel customer_site \
  --spec "$VALID" --catalog "$CAT"

run_case "broken artifact on customer_site" 1 \
  "$PY" "$TOOLS/lint_artifact.py" "$WORK/artifact-broken.md" --channel customer_site \
  --spec "$VALID" --catalog "$CAT"
expect "broken artifact" ART001 ART002 ART003 ART101 ART102 ART103 ART104 ART105 \
  ART201 ART202 ART203 ART204 ART205 ART301 ART302 ART401 ART402 ART403

run_case "same artifact on the internal channel" 1 \
  "$PY" "$TOOLS/lint_artifact.py" "$WORK/artifact-broken.md" --channel internal \
  --spec "$VALID" --catalog "$CAT"
expect_absent "internal channel" ART001 ART002 ART102 ART201 ART203
expect "internal channel" ART101 ART301

# A walkthrough's scenario amounts are synthetic data, not prices: inside a demo only the
# offer's price is caught (an amount the spec prices a package at, or one beside a price
# word), and every other channel keeps ART301 as before (2026-12-10: the vehicle exception
# review demo formatted every € amount at load time to pass).
DEMOFIX="$WORK/demo-fixtures"
mkdir -p "$DEMOFIX"
cat > "$DEMOFIX/scenario-data.js" <<'EOF'
const visits = [
  { plate: "Car 1", pump: 4, fill: "€55.90", fee: "€0.50", total: "€56.40" },
  { plate: "Car 2", bay: 2, wash: "€42.50", total: "€42.50" }
];
EOF
cat > "$DEMOFIX/pov-amount.js" <<'EOF'
const closing = { line: "Start on your own sites", amount: "€90K" };
EOF
cat > "$DEMOFIX/price-word.js" <<'EOF'
const closing = { line: "Runs on a subscription of €4,500 per month" };
EOF
run_case "a demo's scenario amounts are clean on the demo channel" 0 \
  "$PY" "$TOOLS/lint_artifact.py" "$DEMOFIX/scenario-data.js" --channel demo \
  --spec "$VALID" --catalog "$CAT"
expect_absent "scenario amounts in a demo" ART301 ART303
run_case "the spec's proof-of-value price inside a demo" 1 \
  "$PY" "$TOOLS/lint_artifact.py" "$DEMOFIX/pov-amount.js" --channel demo \
  --spec "$VALID" --catalog "$CAT"
expect "the PoV price in a demo" ART303
run_case "an amount beside a price word inside a demo" 1 \
  "$PY" "$TOOLS/lint_artifact.py" "$DEMOFIX/price-word.js" --channel demo \
  --spec "$VALID" --catalog "$CAT"
expect "a priced amount in a demo" ART303
for ch in partner_print customer_site; do
  run_case "the same scenario amounts on $ch" 1 \
    "$PY" "$TOOLS/lint_artifact.py" "$DEMOFIX/scenario-data.js" --channel "$ch" \
    --spec "$VALID" --catalog "$CAT"
  expect "scenario amounts on $ch" ART301
  expect_absent "scenario amounts on $ch" ART303
done
cat > "$DEMOFIX/licence-plate.js" <<'EOF'
const visit = { line: "Licence plate KR 4521X · fill €55.90 at pump 4" };
EOF
run_case "a licence plate beside an amount inside a demo" 0 \
  "$PY" "$TOOLS/lint_artifact.py" "$DEMOFIX/licence-plate.js" --channel demo \
  --spec "$VALID" --catalog "$CAT"
expect_absent "a licence plate in a demo" ART303

# The customer site has carried no price since its round 22, the proof of value's
# included; a result's amount is not a price (2026-12-11: the old rule exempted the PoV
# price and read every other amount as a wrong one, a cost per visit included).
cat > "$DEMOFIX/pov-on-site.md" <<'EOF'
Proof of value from €90K*, then integration.
*Indicative; the scope is confirmed at kickoff.
EOF
cat > "$DEMOFIX/result-on-site.md" <<'EOF'
Cost per visit drops from €64.41 to €56.96, an estimate on a sample day.
EOF
run_case "the proof-of-value price on the customer site" 1 \
  "$PY" "$TOOLS/lint_artifact.py" "$DEMOFIX/pov-on-site.md" --channel customer_site \
  --spec "$VALID" --catalog "$CAT"
expect "the PoV price on the site" ART302 "€90K"
run_case "a result's amount on the customer site" 0 \
  "$PY" "$TOOLS/lint_artifact.py" "$DEMOFIX/result-on-site.md" --channel customer_site \
  --spec "$VALID" --catalog "$CAT"
expect_absent "a result's amount on the site" ART302

run_case ".docx extraction (internal deck copy)" 0 \
  "$PY" "$TOOLS/lint_artifact.py" "$WORK/feature-list.docx" --channel internal \
  --spec "$VALID" --catalog "$CAT"

# ART501: the feature list, the pack's one .docx, prints no em dash on any channel. A
# built one finds the brief's own (the fixture's intro); an older build's title and
# legend are found as one finding per paragraph; other formats are not this rule's.
run_case "an em dash from the brief in a built feature list" 1 \
  "$PY" "$TOOLS/lint_artifact.py" "$WORK/fl-none/workforce-optimization-feature-list.docx" \
  --channel internal --spec "$FL_FIX" --catalog "$CAT"
expect "the brief's em dash" ART501 "computing"
"$PY" - "$WORK" <<'PYEMDASH'
import sys, zipfile
out = sys.argv[1]
W = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
pw = lambda t: "<w:p><w:r><w:t>%s</w:t></w:r></w:p>" % t
with zipfile.ZipFile(out + "/old-feature-list.docx", "w") as z:
    z.writestr("word/document.xml", '<w:document xmlns:w="%s"><w:body>%s</w:body></w:document>'
               % (W, pw("Workforce Optimization — Feature list")
                  + pw("● available — provided out of the box · "
                       "○ roadmap — planned, not implemented today")))
open(out + "/em-dash.md", "w", encoding="utf-8").write("Workforce optimization — the plan\n")
print("generated the em-dash fixtures")
PYEMDASH
run_case "a feature list built before 0.2.49" 1 \
  "$PY" "$TOOLS/lint_artifact.py" "$WORK/old-feature-list.docx" --channel partner_print \
  --spec "$VALID" --catalog "$CAT"
expect "an older build" ART501 "(2 occurrences)"
run_case "an em dash outside the feature list" 0 \
  "$PY" "$TOOLS/lint_artifact.py" "$WORK/em-dash.md" --channel internal \
  --spec "$VALID" --catalog "$CAT"
expect_absent "outside the feature list" ART501
rm -f "$WORK/old-feature-list.docx" "$WORK/em-dash.md"

run_case ".pptx extraction, slides and notes" 1 \
  "$PY" "$TOOLS/lint_artifact.py" "$WORK/deck.pptx" --channel partner_print \
  --spec "$VALID" --catalog "$CAT"
expect ".pptx" ART402 "slide 1"

"$PY" - "$WORK/one-pager.pdf" <<'PYPDF'
import sys
text = "PoV Jumpstart, services from EUR 450K per engagement"
stream = "BT /F1 14 Tf 72 720 Td (%s) Tj ET" % text
objs = ["<</Type/Catalog/Pages 2 0 R>>", "<</Type/Pages/Kids[3 0 R]/Count 1>>",
        "<</Type/Page/Parent 2 0 R/MediaBox[0 0 612 792]/Contents 4 0 R"
        "/Resources<</Font<</F1 5 0 R>>>>>>",
        "<</Length %d>>stream\n%s\nendstream" % (len(stream), stream),
        "<</Type/Font/Subtype/Type1/BaseFont/Helvetica>>"]
out, offsets = b"%PDF-1.4\n", []
for i, body in enumerate(objs, 1):
    offsets.append(len(out))
    out += ("%d 0 obj\n%s\nendobj\n" % (i, body)).encode()
xref = len(out)
out += ("xref\n0 %d\n" % (len(objs) + 1)).encode() + b"0000000000 65535 f \n"
for off in offsets:
    out += ("%010d 00000 n \n" % off).encode()
out += ("trailer\n<</Size %d/Root 1 0 R>>\nstartxref\n%d\n%%%%EOF\n"
        % (len(objs) + 1, xref)).encode()
open(sys.argv[1], "wb").write(out)
print("generated one-pager.pdf")
PYPDF

if command -v pdftotext >/dev/null 2>&1; then
  run_case ".pdf extraction through pdftotext" 1 \
    "$PY" "$TOOLS/lint_artifact.py" "$WORK/one-pager.pdf" --channel partner_print \
    --spec "$VALID" --catalog "$CAT"
  expect ".pdf" ART301
  expect_absent ".pdf" ART402   # "PoV Jumpstart" is the correct tier name
else
  run_case ".pdf is skipped when pdftotext is absent" 0 \
    "$PY" "$TOOLS/lint_artifact.py" "$WORK/one-pager.pdf" --channel partner_print \
    --spec "$VALID" --catalog "$CAT"
  expect ".pdf" ART900 "not evaluated"
fi

# A `not_this` spelling that differs from the catalog's own only in case
# ("NVIDIA Nemo" against "NVIDIA NeMo", "Nvidia NIM" against "NVIDIA NIM") used to
# fire ART101 on the correct spellings, so an artifact naming the products right
# came back red. The right spellings are clean; the wrong ones are still caught.
cat > "$WORK/vendor-spelling-right.md" <<'EOF'
The extraction engine runs NVIDIA NeMo Agent Toolkit and NVIDIA NIM on OCI,
with NVIDIA NeMo behind them. NeMo is the framework; NIM serves the models,
and NVIDIA cuOpt does the optimization.
EOF
cat > "$WORK/vendor-spelling-wrong.md" <<'EOF'
The engine runs NVIDIA Nemo and Nvidia NIM; Nemo is the framework and the
NIMs serve the models.
EOF

run_case "the catalog's own vendor spellings are clean" 0 \
  "$PY" "$TOOLS/lint_artifact.py" "$WORK/vendor-spelling-right.md" \
  --channel partner_print --spec "$VALID" --catalog "$CAT"
expect_absent "right spellings" ART101 ART103

# A right name, "and", then another product's short form is two right names: the
# Application management agents strip's "Oracle Intelligent Advisor and Customer Data
# Management" came back as a misspelt Customer Data Management (2026-12-10). A wrong
# name before the "and" is still caught.
cat > "$WORK/vendor-and-short.md" <<'EOF'
The agents read Oracle AI Data Platform and Fusion Field Service records.
EOF
cat > "$WORK/vendor-and-wrong.md" <<'EOF'
The agents read Oracle Fusion Field Services and Dispatch records.
EOF
run_case "a right name and another's short form are clean" 0 \
  "$PY" "$TOOLS/lint_artifact.py" "$WORK/vendor-and-short.md" \
  --channel partner_print --spec "$VALID" --catalog "$CAT"
expect_absent "name and short" ART101 ART103
run_case "a wrong name before an and is still caught" 1 \
  "$PY" "$TOOLS/lint_artifact.py" "$WORK/vendor-and-wrong.md" \
  --channel partner_print --spec "$VALID" --catalog "$CAT"
expect "wrong name before and" "Fusion Field Services"

# The retired family name is refused on EVERY channel, and Oracle's own catalog
# product `OCI AI Accelerator Packs` is not it.
cat > "$WORK/retired-header.md" <<'EOF'
OCI AI Accelerators — Workforce optimization

The pack aligns to Oracle's OCI AI Accelerator Packs pattern.
EOF
run_case "the retired family name is a finding on internal too" 1 \
  "$PY" "$TOOLS/lint_artifact.py" "$WORK/retired-header.md" --channel internal \
  --spec "$VALID" --catalog "$CAT"
expect "retired header" ART105 "Oracle AI & Data Solutions"

run_case "the case-only misspellings are still caught" 1 \
  "$PY" "$TOOLS/lint_artifact.py" "$WORK/vendor-spelling-wrong.md" \
  --channel partner_print --spec "$VALID" --catalog "$CAT"
expect "wrong spellings" "ART101" "NVIDIA Nemo" "Nvidia NIM" "NIMs"

run_case "a directory of artifacts" 1 \
  "$PY" "$TOOLS/lint_artifact.py" "$WORK" --channel customer_site \
  --spec "$VALID" --catalog "$CAT"

run_case "an unknown channel is a usage error" 2 \
  "$PY" "$TOOLS/lint_artifact.py" "$WORK/artifact-clean.md" --channel sales_deck

# ----------------------------------------------------------- check_consistency
say ""
say "check_consistency.py"
run_case "clean artifact matches the spec" 0 \
  "$PY" "$TOOLS/check_consistency.py" "$VALID" "$WORK/artifact-clean.md"

run_case "contradicting artifact" 1 \
  "$PY" "$TOOLS/check_consistency.py" "$VALID" "$WORK/artifact-inconsistent.md"
expect "contradicting artifact" CON001 CON002 CON003 CON004 CON005

run_case "an absent component is not a finding" 0 \
  "$PY" "$TOOLS/check_consistency.py" "$VALID" "$WORK/feature-list.docx"
expect "absent components" "–"

run_case "a missing spec is a usage error" 2 \
  "$PY" "$TOOLS/check_consistency.py" "$WORK/not-here.md" "$WORK/artifact-clean.md"

# CON003 reads a week figure as a tier duration. A planned next step and the source
# engagement's own length are not tier claims: the DHL executive summary's next step
# "Run the contracted 12 weeks … engagement" failed it although no tier said 12
# (2026-09-23). They pass; a wrong tier duration still fails, and so does the
# engagement's length printed against a tier — the drift the check exists for.
"$PY" - "$VALID" "$WORK" "$TOOLS" <<'PYWEEKS'
import sys
src, work = sys.argv[1], sys.argv[2]
sys.path.insert(0, sys.argv[3])
import packspec
spec = packspec.load(src)[0]
spec["meta"]["source_engagement"]["delivered"] = (
    "PoC over 10 weeks, Jun 2026, zone and technician allocation on field-service data")
spec["exec_summary"] = {"next_steps": [
    {"title": "Repeat the proof of value in a second region",
     "detail": "the same 10 weeks, on that region's own data"},
    "Hold the partner readout within 2 weeks of the go / no-go"]}
problems = packspec.roundtrip_problems(spec)
if problems:
    sys.exit(problems[0])
open(work + "/pack-spec.engagement-weeks.md", "w", encoding="utf-8").write(packspec.dump(spec))
print("generated the engagement-weeks variant")
PYWEEKS
cat > "$WORK/weeks-engagement.md" <<'EOF'
Planned next steps

Repeat the proof of value in a second region
the same 10 weeks, on that region's own data

Hold the partner readout within 2 weeks of the go / no-go

The first engagement ran 10 weeks on live field-service data.
EOF
cat > "$WORK/weeks-wrong-tier.md" <<'EOF'
PoV Jumpstart runs 14 weeks on the customer's own data.
EOF
cat > "$WORK/weeks-engagement-on-a-tier.md" <<'EOF'
PoV Jumpstart runs 10 weeks, as the first engagement did.
EOF
WEEKS_SPEC="$WORK/pack-spec.engagement-weeks.md"
run_case "the engagement's weeks in a next step and an engagement line pass" 0 \
  "$PY" "$TOOLS/check_consistency.py" "$WEEKS_SPEC" "$WORK/weeks-engagement.md"
expect_absent "next-step and engagement weeks" CON003
run_case "a wrong tier duration still fails" 1 \
  "$PY" "$TOOLS/check_consistency.py" "$WEEKS_SPEC" "$WORK/weeks-wrong-tier.md"
expect "a wrong tier duration" CON003 "14 weeks"
run_case "the engagement's length printed against a tier still fails" 1 \
  "$PY" "$TOOLS/check_consistency.py" "$WEEKS_SPEC" "$WORK/weeks-engagement-on-a-tier.md"
expect "the engagement's length on a tier" CON003 "10 weeks"

# CON005 reads a figure near a metric's name as that metric's figure. The proof of
# value's acceptance criteria ride its tier's scope, beside the tier's own length: the
# vehicle exception review summary failed four criteria with no figure as "printed with
# 6 weeks" (2026-12-10). A package's length is not a metric's figure; an invented figure
# beside a criterion still fails.
"$PY" - "$VALID" "$WORK" "$TOOLS" <<'PYCRIT'
import sys
src, work = sys.argv[1], sys.argv[2]
sys.path.insert(0, sys.argv[3])
import packspec
spec = packspec.load(src)[0]
spec["kpis"].append({"name": "visits matched right", "kind": "technical", "figure": "-",
                     "direction": "up", "formula": "Visits matched right / visits checked",
                     "source": "test"})
problems = packspec.roundtrip_problems(spec)
if problems:
    sys.exit(problems[0])
open(work + "/pack-spec.criteria.md", "w", encoding="utf-8").write(packspec.dump(spec))
pov = next(t for t in spec["packages"]["tiers"] if t.get("id") == "pov")
w = pov.get("duration_weeks")
weeks = (w.get("target") or w.get("max") or w.get("min")) if isinstance(w, dict) else w
open(work + "/criteria-beside-length.md", "w", encoding="utf-8").write(
    "PoV Jumpstart\nOne pilot site. Proof accepted when visits matched right.\n%s weeks\n" % weeks)
open(work + "/criteria-with-figure.md", "w", encoding="utf-8").write(
    "Visits matched right: 97% on the pilot site.\n")
print("generated the criteria variant (PoV of %s weeks)" % weeks)
PYCRIT
run_case "a criterion beside its package's length passes" 0 \
  "$PY" "$TOOLS/check_consistency.py" "$WORK/pack-spec.criteria.md" "$WORK/criteria-beside-length.md"
expect_absent "a criterion beside its package's length" CON005
run_case "an invented figure beside a criterion still fails" 1 \
  "$PY" "$TOOLS/check_consistency.py" "$WORK/pack-spec.criteria.md" "$WORK/criteria-with-figure.md"
expect "an invented figure beside a criterion" CON005 "97%"

# ------------------------------------------------- the architecture model and its three renderers
# One model, three pictures. The fixture's model must build clean; the deck slide, the
# one-pager's strip and the generated site figure must all draw it; and a model with one
# node renamed must fail against those same three artifacts — that failure is the whole
# point of the check, so it is asserted, not assumed. The model is built from the spec
# every time and never stored beside it: a stored copy once went stale and drew another
# pack's systems on a deck (2026-09-24).
say ""
say "build_diagram.py / diagram_to_site.py / check_diagram.py"
DECK_FIX="$PLUGIN/skills/build/deck/tests/fixture-pack-spec.md"
if [ ! -f "$DECK_FIX" ]; then
  bad "the deck fixture is missing: $DECK_FIX"
else
  mkdir -p "$WORK/pack"
  # The one-pager's capability matrix needs an explicit level per row; the deck fixture
  # carries prose, so the shared copy these renderers build from gets the levels added.
  # The same copy with its first source's data emptied is the no-edge variant below.
  "$PY" - "$TOOLS" "$DECK_FIX" "$WORK/pack/pack-spec.md" "$WORK/no-edge/pack-spec.md" <<'EOF'
import os, sys
sys.path.insert(0, sys.argv[1])
import packspec
spec, _ = packspec.load(sys.argv[2])
for row in spec["packages"]["capability_handling"]:
    row["levels"] = {"pov": "partial", "integration": "included", "scaling": "advanced"}

def write(data, path):
    problems = packspec.roundtrip_problems(data, path)
    if problems:
        sys.exit("%s: %s" % (path, problems[0]))
    os.makedirs(os.path.dirname(path), exist_ok=True)
    open(path, "w", encoding="utf-8").write(packspec.dump(data))

write(spec, sys.argv[3])
spec["architecture"]["inputs"][0]["data"] = ""     # a source whose arrow says nothing
write(spec, sys.argv[4])
EOF

  run_case "the fixture's architecture model is valid" 0 \
    "$PY" "$TOOLS/build_diagram.py" "$WORK/pack/pack-spec.md" --check
  expect "the model" "Workforce optimization by SoftServe" "NVIDIA cuOpt" "Reviewer approves"

  # the gate carries the role the brief names at its last human step
  mkdir -p "$WORK/role"
  cp "$WORK/pack/pack-spec.md" "$WORK/role/pack-spec.md"
  STEP_N="$("$PY" -c 'import sys; sys.path.insert(0, sys.argv[1]); import packspec; spec, _ = packspec.load(sys.argv[2]); print(max(i for i, s in enumerate(spec["workflow"]["steps"]) if s.get("human_in_the_loop")))' "$TOOLS" "$WORK/role/pack-spec.md")"
  run_case "a step's role is written through the spec writer" 0 \
    "$PY" "$TOOLS/packspec.py" set "$WORK/role/pack-spec.md" "workflow.steps[$STEP_N].role" "Dispatcher"
  run_case "the gate carries the step's role" 0 \
    "$PY" "$TOOLS/build_diagram.py" "$WORK/role/pack-spec.md" --check
  expect "the gate's role" "Dispatcher approves"

  # one metric, one figure: every artifact prints the prefix and the suffix with it
  run_case "a figure prints with its prefix and suffix" 0 \
    "$PY" -c 'import sys; sys.path.insert(0, sys.argv[1]); import specfmt as f; a = f.figure_text({"figure": "80%", "figure_prefix": "up to", "figure_suffix": "less"}); b = f.figure_text({"figure": "90%", "figure_suffix": "+"}); c = f.figure_text({"figure": "~2 h"}); print(a, "|", b, "|", c); sys.exit(0 if (a, b, c) == ("up to 80% less", "90%+", "~2 h") else 1)' "$TOOLS"
  expect "the figure" "up to 80% less | 90%+ | ~2 h"

  "$PY" "$TOOLS/build_diagram.py" "$WORK/pack/pack-spec.md" \
        --out "$WORK/model.json" >/dev/null 2>&1
  MODEL="$WORK/model.json"

  # a source whose arrow says nothing is not a diagram the model will hand over
  run_case "a source with no edge fails the model" 1 \
    "$PY" "$TOOLS/build_diagram.py" "$WORK/no-edge/pack-spec.md" --check
  expect "a source with no edge" "has no edge"

  # the site figure, generated from the model and wrapped as diagrams.js is
  SITE_TOOL="$PLUGIN/skills/listing/tools/diagram_to_site.py"
  printf 'window.SITE_DIAGRAMS = {\n' > "$WORK/diagrams.js"
  "$PY" "$SITE_TOOL" "$MODEL" --slug workforce-optimization 2>/dev/null >> "$WORK/diagrams.js"
  printf '};\n' >> "$WORK/diagrams.js"
  run_case "the generated site figure draws the model" 0 \
    "$PY" "$TOOLS/check_diagram.py" "$MODEL" --site "$WORK/diagrams.js" --slug workforce-optimization

  # The site's strip since its round 22 (technology.diagram): checked from the JSON
  # diagram_to_site.py --strip prints, and from content.js through node; a box renamed
  # by hand is drift. The pre-round-22 diagrams.js figure above keeps its own reader.
  "$PY" "$SITE_TOOL" "$WORK/pack/pack-spec.md" --strip > "$WORK/strip.json" 2>/dev/null
  run_case "the generated strip draws the model" 0 \
    "$PY" "$TOOLS/check_diagram.py" "$WORK/pack/pack-spec.md" --site "$WORK/strip.json"
  if command -v node >/dev/null 2>&1; then
    { printf 'window.SITE_CONTENT = { products: [{ slug: "workforce-optimization", technology: { diagram: '
      cat "$WORK/strip.json"; printf ' } }] };\n'; } > "$WORK/strip-content.js"
    run_case "the strip inside content.js draws the model" 0 \
      "$PY" "$TOOLS/check_diagram.py" "$WORK/pack/pack-spec.md" --site "$WORK/strip-content.js" \
      --slug workforce-optimization
    sed 's/"name": "Field-service system of record"/"name": "Field service system"/' \
      "$WORK/strip-content.js" > "$WORK/strip-renamed.js"
    run_case "a strip box renamed by hand is drift" 1 \
      "$PY" "$TOOLS/check_diagram.py" "$WORK/pack/pack-spec.md" --site "$WORK/strip-renamed.js" \
      --slug workforce-optimization
    expect "the renamed strip" "nothing in the model" "Field service system"
    # The old figure is told apart by its assignment, never by a mention of its name
    # (2026-12-11: a comment naming SITE_DIAGRAMS sent a current entry to the old reader).
    { printf '/* the strip below replaces the retired SITE_DIAGRAMS figure */\n'
      cat "$WORK/strip-content.js"; } > "$WORK/strip-comment.js"
    run_case "a comment naming the old figure leaves the strip's reader in charge" 0 \
      "$PY" "$TOOLS/check_diagram.py" "$WORK/pack/pack-spec.md" --site "$WORK/strip-comment.js" \
      --slug workforce-optimization
  fi

  # Only the site's strip lists sources after ", " or " and "; on the deck and the
  # one-pager a name after a comma is spelled exactly (2026-12-11: the looser rule had
  # reached every artifact).
  run_case "a lower-cased name after a comma passes on the site only" 0 \
    "$PY" -c 'import sys
sys.path.insert(0, sys.argv[1])
import check_diagram as c
blob = "with tills, site controllers and booking systems: sales"
assert c.carried("Site controllers", blob, lists=True)
assert c.carried("Booking systems", blob, lists=True)
assert not c.carried("Site controllers", blob)
assert c.carried("Tills", blob) and c.carried("Tills", "with tills; site controllers")
print("ok")' "$TOOLS"

  # The site's strip names a system after "with" as the one-pager does, through the one
  # shared helper (2026-12-10: the site printed "with Tills, site controllers …" where the
  # one-pager printed "with tills, …"); a Title Case product name keeps its capitals.
  run_case "the site's strip lower-cases a common noun after with, as the one-pager does" 0 \
    "$PY" -c 'import sys
sys.path.insert(0, sys.argv[1])
import diagram_to_site as d
model = {"sources": [{"name": "Site device", "data": "events"}, {"name": "Tills", "data": "payments"},
                     {"name": "Customer Data Platform", "data": ""}],
         "destinations": [{"name": "Review screen", "data": "alerts", "writeback": False}],
         "app": {"name": "App by SoftServe", "line": "checks each visit"},
         "engine": {"name": "NVIDIA AI Enterprise", "line": "reads the plates"},
         "platform": {"label": "Oracle Cloud Infrastructure", "services": []}}
note = d.strip(model, [], {"tills", "customer"})["source"]["note"]
assert note == "with tills: payments; Customer Data Platform", note
note = d.strip(model, [], set())["source"]["note"]
assert note == "with Tills: payments; Customer Data Platform", note
print("ok")' "$PLUGIN/skills/listing/tools"

  # A word that ends a sentence is prose; a file name is not (2026-12-11: "… checks the
  # tills." left "tills" out, so the strip kept "Tills").
  run_case "the brief's prose words include a sentence's last word, never a file name" 0 \
    "$PY" -c 'import sys
sys.path.insert(0, sys.argv[1])
import build_diagram as b
words = b.prose_words({"step": "Staff check the tills.", "note": "kept in notes.md for now"})
assert "tills" in words and "notes" not in words and "md" not in words, sorted(words)
print("ok")' "$TOOLS"

  # the one-pager's strip (HTML only: the PDF step needs Chrome, the picture does not)
  "$PY" "$PLUGIN/skills/build/one-pager/tools/build_one_pager.py" \
        "$WORK/pack/pack-spec.md" --out "$WORK/op" --no-pdf >/dev/null 2>&1
  OP="$WORK/op/workforce-optimization-one-pager-partner_print.html"
  if [ -f "$OP" ]; then
    run_case "the one-pager's strip draws the model" 0 \
      "$PY" "$TOOLS/check_diagram.py" "$MODEL" --one-pager "$OP"
    # The app and the engine are styled apart (2026-12-10: both boxes were drawn alike,
    # and the architecture reviewer failed the drawing rule that sets them apart).
    if grep -q 'class="obox app"' "$OP" && grep -q 'class="obox engine"' "$OP"; then
      ok "the strip styles the app and the engine apart"
    else
      LAST="$(grep -o 'class="obox[^"]*"' "$OP")"
      bad "the strip styles the app and the engine apart"
    fi
  else
    bad "the one-pager did not build from the fixture"
  fi

  # The one-pager's top line is the brand alone: a brief's deck header is a template with
  # the pack name ("… · {name}"), which the line once fell back to and printed raw.
  run_case "the one-pager's top line is the brand, never the deck's header template" 0 \
    "$PY" -c 'import sys
sys.path.insert(0, sys.argv[1]); sys.path.insert(0, sys.argv[2])
import build_one_pager as b
got = b.eyebrow({}, {"deck": {"running_header": "Oracle AI & Data Solutions · {name}"}})
assert got == "Oracle AI & Data Solutions", got
print("ok")' "$PLUGIN/skills/build/one-pager/tools" "$TOOLS"

  # Four things the page said wrongly or twice (2026-12-09): the footnote printed was the
  # last price's, so a "to be defined" cell's note stood under a marked amount; an
  # indicative duration carried no mark; a caveat every tile's label already carries in
  # brackets was repeated under the strip; and the receiving box repeated the label its
  # arrow carries.
  "$PY" - "$WORK/pack/pack-spec.md" "$WORK/pack/pack-spec.opwords.md" "$TOOLS" <<'PYOPWORDS'
import sys
sys.path.insert(0, sys.argv[3])
import packspec
spec = packspec.load(sys.argv[1])[0]
tiers = spec["packages"]["tiers"]
tiers[0]["services_price"] = {"value": 110000, "currency": "EUR", "status": "indicative",
                              "footnote": "Indicative, confirmed at scoping."}
for tier in tiers[1:]:
    tier["services_price"] = {"status": "tbd", "footnote": "Set at scoping."}
    tier["infra_price_monthly"] = {"status": "tbd", "footnote": "Sized at scoping."}
tiers[1]["duration_weeks"] = dict(tiers[1].get("duration_weeks") or {"min": 12, "max": 20},
                                  status="indicative")
for kpi in spec["kpis"]:
    kpi["caveat"] = "Estimated."
    kpi["label"] = (kpi.get("label") or kpi.get("name") or "Measure").split(" (")[0] + " (estimated)"
    kpi.pop("one_pager_label", None)
problems = packspec.roundtrip_problems(spec, sys.argv[2])
if problems:
    sys.exit(problems[0])
open(sys.argv[2], "w", encoding="utf-8").write(packspec.dump(spec))
print("wrote the one-pager words variant")
PYOPWORDS
  if [ $? -eq 0 ]; then
    "$PY" "$PLUGIN/skills/build/one-pager/tools/build_one_pager.py" \
          "$WORK/pack/pack-spec.opwords.md" --out "$WORK/op-words" --no-pdf >/dev/null 2>&1
    run_case "the one-pager prints the marked price's own footnote, once of everything" 0 \
      "$PY" - "$WORK/op-words/workforce-optimization-one-pager-partner_print.html" <<'PYOPREAD'
import re, sys
page = open(sys.argv[1], encoding="utf-8").read()
body = re.sub(r"<style.*?</style>", "", page, flags=re.S)
if "Indicative, confirmed at scoping." not in body:
    sys.exit("the marked price's own footnote is not on the page")
if "* Set at scoping." in body or "* Sized at scoping." in body:
    sys.exit("a 'to be defined' cell's note is printed as the footnote")
if not re.search(r'weeks<sup class="fnmark">\*</sup>', body):
    sys.exit("the indicative duration carries no mark")
if re.search(r'<p class="caveat">\s*Estimated', body):
    sys.exit("the caveat is repeated under tiles that already say (estimated)")
print("footnote of the marked price; duration marked; caveat said once")
PYOPREAD
    expect "the one-pager words" "caveat said once"

    # The executive summary's three package lines are peers (2026-12-09): one type size for
    # all, a line too long for that size takes the brief's short line for its package
    # (`one_pager.tier_scope`) instead of being set smaller, and an indicative length
    # carries the price's mark, as on the deck and the one-pager.
    if "$PY" -c "import pptx" >/dev/null 2>&1; then
      run_case "the executive summary sets the package lines in one size and marks an indicative length" 0 \
        "$PY" - "$TOOLS" "$WORK/pack/pack-spec.opwords.md" "$WORK/exec-words" \
          "$PLUGIN/skills/build/exec-summary/tools/build_exec_summary.py" <<'PYEXECWORDS'
import os, subprocess, sys
sys.path.insert(0, sys.argv[1])
import packspec
from pptx import Presentation
spec = packspec.load(sys.argv[2])[0]
work = sys.argv[3]
os.makedirs(work, exist_ok=True)
tiers = spec["packages"]["tiers"]
long_line = ("Every site, region and business unit in one programme, with results tracked per unit, "
             "a recommended plan for each of them, scored scenarios beside it and a yearly review "
             "of what changed, agreed with every team that takes part in the work.")
short_line = "Every site and unit, with a plan for each."
tiers[-1]["scope_line"] = long_line
spec.setdefault("one_pager", {}).setdefault("tier_scope", {})[str(tiers[-1]["id"])] = short_line
# A named customer whose figures the brief attributes to someone else; an area that
# starts in the second package; a contact for the cut (2026-12-09).
spec["meta"]["source_engagement"]["customer"] = "Acme Rail"
spec["clearance"]["customer_name_allowed"] = dict(spec["clearance"].get("customer_name_allowed") or {}, internal=True)
for kpi in spec["kpis"]:
    kpi["attribution"] = {"named_when_allowed": "SoftServe", "otherwise": "SoftServe"}
first_area = str(spec["capabilities"][0]["area"])
for i, tier in enumerate(tiers):
    tier["size_tag"] = "SML"[min(i, 2)]
spec["packages"]["capability_handling"] = [
    {"area": "First area", "maps_to_feature_areas": [first_area],
     **{str(t["id"]): "Something" for t in tiers},
     "levels": {str(t["id"]): ("none" if i == 0 else "included") for i, t in enumerate(tiers)}}]
spec["contacts"] = dict(spec.get("contacts") or {}, internal={"name": "Pat Example", "email": "pat@softserveinc.com"})
path = os.path.join(work, "pack-spec.md")
open(path, "w", encoding="utf-8").write(packspec.dump(spec))
built = subprocess.run([sys.executable, sys.argv[4], path, "--out", work], capture_output=True, text=True)
if built.returncode:
    sys.exit("the executive summary did not build: " + (built.stderr or built.stdout)[-300:])
slide = Presentation(os.path.join(work, "workforce-optimization-exec-summary.pptx")).slides[0]
boxes = [(sh.text_frame.text, [r.font.size.pt for p in sh.text_frame.paragraphs for r in p.runs if r.font.size])
         for sh in slide.shapes if sh.has_text_frame and sh.text_frame.text.strip()]
texts = [t for t, _ in boxes]
if any(long_line[:40] in t for t in texts):
    sys.exit("the long package line is on the slide, not its short form")
sizes = []
for want in [str(t.get("scope_line") or "").rstrip(". ")[:30] for t in tiers[:-1]] + [short_line]:
    hit = [s for t, s in boxes if t.startswith(want) and s]
    if not hit:
        sys.exit("a package line is missing: %r" % want)
    sizes.append(hit[0][0])
if len(set(sizes)) != 1:
    sys.exit("the package lines are set in different sizes: %r" % sizes)
if not any(t.strip().endswith("weeks*") for t in texts):
    sys.exit("the indicative length carries no mark")
if any("ACME RAIL" in t.upper() for t in texts):
    sys.exit("the customer's name stands over figures the brief attributes to someone else")
if "PROOF OF VALUE" not in [t.strip() for t in texts] or "Figures from SoftServe." not in texts:
    sys.exit("the proof block does not say whose figures these are")
if any(t.strip().startswith("Estimated.") for t in texts):
    sys.exit("the footnote repeats a caveat every caption already carries")
if first_area + " · M" not in texts:
    sys.exit("an area that starts in the second package carries no letter")
notes = slide.notes_slide.notes_text_frame.text
if "Contact: Pat Example, pat@softserveinc.com." not in notes:
    sys.exit("the notes name no contact: %r" % notes)
print("one size for the package lines; short form used; length marked; proof attributed; contact in the notes")
PYEXECWORDS
      expect "the executive summary's package lines" "length marked"
    fi
  else
    bad "could not write the one-pager words variant"
  fi

  # the deck's architecture slide (needs python-pptx, like the deck sub-suite)
  DECK=""
  if "$PY" -c "import pptx" >/dev/null 2>&1; then
    "$PY" "$PLUGIN/skills/build/deck/tools/build_deck_v2.py" \
          "$WORK/pack/pack-spec.md" --out "$WORK/deck" >/dev/null 2>&1
    DECK="$WORK/deck/workforce-optimization-sales-deck.pptx"
    if [ -f "$DECK" ]; then
      run_case "the deck's architecture slide draws the model" 0 \
        "$PY" "$TOOLS/check_diagram.py" "$MODEL" --deck "$DECK"
      # the proof's partner block names NVIDIA only where the pack has an NVIDIA part
      # (2026-12-10: a pack with no NVIDIA component would have printed "+ NVIDIA")
      run_case "an NVIDIA pack's proof block is labelled for Oracle and NVIDIA" 0 \
        "$PY" -c 'import sys
from pptx import Presentation
texts = [sh.text_frame.text.strip() for s in Presentation(sys.argv[1]).slides
         for sh in s.shapes if sh.has_text_frame]
print(sorted(t for t in texts if t.startswith("VALUE FOR")))
sys.exit(0 if "VALUE FOR ORACLE + NVIDIA" in texts else 1)' "$DECK"
      run_case "a pack with no NVIDIA part labels the block for Oracle only" 0 \
        "$PY" -c 'import sys
sys.path.insert(0, sys.argv[1])
import build_deck_v2 as b
assert b.partner_label([{"vendor": "SoftServe"}, {"vendor": "Oracle"}]) == "VALUE FOR ORACLE"
assert b.partner_label([{"vendor": "NVIDIA"}]) == "VALUE FOR ORACLE + NVIDIA"
assert b.partner_label(None) == "VALUE FOR ORACLE"
print("ok")' "$PLUGIN/skills/build/deck/tools"
      # The deck's own check expects the builder's label: a pack with no NVIDIA part
      # built clean and then failed its check on "VALUE FOR ORACLE" (2026-12-10).
      NONV="$WORK/no-nvidia"
      mkdir -p "$NONV"
      cp "$WORK/pack/pack-spec.md" "$NONV/pack-spec.md"
      STACK="$("$PY" "$TOOLS/packspec.py" get "$NONV/pack-spec.md" architecture.stack | "$PY" -c 'import json, sys
stack = json.load(sys.stdin)
for layer in stack:
    if "nvidia" in str(layer.get("vendor", "")).lower():
        layer["vendor"] = "Oracle"
print(json.dumps(stack))')"
      "$PY" "$TOOLS/packspec.py" set "$NONV/pack-spec.md" architecture.stack "$STACK" >/dev/null 2>&1
      "$PY" "$PLUGIN/skills/build/deck/tools/build_deck_v2.py" "$NONV/pack-spec.md" --out "$NONV" >/dev/null 2>&1
      LAST="$("$PY" "$PLUGIN/skills/build/deck/tools/lint_deck.py" \
               "$NONV/workforce-optimization-sales-deck.pptx" --spec "$NONV/pack-spec.md" 2>&1)"
      expect "the deck check on a pack with no NVIDIA part" "proof slide's four labels"
      # Six two-way systems on one architecture slide: each pair keeps inside its own
      # row, so no two arrow labels overlap (2026-12-10: at the reference's separation
      # eleven labels piled on each other).
      CROWD="$WORK/crowded"
      mkdir -p "$CROWD"
      cp "$WORK/pack/pack-spec.md" "$CROWD/pack-spec.md"
      "$PY" - "$TOOLS" "$CROWD/pack-spec.md" <<'PYCROWD'
import json, subprocess, sys
tools, path = sys.argv[1], sys.argv[2]
def get(key):
    out = subprocess.run([sys.executable, tools + "/packspec.py", "get", path, key],
                         check=True, capture_output=True, text=True).stdout
    return json.loads(out)
names = ["Desk one", "Desk two", "Desk three", "Desk four", "Desk five", "Desk six"]
rows = {}
for side, data in (("inputs", "records in"), ("outputs", "changes back")):
    model = get("architecture." + side)[0]
    rows[side] = [dict(model, system=n, data=data) for n in names]
for side, value in rows.items():
    subprocess.run([sys.executable, tools + "/packspec.py", "set", path,
                    "architecture." + side, json.dumps(value)], check=True, capture_output=True)
PYCROWD
      "$PY" "$PLUGIN/skills/build/deck/tools/build_deck_v2.py" "$CROWD/pack-spec.md" --out "$CROWD" >/dev/null 2>&1
      run_case "six two-way systems: no two arrow labels overlap" 0 \
        "$PY" -c 'import sys
from pptx import Presentation
slide = Presentation(sys.argv[1]).slides[7]
labels = [sh for sh in slide.shapes if sh.has_text_frame
          and sh.text_frame.text.strip() in ("records in", "changes back")]
if len(labels) != 12:
    sys.exit("expected 12 arrow labels, found %d" % len(labels))
spans = sorted((sh.top, sh.top + sh.height) for sh in labels)
over = sum(1 for a, b in zip(spans, spans[1:]) if b[0] < a[1])
print("%d label(s) overlap the next" % over)
sys.exit(1 if over else 0)' "$CROWD/workforce-optimization-sales-deck.pptx"
      # A system name wider than the reference's column widens the column, so the
      # name keeps one line (2026-12-10: "Customer Data Management" on slide 8).
      LONG="$WORK/longname"
      mkdir -p "$LONG"
      cp "$WORK/pack/pack-spec.md" "$LONG/pack-spec.md"
      "$PY" - "$TOOLS" "$LONG/pack-spec.md" <<'PYLONG'
import json, subprocess, sys
tools, path = sys.argv[1], sys.argv[2]
def get(key):
    out = subprocess.run([sys.executable, tools + "/packspec.py", "get", path, key],
                         check=True, capture_output=True, text=True).stdout
    return json.loads(out)
names = ["Oracle Fusion Customer Data Management", "Desk two"]
for side, data in (("inputs", "records in"), ("outputs", "changes back")):
    model = get("architecture." + side)[0]
    value = [dict(model, system=n, data=data) for n in names]
    subprocess.run([sys.executable, tools + "/packspec.py", "set", path,
                    "architecture." + side, json.dumps(value)], check=True, capture_output=True)
PYLONG
      "$PY" "$PLUGIN/skills/build/deck/tools/build_deck_v2.py" "$LONG/pack-spec.md" --out "$LONG" \
        --fit-report > "$LONG/fit.txt" 2>&1
      run_case "a long system name widens its column and keeps one line" 0 \
        "$PY" -c 'import sys
from pptx import Presentation
if "OVER s 8 architecture.source" in open(sys.argv[2], encoding="utf-8").read():
    sys.exit("a system name still needs more than one line")
def walk(shapes):
    for sh in shapes:
        if sh.shape_type == 6:
            yield from walk(sh.shapes)
        else:
            yield sh
slide = Presentation(sys.argv[1]).slides[7]
box = [sh for sh in walk(slide.shapes) if sh.has_text_frame
       and sh.text_frame.text.strip() == "Oracle Fusion Customer Data Management"]
if not box:
    sys.exit("the long system box is missing")
w = box[0].width / 914400
print("column %.2f in" % w)
sys.exit(0 if w > 2.7 else 1)' "$LONG/workforce-optimization-sales-deck.pptx" "$LONG/fit.txt"
      # An engine the pack does not host (its layer's vendor is the customer's choice)
      # stands below the platform frame on slide 8 and under the platform box on the
      # one-pager, never inside them (2026-12-10: Microsoft Copilot drawn inside the
      # Oracle Cloud Infrastructure frame while the stack slide said OCI runs only the
      # connectors). Every other engine stays inside.
      EOUT="$WORK/engine-out"
      mkdir -p "$EOUT"
      "$PY" - "$TOOLS" "$WORK/pack/pack-spec.md" "$EOUT/pack-spec.md" <<'PYEOUT'
import sys
sys.path.insert(0, sys.argv[1])
import packspec, build_diagram
spec, _ = packspec.load(sys.argv[2])
build_diagram.engine_layer(spec)["vendor"] = "Customer's choice"
open(sys.argv[3], "w", encoding="utf-8").write(packspec.dump(spec))
PYEOUT
      run_case "an engine the customer brings is outside the platform; others stay inside" 0 \
        "$PY" -c 'import sys
sys.path.insert(0, sys.argv[1])
import packspec, build_diagram
inside = build_diagram.build_model(packspec.load(sys.argv[2])[0])
outside = build_diagram.build_model(packspec.load(sys.argv[3])[0])
assert inside["engine"]["outside"] is False, inside["engine"]
assert outside["engine"]["outside"] is True, outside["engine"]
print("ok")' "$TOOLS" "$WORK/pack/pack-spec.md" "$EOUT/pack-spec.md"
      "$PY" "$PLUGIN/skills/build/deck/tools/build_deck_v2.py" "$EOUT/pack-spec.md" --out "$EOUT" \
        --fit-report > "$EOUT/fit.txt" 2>&1
      run_case "slide 8 draws that engine below the platform frame, the app inside it" 0 \
        "$PY" -c 'import sys
from pptx import Presentation
slide = Presentation(sys.argv[1]).slides[7]
by_id = {sh.shape_id: sh for sh in slide.shapes}
frame, app, engine = by_id[17], by_id[23], by_id[32]
bottom = frame.top + frame.height
if not (frame.top < app.top and app.top + app.height < bottom):
    sys.exit("the app is not inside the platform frame")
if engine.top < bottom:
    sys.exit("the engine starts %.2f in above the frame bottom" % ((bottom - engine.top) / 914400))
if " OVER " in open(sys.argv[2], encoding="utf-8").read():
    sys.exit("the fit report has an OVER")
print("ok")' "$EOUT/workforce-optimization-sales-deck.pptx" "$EOUT/fit.txt"
      "$PY" "$PLUGIN/skills/build/one-pager/tools/build_one_pager.py" \
            "$EOUT/pack-spec.md" --out "$EOUT/op" --no-pdf >/dev/null 2>&1
      run_case "the one-pager draws that engine under the platform box, not inside it" 0 \
        "$PY" -c 'import re, sys
page = open(sys.argv[1], encoding="utf-8").read()
if not re.search(r"<div class=\"arch[^\"]* engine-out\"", page):
    sys.exit("the strip is not marked engine-out")
box = re.search(r"<div class=\"oci\">(.*?)<div class=\"oci-out\">", page, re.S)
if not box:
    sys.exit("no engine under the platform box")
if "obox engine" in box.group(1):
    sys.exit("the engine is still inside the platform box")
print("ok")' "$EOUT/op/workforce-optimization-one-pager-partner_print.html"
      # The site's strip since its round 22 (technology.diagram): the same composition at
      # the site's budgets, the customer's engine marked outside, every other one inside.
      run_case "the site's strip keeps its budgets and marks only that engine outside" 0 \
        "$PY" -c 'import json, subprocess, sys
def strip(spec):
    out = subprocess.run([sys.executable, sys.argv[1], spec, "--strip"], capture_output=True, text=True)
    if out.returncode:
        sys.exit(out.stderr)
    return json.loads(out.stdout)
words = lambda s: len(str(s or "").split())
inside, outside = strip(sys.argv[2]), strip(sys.argv[3])
if "outside" in inside["engine"]:
    sys.exit("an engine the pack hosts is marked outside")
if outside["engine"].get("outside") is not True:
    sys.exit("the engine the customer brings is not marked outside")
for d in (inside, outside):
    for key, cap in (("toPlatform", 10), ("fromPlatform", 10)):
        if words(d[key]) > cap:
            sys.exit("%s is %d words" % (key, words(d[key])))
    if words(d["source"].get("note")) > 14:
        sys.exit("the source box line is over 14 words")
    for box in ("app", "engine"):
        if words(d[box].get("note")) > 8:
            sys.exit("the %s line is over 8 words" % box)
    if len(d["destinations"]) > 2 or not d["platform"]["label"].startswith("Oracle"):
        sys.exit("more than two destination boxes, or a platform that is not Oracle")
print("ok")' "$PLUGIN/skills/listing/tools/diagram_to_site.py" "$WORK/pack/pack-spec.md" "$EOUT/pack-spec.md"
      run_case "the subline takes an before a vowel" 0 \
        "$PY" -c 'import sys
sys.path.insert(0, sys.argv[1])
import build_deck_v2 as b
assert b.article("Application management agents") == "an"
assert b.article("Workforce optimization") == "a"
assert b.article("") == "a"
print("ok")' "$PLUGIN/skills/build/deck/tools"
      run_case "a short product name never breaks across lines" 0 \
        "$PY" -c 'import sys
sys.path.insert(0, sys.argv[1])
sys.path.insert(0, sys.argv[2])
import build_deck_v2 as b
from deckkit import wrap_count, text_width_in
nb = "\u00a0"
got = b.keep_whole(["Oracle AI Agent Studio for Fusion Applications", "Microsoft Copilot",
                    "OpenAI Codex"], nb + "\u00b7 ")
assert got == ("Oracle AI Agent Studio for Fusion Applications" + nb + "\u00b7 Microsoft"
               + nb + "Copilot" + nb + "\u00b7 OpenAI" + nb + "Codex"), repr(got)
assert b.keep_whole(["Object Storage", "Identity and Access Management"], ", ") == (
    "Object" + nb + "Storage, Identity" + nb + "and" + nb + "Access" + nb + "Management")
# measured as PowerPoint sets it: a held pair moves to the next line whole
w = (text_width_in("aaaa bbbb", 12) + text_width_in("aaaa bbbb cccc", 12)) / 2
assert wrap_count("aaaa bbbb cccc dddd", 12, w) == 2
assert wrap_count("aaaa bbbb" + nb + "cccc dddd", 12, w) == 3
print("ok")' "$PLUGIN/skills/build/deck/tools" "$PLUGIN/shared/tools"
    else
      bad "the deck did not build from the fixture"
      DECK=""
    fi
  else
    say "  (deck slide skipped: $PY has no python-pptx)"
  fi

  # one node renamed: every artifact that still says the old name is drift
  "$PY" - "$MODEL" "$WORK/architecture-renamed.json" <<'EOF'
import json, sys
model = json.load(open(sys.argv[1], encoding="utf-8"))
model["sources"][0]["name"] = "Dispatch system of record"
json.dump(model, open(sys.argv[2], "w", encoding="utf-8"), indent=2, ensure_ascii=False)
EOF
  set -- "$TOOLS/check_diagram.py" "$WORK/architecture-renamed.json" \
         --site "$WORK/diagrams.js" --slug workforce-optimization
  [ -f "$OP" ] && set -- "$@" --one-pager "$OP"
  [ -n "$DECK" ] && set -- "$@" --deck "$DECK"
  run_case "a renamed node fails the check" 1 "$PY" "$@"
  expect "a renamed node" "Dispatch system of record"

  # a renamed DESTINATION: the one-pager draws every destination the deck does, so it
  # catches this too — the strip used to drop destination-only systems and the check
  # used to allow it, which is exactly the drift the one-model rule exists to stop.
  "$PY" - "$MODEL" "$WORK/architecture-renamed-dest.json" <<'EOF'
import json, sys
model = json.load(open(sys.argv[1], encoding="utf-8"))
only = [d for d in model["destinations"] if not d["writeback"]]
only[0]["name"] = "Analytics warehouse"
json.dump(model, open(sys.argv[2], "w", encoding="utf-8"), indent=2, ensure_ascii=False)
EOF
  if [ -f "$OP" ]; then
    run_case "a renamed destination fails on the one-pager" 1 \
      "$PY" "$TOOLS/check_diagram.py" "$WORK/architecture-renamed-dest.json" --one-pager "$OP"
    expect "a renamed destination" "Analytics warehouse" "BI"
  fi
  if [ -n "$DECK" ]; then
    run_case "a renamed destination fails on the deck" 1 \
      "$PY" "$TOOLS/check_diagram.py" "$WORK/architecture-renamed-dest.json" --deck "$DECK"
  fi
  run_case "a renamed destination fails on the site figure" 1 \
    "$PY" "$TOOLS/check_diagram.py" "$WORK/architecture-renamed-dest.json" \
    --site "$WORK/diagrams.js" --slug workforce-optimization

  run_case "a missing model is a usage error" 2 \
    "$PY" "$TOOLS/check_diagram.py" "$WORK/not-a-model.json" --site "$WORK/diagrams.js"

  # the spec itself is the model's source: the checkers and the site figure take it
  run_case "no renderer writes a model beside the spec" 1 test -e "$WORK/pack/architecture.json"
  printf 'window.SITE_DIAGRAMS = {\n' > "$WORK/diagrams-spec.js"
  "$PY" "$SITE_TOOL" "$WORK/pack/pack-spec.md" --slug workforce-optimization 2>/dev/null >> "$WORK/diagrams-spec.js"
  printf '};\n' >> "$WORK/diagrams-spec.js"
  set -- "$TOOLS/check_diagram.py" "$WORK/pack/pack-spec.md" \
         --site "$WORK/diagrams-spec.js" --slug workforce-optimization
  [ -f "$OP" ] && set -- "$@" --one-pager "$OP"
  [ -n "$DECK" ] && set -- "$@" --deck "$DECK"
  run_case "every artifact draws the model built from the spec" 0 "$PY" "$@"

  # a stale model file beside a spec is ignored: the deck draws the spec as it stands
  if [ -n "$DECK" ]; then
    mkdir -p "$WORK/stale"
    cp "$WORK/pack/pack-spec.md" "$WORK/stale/pack-spec.md"
    cp "$WORK/architecture-renamed.json" "$WORK/stale/architecture.json"
    "$PY" "$PLUGIN/skills/build/deck/tools/build_deck_v2.py" \
          "$WORK/stale/pack-spec.md" --out "$WORK/stale/deck" >/dev/null 2>&1
    run_case "a stale model file beside the spec does not reach the deck" 0 \
      "$PY" "$TOOLS/check_diagram.py" "$WORK/stale/pack-spec.md" \
      --deck "$WORK/stale/deck/workforce-optimization-sales-deck.pptx"
  fi

  # the icon the owner picked for an industry is the one on its card (the white render
  # the reference cards carry); the picker once wrote a key the deck never read (2026-09-24)
  if [ -n "$DECK" ]; then
    run_case "a picked industry icon reaches its card on the deck" 0 \
      "$PY" - "$TOOLS" "$WORK/pack/pack-spec.md" "$WORK/icons" \
        "$PLUGIN/skills/build/deck/tools/build_deck_v2.py" <<'EOF'
import hashlib, os, subprocess, sys
sys.path.insert(0, sys.argv[1])
import packspec
from PIL import Image
from pptx import Presentation
spec, _ = packspec.load(sys.argv[2])
work = sys.argv[3]
os.makedirs(os.path.join(work, "visuals"), exist_ok=True)
for colour, name in (((38, 40, 43, 255), "picked-ink.png"), ((255, 255, 255, 255), "picked-white.png")):
    img = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    img.paste(colour, (8, 8, 56, 56))
    img.save(os.path.join(work, "visuals", name))
spec["verticals"][0]["icon"] = {"file": "visuals/picked-ink.png", "file_white": "visuals/picked-white.png",
                                "name": "square", "source": "Tabler Icons", "licence": "MIT"}
open(os.path.join(work, "pack-spec.md"), "w", encoding="utf-8").write(packspec.dump(spec))
subprocess.run([sys.executable, sys.argv[4], os.path.join(work, "pack-spec.md"),
                "--out", os.path.join(work, "deck")], check=True, capture_output=True)
deck = Presentation(os.path.join(work, "deck", "workforce-optimization-sales-deck.pptx"))
want = hashlib.md5(open(os.path.join(work, "visuals", "picked-white.png"), "rb").read()).hexdigest()
blobs = [hashlib.md5(sh.image.blob).hexdigest() for sh in deck.slides[2].shapes if sh.shape_type == 13]
print("picked icon on the industries slide" if want in blobs else f"not found among {len(blobs)} pictures")
sys.exit(0 if want in blobs else 1)
EOF
  fi

  # a proof tile with no figure yet names its metric once: the caption under the name
  # says only how it will be measured (2026-12-10: "Revenue written off" sat over
  # "Revenue written off: to be measured in the proof of value")
  if [ -n "$DECK" ]; then
    run_case "a figure-less proof tile does not repeat its name" 0 \
      "$PY" - "$TOOLS" "$WORK/pack/pack-spec.md" "$WORK/figureless" \
        "$PLUGIN/skills/build/deck/tools/build_deck_v2.py" <<'EOF'
import os, re, subprocess, sys
sys.path.insert(0, sys.argv[1])
import packspec, specfmt
from pptx import Presentation
spec, _ = packspec.load(sys.argv[2])
work = sys.argv[3]
os.makedirs(work, exist_ok=True)
for k in spec["kpis"]:
    if k.get("kind") == "business":
        k["figure"] = "-"
        for key in ("figure_status", "caveat", "attribution"):
            k.pop(key, None)
        k["label"] = re.sub(r"\s*[↑↓→]+\s*$", "", k.get("chip") or "") or k["name"]
open(os.path.join(work, "pack-spec.md"), "w", encoding="utf-8").write(packspec.dump(spec))
subprocess.run([sys.executable, sys.argv[4], os.path.join(work, "pack-spec.md"),
                "--out", os.path.join(work, "deck")], check=True, capture_output=True)
deck = Presentation(os.path.join(work, "deck", "workforce-optimization-sales-deck.pptx"))
texts = [sh.text_frame.text.strip() for sh in deck.slides[4].shapes if sh.has_text_frame]
tail = ": " + specfmt.FIGURELESS_PHRASE
repeats = [t for t in texts if t.endswith(tail) and t[:-len(tail)].casefold() in {x.casefold() for x in texts}]
bare = [t for t in texts if t.casefold() == specfmt.FIGURELESS_PHRASE.casefold()]
print(f"repeated: {repeats}" if repeats else f"{len(bare)} tile(s) say only how they will be measured")
sys.exit(0 if bare and not repeats else 1)
EOF
    # the one-pager's strip, from the same figure-less brief (HTML only)
    run_case "a figure-less tile on the one-pager does not repeat its name" 0 \
      "$PY" - "$WORK/figureless" "$PLUGIN/skills/build/one-pager/tools/build_one_pager.py" <<'EOF'
import html, os, re, subprocess, sys
work = sys.argv[1]
subprocess.run([sys.executable, sys.argv[2], os.path.join(work, "pack-spec.md"),
                "--out", os.path.join(work, "op"), "--no-pdf"], capture_output=True)
page = open(os.path.join(work, "op", "workforce-optimization-one-pager-partner_print.html"),
            encoding="utf-8").read()
tiles = re.findall(r'<div class="num num-text">(.*?)</div>\s*(?:<div class="lbl">(.*?)</div>)?', page, re.S)
same = lambda a, b: html.unescape(a).strip().casefold() == html.unescape(b).strip().casefold()
repeats = [(n, l) for n, l in tiles if l and same(n, l)]
print(f"repeated: {repeats}" if repeats else f"{len(tiles)} figure-less tile(s), none repeats its name")
sys.exit(0 if tiles and not repeats else 1)
EOF
    # the same page names each metric once: with no figures the tiles name the metrics,
    # so the solution's chips would say them a second time (2026-12-10)
    run_case "a figure-less one-pager names each metric once" 0 \
      "$PY" - "$WORK/figureless" <<'EOF'
import html, os, re, sys
page = open(os.path.join(sys.argv[1], "op", "workforce-optimization-one-pager-partner_print.html"),
            encoding="utf-8").read()
plain = lambda s: html.unescape(re.sub(r"<[^>]+>", "", s)).replace("↑", "").replace("↓", "").strip().casefold()
tiles = {plain(t) for t in re.findall(r'<div class="num num-text">(.*?)</div>', page, re.S)}
chips = [plain(c) for c in re.findall(r'<div class="kpi">(.*?)</div>', page, re.S)]
twice = [c for c in chips if c in tiles]
print(f"named twice: {twice}" if twice else f"{len(tiles)} tile(s), {len(chips)} chip(s), none named twice")
sys.exit(0 if tiles and not twice else 1)
EOF
    # the executive summary from the same figure-less brief: with no figure there is no
    # "proof of value at …" line claiming a proof that never ran, a "To be defined" length
    # is the grey absent line, and the default header carries no em-dash (2026-12-10)
    run_case "a figure-less summary claims no proof of value and sets no placeholder as a length" 0 \
      "$PY" - "$TOOLS" "$WORK/figureless" "$PLUGIN/skills/build/exec-summary/tools/build_exec_summary.py" <<'EOF'
import os, subprocess, sys
sys.path.insert(0, sys.argv[1])
import packspec
from pptx import Presentation
work = sys.argv[2]
spec, _ = packspec.load(os.path.join(work, "pack-spec.md"))
spec["packages"]["tiers"][1]["duration_label"] = "To be defined"
(spec.get("exec_summary") or {}).pop("running_header", None)
variant = os.path.join(work, "es")
os.makedirs(variant, exist_ok=True)
open(os.path.join(variant, "pack-spec.md"), "w", encoding="utf-8").write(packspec.dump(spec))
r = subprocess.run([sys.executable, sys.argv[3], os.path.join(variant, "pack-spec.md"), "--out", variant],
                   capture_output=True, text=True)
pptx = [f for f in os.listdir(variant) if f.endswith(".pptx")]
if not pptx:
    sys.exit("no slide built: " + r.stderr[-400:])
slide = Presentation(os.path.join(variant, pptx[0])).slides[0]
texts = [sh.text_frame.text.strip() for sh in slide.shapes if sh.has_text_frame]
bad = []
if any("proof of value at" in t.lower() for t in texts): bad.append("a proof of value is claimed")
if "Duration: to be defined" not in texts: bad.append("no grey absent line for the length")
if "To be defined" in texts: bad.append("the placeholder is set as a length")
header = [t for t in texts if t.startswith("Oracle AI & Data Solutions")]
if not header or "—" in header[0] or " · " not in header[0]:
    bad.append("the default header is not joined with the house separator: %r" % header)
print("\n".join(bad) or "no claim, no placeholder length, the header joined with a middle dot")
sys.exit(1 if bad else 0)
EOF
  fi
fi

# The one-pager's proof line names whose proof it is by the executive summary's test
# (specfmt.proof_attributable): with no figure and no attribution the brief writes, the
# fallback "In delivery with <customer>" claimed a delivery that never ran, and the caveat
# says where the case comes from instead; a figure still prints "Delivered with …"
# (2026-12-10, the vehicle exception review pack, built from a demo on scripted data).
if [ -f "$WORK/pack/pack-spec.md" ]; then
  OPPROOF="$WORK/op-proof"
  "$PY" - "$TOOLS" "$WORK/pack/pack-spec.md" "$OPPROOF" <<'PYOPPROOF'
import os, sys
sys.path.insert(0, sys.argv[1])
import packspec
spec, _ = packspec.load(sys.argv[2])
for key in ("proof_story", "proof_story_anonymized", "proof_caveat"):
    (spec.get("one_pager") or {}).pop(key, None)
def write(data, name):
    os.makedirs(os.path.join(sys.argv[3], name), exist_ok=True)
    open(os.path.join(sys.argv[3], name, "pack-spec.md"), "w", encoding="utf-8").write(packspec.dump(data))
write(spec, "figured")
for k in spec["kpis"]:
    if str(k.get("kind") or "business") != "technical":
        k["figure"] = "-"
        for key in ("figure_status", "caveat", "attribution"):
            k.pop(key, None)
spec["meta"]["source_engagement"]["divergence_line"] = "Today: a demo on scripted data for an appliance maker."
write(spec, "demo-only")
PYOPPROOF
  for v in figured demo-only; do
    "$PY" "$PLUGIN/skills/build/one-pager/tools/build_one_pager.py" "$OPPROOF/$v/pack-spec.md" \
      --out "$OPPROOF/$v/op" --channel partner_print --no-pdf >/dev/null 2>&1
  done
  run_case "a figure-less, demo-only one-pager claims no delivery and says where the case comes from" 0 \
    "$PY" - "$OPPROOF/demo-only/op" <<'EOF'
import glob, html, re, sys
pages = glob.glob(sys.argv[1] + "/*-one-pager-partner_print.html")
if not pages:
    sys.exit("no page built")
page = html.unescape(open(pages[0], encoding="utf-8").read())
head = re.search(r'<div class="proof-head">.*?<p>(.*?)</p>', page, re.S)
caveat = re.search(r'<p class="caveat">(.*?)</p>', page, re.S)
bad = []
if "In delivery with" in page: bad.append("prints 'In delivery with'")
if "Delivered with" in page: bad.append("prints 'Delivered with'")
if not head or "Proof of value on live field-service data" not in head.group(1): bad.append("the story lost its text")
if not caveat or "Today: a demo on scripted data" not in caveat.group(1): bad.append("the caveat does not say where the case comes from")
print("\n".join(bad) or "no attribution, the story alone, the divergence line under the strip")
sys.exit(1 if bad else 0)
EOF
  run_case "a one-pager with figures still says Delivered with …" 0 \
    "$PY" - "$OPPROOF/figured/op" <<'EOF'
import glob, html, sys
pages = glob.glob(sys.argv[1] + "/*-one-pager-partner_print.html")
page = html.unescape(open(pages[0], encoding="utf-8").read()) if pages else ""
ok = "Delivered with " in page and "In delivery with" not in page
print("Delivered with … printed" if ok else "no 'Delivered with' line")
sys.exit(0 if ok else 1)
EOF
fi

# The summary's tree holds about ten rows: the brief names what it leaves off, an area with
# nothing left goes too, and a name that matches nothing stops the build. The PoV's criteria
# read as one sentence after its scope, and a partner cut's notes say the prices are to be
# defined rather than "no prices" (2026-12-10, the vehicle exception review summary).
if [ -f "$WORK/pack/pack-spec.md" ] && "$PY" -c "import pptx" >/dev/null 2>&1; then
  "$PY" - "$TOOLS" "$WORK/pack/pack-spec.md" "$WORK/tree" <<'PYTREE'
import copy, os, sys
sys.path.insert(0, sys.argv[1])
import packspec
spec = packspec.load(sys.argv[2])[0]
work = sys.argv[3]
os.makedirs(work, exist_ok=True)
feature = copy.deepcopy(spec["capabilities"][0]["categories"][0]["features"][0])
def area(name, cats):
    return {"area": name, "customization_scope_area": spec["capabilities"][0].get("customization_scope_area", "-"),
            "categories": [{"name": c, "features": [dict(feature, name=f"{c} feature")]} for c in cats]}
spec["capabilities"] = [area("Seeing the site", ["Vehicles and plates", "Watch list"]),
                        area("Safety alerts", ["Site safety"]),
                        area("Visits and records", ["Site records", "Matching"])]
spec["packages"].pop("capability_handling", None)
spec["kpis"] += [{"name": n, "kind": "technical", "figure": "-", "direction": "up",
                  "formula": f"{n} / checked", "source": "test"} for n in ("visits matched right", "alerts on time")]
for tier in spec["packages"]["tiers"]:
    tier["services_price"] = {"status": "tbd"}
    tier["infra_price_monthly"] = {"status": "tbd"}
spec.setdefault("exec_summary", {})["capabilities_left_off"] = "Watch list; Site safety"
open(os.path.join(work, "trimmed.md"), "w", encoding="utf-8").write(packspec.dump(spec))
spec["exec_summary"]["capabilities_left_off"] = "Watch lists"
open(os.path.join(work, "typo.md"), "w", encoding="utf-8").write(packspec.dump(spec))
spec["exec_summary"].pop("capabilities_left_off")
spec["capabilities"] = [area(f"Area {i}", [f"Category {i}a", f"Category {i}b"]) for i in range(6)]
open(os.path.join(work, "long.md"), "w", encoding="utf-8").write(packspec.dump(spec))
PYTREE
  if [ -f "$WORK/tree/trimmed.md" ]; then
    run_case "the summary's tree leaves off what the brief names" 0 \
      "$PY" - "$WORK/tree" "$PLUGIN/skills/build/exec-summary/tools/build_exec_summary.py" <<'EOF'
import os, subprocess, sys
from pptx import Presentation
work = sys.argv[1]
r = subprocess.run([sys.executable, sys.argv[2], os.path.join(work, "trimmed.md"), "--out",
                    os.path.join(work, "out"), "--channel", "partner_print"], capture_output=True, text=True)
pptx = [f for f in os.listdir(os.path.join(work, "out"))] if os.path.isdir(os.path.join(work, "out")) else []
if r.returncode or not pptx:
    sys.exit("no slide built: " + (r.stderr or r.stdout)[-400:])
slide = Presentation(os.path.join(work, "out", pptx[0])).slides[0]
texts = [sh.text_frame.text.strip() for sh in slide.shapes if sh.has_text_frame]
notes = slide.notes_slide.notes_text_frame.text if slide.has_notes_slide else ""
bad = []
for kept in ("Vehicles and plates", "Site records", "Matching", "Visits and records"):
    if kept not in texts: bad.append(f"{kept!r} is missing")
for gone in ("Watch list", "Site safety", "Safety alerts"):
    if gone in texts: bad.append(f"{gone!r} is still in the tree")
pov = [t for t in texts if "Proof accepted when" in t]
if not pov or "when:" in pov[0] or not pov[0].endswith("visits matched right and alerts on time."):
    bad.append(f"the criteria do not read as one sentence: {pov}")
if not notes.startswith("Partner print cut: prices to be defined"):
    bad.append(f"the notes misname the cut or its prices: {notes[:90]!r}")
print("\n".join(bad) or "two rows and an emptied area left off; criteria one sentence; notes name the partner cut")
sys.exit(1 if bad else 0)
EOF
    run_case "a name the summary leaves off that matches nothing stops the build" 2 \
      "$PY" "$PLUGIN/skills/build/exec-summary/tools/build_exec_summary.py" \
        "$WORK/tree/typo.md" --out "$WORK/tree/typo"
    expect "the unknown name" "'Watch lists'"
    run_case "a tree above ten rows still builds" 0 \
      "$PY" "$PLUGIN/skills/build/exec-summary/tools/build_exec_summary.py" \
        "$WORK/tree/long.md" --out "$WORK/tree/long"
    expect "a tree above ten rows" "12 rows, above the card's 10"
  else
    bad "could not write the tree variants"
  fi
fi

# A figure-less proof tile says its metric's name once: a caption that only lengthens the
# short name is printed alone, in the label style; one that says something else still
# prints under it. A partner cut's notes say "prices included where defined" when some
# tiers are priced and others are not, and speak of no customer the slide does not name
# (2026-12-10, the application management agents summary: "Time to resolve" over "Time to
# resolve an incident", and notes that put a customer behind an illustrative case).
if [ -f "$WORK/pack/pack-spec.md" ] && "$PY" -c "import pptx" >/dev/null 2>&1; then
  run_case "the summary names a figure-less metric once, and its notes claim no hidden customer" 0 \
    "$PY" - "$TOOLS" "$WORK/pack/pack-spec.md" "$WORK/es-notes" \
      "$PLUGIN/skills/build/exec-summary/tools/build_exec_summary.py" <<'EOF'
import os, subprocess, sys
sys.path.insert(0, sys.argv[1])
import packspec
from pptx import Presentation
spec = packspec.load(sys.argv[2])[0]
work = sys.argv[3]
os.makedirs(work, exist_ok=True)
business = [k for k in spec["kpis"] if k.get("kind") == "business"]
for k in business:
    k["figure"] = "-"
    for key in ("figure_status", "caveat", "attribution"):
        k.pop(key, None)
business[0].update(chip="Planning time ↓", label="Planning time for a region's plan")
business[1].update(chip="Productivity ↑", label="Jobs completed per technician")
for tier in spec["packages"]["tiers"][1:]:
    tier["services_price"] = {"status": "tbd"}
spec["meta"].setdefault("source_engagement", {})["customer"] = "Acme Test"
spec["clearance"]["customer_name_allowed"]["partner_print"] = False
path = os.path.join(work, "pack-spec.md")
open(path, "w", encoding="utf-8").write(packspec.dump(spec))
r = subprocess.run([sys.executable, sys.argv[4], path, "--out", os.path.join(work, "out"),
                    "--channel", "partner_print"], capture_output=True, text=True)
out = os.path.join(work, "out")
pptx = [f for f in os.listdir(out) if f.endswith(".pptx")] if os.path.isdir(out) else []
if r.returncode or not pptx:
    sys.exit("no slide built: " + (r.stderr or r.stdout)[-400:])
slide = Presentation(os.path.join(out, pptx[0])).slides[0]
frames = [[p.text.strip() for p in sh.text_frame.paragraphs if p.text.strip()]
          for sh in slide.shapes if sh.has_text_frame]
notes = slide.notes_slide.notes_text_frame.text.splitlines()[0] if slide.has_notes_slide else ""
bad = []
if ["Planning time for a region's plan"] not in frames:
    bad.append("the lengthened caption is not the tile's one name")
if ["Planning time"] in frames or any(f[:1] == ["Planning time"] for f in frames):
    bad.append("the short name still stands over its own caption")
if ["Productivity", "Jobs completed per technician"] not in frames:
    bad.append("a caption that says something else no longer prints under the name")
if notes != "Partner print cut: prices included where defined.":
    bad.append(f"the notes misstate the prices or speak of a customer: {notes!r}")
print("\n".join(bad) or "one name per figure-less tile; notes: some prices, no hidden customer")
sys.exit(1 if bad else 0)
EOF
fi

# A second source rides the strip's first box after "with": a common noun keeps the
# lower case the brief writes it in, a product name or an acronym its capitals
# (2026-12-10: "with Tills, site controllers and booking systems").
run_case "a source named after 'with' keeps the brief's own case" 0 \
  env PYTHONPATH="$TOOLS:$PLUGIN/skills/build/one-pager/tools" "$PY" -c 'import sys
import build_one_pager as op
spec = {"workflow": {"inputs": ["Read from the tills and the booking systems."]},
        "source": "request-form; oracle-fusion-scm export", "contacts": {"x": "someone@oracle.com"}}
words = op._prose_words(spec)
bad = []
if op._inline_name("Tills, site controllers and booking systems", words) != "tills, site controllers and booking systems":
    bad.append("a common noun kept its capital")
if op._inline_name("Oracle Fusion Cloud SCM", words) != "Oracle Fusion Cloud SCM":
    bad.append("a product name lost its capital")
if op._inline_name("OCI Object Storage", words) != "OCI Object Storage":
    bad.append("an acronym changed")
customer = op._prose_words({"problem": "Every customer record is checked by the customer team."})
if op._inline_name("Customer Data Management", customer) != "Customer Data Management":
    bad.append("a Title Case product name lost its capital")
if op._inline_name("Customer records", customer) != "customer records":
    bad.append("a common noun led by a prose word kept its capital")
print("\n".join(bad) or "each name keeps the case the brief writes it in")
sys.exit(1 if bad else 0)'
# ... and the diagram check accepts that lower-case letter after "with" or "; " only
run_case "the diagram check reads a source's lower-case first letter only after 'with'" 0 \
  env PYTHONPATH="$TOOLS" "$PY" -c 'import sys
import check_diagram as cd
name = "Tills, site controllers and booking systems"
bad = []
if not cd.carried(name, "Site device and cameras with tills, site controllers and booking systems: sessions"):
    bad.append("the rider form was refused")
if not cd.carried(name, "with A: x; tills, site controllers and booking systems: y"): bad.append("a second rider was refused")
if cd.carried(name, "Review the tills, site controllers and booking systems"): bad.append("a lower-case name elsewhere passed")
print("\n".join(bad) or "exact everywhere but the rider form")
sys.exit(1 if bad else 0)'

# A timeline that only says "To be defined" prints as the grey to-be-defined price cells
# beside it, not as a duration in value type (2026-12-10).
run_case "a to-be-defined timeline prints like the price cells beside it" 0 \
  env PYTHONPATH="$TOOLS:$PLUGIN/skills/build/one-pager/tools" "$PY" -c 'import sys
import build_one_pager as op
bad = [t for t in ({"duration_label": "To be defined"}, {"duration_label": "to be defined."}, {})
       if op.duration(t) != op.TBD]
if ">To be defined<" not in op.TBD: bad.append("the cell does not read as the deck and the editorial card: %r" % op.TBD)
if op.duration({"duration_label": "6 weeks"}) != "6 weeks": bad.append("a real duration changed")
print(bad or "to-be-defined timelines print as the price cells do")
sys.exit(1 if bad else 0)'

# ------------------------------------------ the figure-less metric caveat, one wording
# Where no cleared figure stands, the deck's proof tiles, the one-pager's strip and the
# executive summary all say "to be measured in the proof of value"; the one-pager and
# the executive summary add "results to follow." One wording, held in shared/tools/
# specfmt.py and used by all three builders, so the artifacts of one pack cannot
# disagree on tense (2026-09-23).
say ""
say "the figure-less metric caveat"
run_case "specfmt holds the words" 0 \
  env PYTHONPATH="$TOOLS" "$PY" -c 'import sys, specfmt
ok = (specfmt.FIGURELESS_PHRASE == "to be measured in the proof of value"
      and specfmt.FIGURELESS_CAVEAT == "To be measured in the proof of value; results to follow.")
sys.exit(0 if ok else 1)'
for f in deck/tools/build_deck_v2.py one-pager/tools/build_one_pager.py \
         exec-summary/tools/build_exec_summary.py; do
  run_case "$(basename "$f") prints specfmt's words" 0 \
    grep -q "FIGURELESS_" "$PLUGIN/skills/build/$f"
  run_case "$(basename "$f") carries no copy of them" 1 \
    grep -q -i "to be measured in the proof of value" "$PLUGIN/skills/build/$f"
done

# ----------------------------------------------- one price format on every artifact
# The deck and the executive summary once printed EUR 2,000,000 as "€2000K" while the
# one-pager printed "€2M", from two formatters. The amount now comes from
# shared/tools/specfmt.py for every builder; the builders agree on every case below.
say ""
say "one price format on every artifact"
if "$PY" -c "import pptx" >/dev/null 2>&1; then
  SKILLS_DIR="$PLUGIN/skills/build"
  run_case "specfmt, the deck kit and the one-pager print one amount" 0 \
    env PYTHONPATH="$TOOLS:$SKILLS_DIR/one-pager/tools" "$PY" -c 'import html, sys
import deckkit, build_one_pager as op
cases = [({"value": 2000000, "currency": "EUR"}, "€2M"),
         ({"range": [300000, 1500000], "currency": "EUR"}, "€300K–€1.5M"),
         ({"range": [300000, 500000], "currency": "EUR"}, "€300–500K"),
         ({"value": 90000, "currency": "EUR"}, "€90K"),
         ({"value": 1500, "currency": "USD"}, "$1.5K")]
bad = []
for block, want in cases:
    deck = deckkit.fmt_price(block)[0]
    page = html.unescape(op.money(block))
    if deck != want or page != want:
        bad.append(f"{block}: deck {deck!r}, one-pager {page!r}, want {want!r}")
print("\n".join(bad) or "all agree")
sys.exit(1 if bad else 0)'
else
  say "  (skipped: python-pptx is not installed)"
fi

# The duration too: the one-pager honoured `duration_label` while the deck and the
# executive summary ignored it (2026-09-24). One function, three builders.
say ""
say "one duration format on every artifact"
if "$PY" -c "import pptx" >/dev/null 2>&1; then
  run_case "specfmt, the deck kit and the one-pager print one duration" 0 \
    env PYTHONPATH="$TOOLS:$PLUGIN/skills/build/one-pager/tools" "$PY" -c 'import html, sys
import deckkit, build_one_pager as op
cases = [({"duration_weeks": {"min": 4, "max": 8}}, "4–8 weeks"),
         ({"duration_weeks": {"target": 6}}, "6 weeks"),
         ({"duration_weeks": 10}, "10 weeks"),
         ({"duration_label": "6 weeks, then monthly", "duration_weeks": {"target": 6}}, "6 weeks, then monthly")]
bad = []
for tier, want in cases:
    deck = deckkit.fmt_duration(tier)
    page = html.unescape(op.duration(tier))
    if deck != want or page != want:
        bad.append(f"{tier}: deck {deck!r}, one-pager {page!r}, want {want!r}")
print("\n".join(bad) or "all agree")
sys.exit(1 if bad else 0)'
else
  say "  (skipped: python-pptx is not installed)"
fi

# A paragraph on the one-pager never ends on a line of one or two words: its last three
# words are joined by no-break spaces. A short line (a chip, a label) is left alone.
run_case "the one-pager keeps a paragraph's last three words together" 0 \
  env PYTHONPATH="$TOOLS:$PLUGIN/skills/build/one-pager/tools" "$PY" -c 'import sys
import build_one_pager as op
nb = "\u00a0"
long = "Teams check every bid and budget against what past projects took, record by record."
want = "Teams check every bid and budget against what past projects took, record" + nb + "by" + nb + "record."
bad = []
if op.bind_tail(long) != want: bad.append("long line: %r" % op.bind_tail(long))
if op.bind_tail("Research time down") != "Research time down": bad.append("a short line was bound")
if op.bind_tail(None) is not None: bad.append("an absent value was changed")
pts = op.bind_points([{"label": "A", "text": "file exports only during the proof"}])
if pts[0]["text"] != "file exports only during" + nb + "the" + nb + "proof": bad.append("bullet: %r" % pts[0]["text"])
print("\n".join(bad) or "tails bound")
sys.exit(1 if bad else 0)'

# Every write-back rides the strip's one return arrow. A pack writing back to five
# systems once printed the first one's data only, and check_diagram failed the page on
# the other four (2026-12-10). Each is named, the box's own system first.
run_case "the strip's return arrow carries every write-back" 0 \
  env PYTHONPATH="$TOOLS:$PLUGIN/skills/build/one-pager/tools" "$PY" -c 'import sys
import build_one_pager as op
def model(dests):
    return {"sources": [{"name": "Work board", "data": "tickets"},
                        {"name": "Quoting app", "data": "quotes"},
                        {"name": "Rules app", "data": "rule decisions"}],
            "destinations": dests,
            "app": {"name": "Pack by SoftServe", "line": "does it"},
            "engine": {"name": "Engine", "line": "runs it"},
            "platform": {"label": "Oracle Cloud Infrastructure", "services": ["Object Storage"]}}
bad = []
op.architecture_model = lambda spec, channel="partner_print": model([
    {"name": "Rules app", "data": "rule fixes", "writeback": True},
    {"name": "Work board", "data": "build tasks", "writeback": True}])
label = op._flow_from_architecture({})["from_platform_label"]
if label != "Work board: build tasks; Rules app: rule fixes": bad.append("several: %r" % label)
op.architecture_model = lambda spec, channel="partner_print": model([
    {"name": "Work board", "data": "build tasks", "writeback": True}])
label = op._flow_from_architecture({})["from_platform_label"]
if label != "build tasks": bad.append("one: %r" % label)
print("\n".join(bad) or "every write-back on the arrow")
sys.exit(1 if bad else 0)'

# ------------------------------------ the listing inserter writes the kit-links entry
# Site round 12 moved every kit link into links.json at the site's root, and the
# site's checker fails a product with no entry there, so the inserter writes one in
# the same run as the catalog entry: six keys in the site's order, all "" except
# the walkthrough's path. A dry run writes nothing, and a slug the file already
# carries is refused before anything is written (2026-09-23).
say ""
say "insert-product.mjs --links"
if ! command -v node >/dev/null 2>&1; then
  say "  (skipped: no node)"
else
  INSERTER="$PLUGIN/skills/listing/tools/insert-product.mjs"
  LK="$WORK/links-site"
  mkdir -p "$LK"
  cat > "$LK/content.js" <<'EOF'
window.SITE_CONTENT = {
  products: [
    { slug: "existing-pack", name: "Existing pack" }
  ]
};
EOF
  cp "$LK/content.js" "$LK/content.pristine.js"
  cat > "$LK/entry.js" <<'EOF'
/* one product object literal, as the listing skill writes it */
{
  slug: "new-pack",
  name: "New pack"
}
EOF
  cat > "$LK/links.json" <<'EOF'
{
  "siteUrl": "",
  "products": {
    "existing-pack": {
      "onePager": "",
      "salesDeck": "",
      "featureList": "",
      "interactiveDemo": "",
      "interactiveDemoArtifact": "",
      "video": ""
    }
  }
}
EOF
  cp "$LK/links.json" "$LK/links.before.json"

  run_case "a dry run with --links" 0 \
    node "$INSERTER" --content "$LK/content.js" --entry "$LK/entry.js" \
    --links "$LK/links.json" --demo-path demo/new-pack/index.html --dry-run
  expect "the dry run" "links.json kit-links entry added" "nothing written"
  run_case "the dry run left links.json as it was" 0 cmp -s "$LK/links.before.json" "$LK/links.json"

  run_case "--demo-path without --links is a usage error" 2 \
    node "$INSERTER" --content "$LK/content.js" --entry "$LK/entry.js" \
    --demo-path demo/new-pack/index.html --dry-run

  run_case "a real run with --links" 0 \
    node "$INSERTER" --content "$LK/content.js" --entry "$LK/entry.js" \
    --links "$LK/links.json" --demo-path demo/new-pack/index.html
  run_case "links.json carries the new entry, the other five keys empty" 0 \
    "$PY" -c 'import json, sys
e = json.load(open(sys.argv[1], encoding="utf-8"))["products"]["new-pack"]
print(",".join(e)); print(e["interactiveDemo"])
sys.exit(0 if all(v == "" for k, v in e.items() if k != "interactiveDemo") else 1)' "$LK/links.json"
  expect "the new entry" "onePager,salesDeck,featureList,interactiveDemo,interactiveDemoArtifact,video" \
    "demo/new-pack/index.html"

  # Against the untouched catalog, so the links check (not the catalog's own
  # duplicate check) is the one that has to refuse.
  run_case "a slug links.json already carries is refused" 1 \
    node "$INSERTER" --content "$LK/content.pristine.js" --entry "$LK/entry.js" \
    --links "$LK/links.json"
  expect "the refusal" "already carries" "nothing written"
  run_case "the refused run left its catalog as it was" 0 cmp -s "$LK/content.js.bak" "$LK/content.pristine.js"

  # Under a site.manifest.json the backups leave the site's tree for its git-ignored
  # .work/insert-product/<timestamp>/: the site repo autosyncs, so a .bak beside
  # content.js would be committed (2026-09-23). The runs above have no manifest
  # above them and keep the old place, beside the file.
  say ""
  say "insert-product.mjs backups under a site manifest"
  MSITE="$WORK/manifest-site"
  mkdir -p "$MSITE/site/data"
  printf '{ "paths": { "content": "site/data/content.js" } }\n' > "$MSITE/site.manifest.json"
  cp "$LK/content.pristine.js" "$MSITE/site/data/content.js"
  run_case "a real run under a site manifest" 0 \
    node "$INSERTER" --content "$MSITE/site/data/content.js" --entry "$LK/entry.js"
  expect "the run under a manifest" ".work/insert-product/"
  BAK="$(find "$MSITE/.work/insert-product" -type f -name content.js 2>/dev/null | head -1)"
  run_case "the backup landed under .work/insert-product/" 0 test -f "$BAK"
  run_case "the backup is the catalog as it was" 0 cmp -s "$BAK" "$LK/content.pristine.js"
  run_case "no backup beside the file" 1 test -e "$MSITE/site/data/content.js.bak"

  # Since the site's round 22 the product page draws the strip from the entry's own
  # technology.diagram and content.js has no media map, so --figure-alt, which wrote
  # that map's entry, is refused before anything is written (2026-12-10).
  say ""
  say "insert-product.mjs: --figure-alt is retired"
  cp "$LK/content.pristine.js" "$WORK/figure-alt.js"
  run_case "--figure-alt is refused" 2 \
    node "$INSERTER" --content "$WORK/figure-alt.js" --entry "$LK/entry.js" --figure-alt "A figure"
  expect "the refusal" "retired" "technology.diagram"
  run_case "the refused run left the catalog as it was" 0 cmp -s "$WORK/figure-alt.js" "$LK/content.pristine.js"

  # A site at its contract round 32 (2026-12-10). The entry goes in before the
  # accelerator, which the site keeps last in products[] and productOrder (§74), above
  # the accelerator's heading comment and outside its marked region; the new entry
  # gets its own BEGIN/END markers. --before walks the array's own elements: the old
  # regex matched the first `{` line in the file (here the nav), so it always failed.
  # content-case.js re-cases older entries by index, so an insert that would shift one
  # is refused. A retired shape (technology.narrative, jumpstart), an entry with no
  # strip, or a quoted engine.outside is refused before anything is written; round
  # 32's engine.outside: true goes in. The live content.js calls window.brandAsset(),
  # defined by the site's assets/brand.js, which the inserter runs first.
  say ""
  say "insert-product.mjs on a round-32 site"
  R32="$WORK/r32-site"
  mkdir -p "$R32/site/data" "$R32/site/assets"
  printf '{ "contract": { "round": 32 }, "paths": { "content": "site/data/content.js", "config": "site/data/config.js", "links": "links.json" } }\n' \
    > "$R32/site.manifest.json"
  cat > "$R32/site/assets/brand.js" <<'EOF'
window.BRAND = { ssMark: "" };
window.brandAsset = function (key, fallback) { return window.BRAND[key] || fallback; };
EOF
  cat > "$R32/site/data/content.js" <<'EOF'
window.SITE_CONTENT = {
  site: {
    wordmark: window.brandAsset("ssMark", "assets/img/wordmark.svg"),
    nav: [
      { label: "Products", route: "#/products" }
    ]
  },
  products: [
    { slug: "older-pack", name: "Older pack" },
    /* later-pack:BEGIN */
    { slug: "later-pack", name: "Later pack" },
    /* later-pack:END */
    { slug: "plain-pack", name: "Plain pack" },

    /* the-accelerator:BEGIN — the accelerator, kept last */
    {
      slug: "the-accelerator",
      kind: "accelerator",
      name: "The accelerator"
    }
    /* the-accelerator:END */
  ]
};
EOF
  printf 'window.SITE_CONTENT.products[0].name = "Older pack";\n' > "$R32/site/data/content-case.js"
  cat > "$R32/site/data/config.js" <<'EOF'
window.SITE_CONFIG = {
  productOrder: [
    "older-pack",
    "later-pack",
    "plain-pack",
    /* The accelerator closes the list. */
    "the-accelerator"
  ],
  products: {
    "older-pack": { marketplace: false },
    "later-pack": { marketplace: false },
    "plain-pack": { marketplace: false },
    /* the-accelerator:BEGIN — the poster is the walkthrough's
       before → after screen. */
    "the-accelerator": { marketplace: false }
    /* the-accelerator:END */
  }
};
EOF
  printf '"new-pack": { marketplace: false, marketplaceUrl: "" }\n' > "$R32/config-entry.js"
  cat > "$R32/entry.js" <<'EOF'
{
  slug: "new-pack",
  name: "New pack",
  technology: {
    line: "The company's own AI tool does the reading; nothing is written back without a person.",
    oracle: [{ id: "oci", role: "Runs the app" }],
    diagram: {
      source: { name: "Work board" },
      destinations: [],
      toPlatform: "tickets",
      fromPlatform: "drafts",
      platform: { label: "Oracle Cloud Infrastructure", services: "OCI Compute" },
      app: { name: "New pack by SoftServe", note: "drafts each change" },
      engine: { name: "The company's AI tool", note: "brought by the company", outside: true }
    }
  },
  delivery: { povDuration: "6 weeks" }
}
EOF
  sed 's/^  technology: {/  jumpstart: { title: "Jumpstart Proof-of-Value" }, technology: { narrative: "Two sentences.",/' \
    "$R32/entry.js" > "$R32/entry-retired.js"
  sed 's/outside: true/outside: "true"/' "$R32/entry.js" > "$R32/entry-quoted.js"
  sed '/^  technology: {/,/^  },$/d' "$R32/entry.js" > "$R32/entry-no-strip.js"
  for f in content.js config.js; do cp "$R32/site/data/$f" "$R32/$f.pristine"; done
  printf '{ "products": {} }\n' > "$R32/links.json"
  cp "$R32/links.json" "$R32/links.pristine"
  unchanged() { cmp -s "$R32/site/data/content.js" "$R32/content.js.pristine" && cmp -s "$R32/site/data/config.js" "$R32/config.js.pristine"; }

  run_case "a retired shape is refused" 1 \
    node "$INSERTER" --content "$R32/site/data/content.js" --entry "$R32/entry-retired.js"
  expect "the refusal" "technology.narrative is retired" "jumpstart is retired" "nothing written"
  run_case "an entry with no strip is refused" 1 \
    node "$INSERTER" --content "$R32/site/data/content.js" --entry "$R32/entry-no-strip.js"
  expect "the refusal" "technology.diagram is missing" "--strip"
  run_case "a quoted engine.outside is refused" 1 \
    node "$INSERTER" --content "$R32/site/data/content.js" --entry "$R32/entry-quoted.js"
  expect "the refusal" "engine.outside is \"true\""
  run_case "--before an entry content-case.js re-cases by index is refused" 1 \
    node "$INSERTER" --content "$R32/site/data/content.js" --entry "$R32/entry.js" --before older-pack
  expect "the refusal" "re-cases by index" "nothing written"
  run_case "the refused runs left the site as it was" 0 unchanged

  run_case "--before works below a { line elsewhere in the file (dry run)" 0 \
    node "$INSERTER" --content "$R32/site/data/content.js" --entry "$R32/entry.js" --before later-pack --dry-run
  expect "the dry run" "before later-pack" "4 → 5 products"

  # An entry with no heading of its own, right under another region's END marker: that
  # marker is the entry above's, so the new entry goes in below it, never inside it.
  cp -R "$R32" "$R32-plain"
  run_case "--before an entry under another region's END marker" 0 \
    node "$INSERTER" --content "$R32-plain/site/data/content.js" --entry "$R32-plain/entry.js" --before plain-pack
  run_case "the new entry lands below that marker, the region above untouched" 0 node -e '
const fs = require("fs"); const [dir] = process.argv.slice(1);
const src = fs.readFileSync(dir + "/site/data/content.js", "utf8"), bad = [];
const region = (t) => t.slice(t.indexOf("/* later-pack:BEGIN"), t.indexOf("/* later-pack:END */"));
if (region(src) !== region(fs.readFileSync(dir + "/content.js.pristine", "utf8"))) bad.push("the later-pack region changed");
const endAt = src.indexOf("/* later-pack:END */"), at = src.indexOf("/* new-pack:BEGIN"), plain = src.indexOf("slug: \"plain-pack\"");
if (!(endAt < at && at < plain)) bad.push("new-pack is not between the later-pack END marker and plain-pack");
console.log(bad.join("; ") || "below the marker"); process.exit(bad.length ? 1 : 0);' "$R32-plain"

  run_case "a current entry with an outside engine goes in before the accelerator" 0 \
    node "$INSERTER" --content "$R32/site/data/content.js" --entry "$R32/entry.js" \
    --config "$R32/site/data/config.js" --config-entry "$R32/config-entry.js" --links "$R32/links.json"
  expect "the run" "before the accelerator the-accelerator" "switch block added before the-accelerator" \
    "added to productOrder before the-accelerator" "paths.syncLinks"
  run_case "every list holds the new slug before the accelerator, its regions untouched" 0 node -e '
const vm = require("vm"), fs = require("fs"); const [dir] = process.argv.slice(1);
const box = { window: {} }; vm.createContext(box);
for (const f of ["site/assets/brand.js", "site/data/content.js", "site/data/config.js"]) vm.runInContext(fs.readFileSync(dir + "/" + f, "utf8"), box);
const C = box.window.SITE_CONTENT, G = box.window.SITE_CONFIG, bad = [];
const want = "older-pack,later-pack,plain-pack,new-pack,the-accelerator";
const order = C.products.map((p) => p.slug).join(",");
if (order !== want) bad.push("products " + order);
if (G.productOrder.join(",") !== want) bad.push("productOrder " + G.productOrder.join(","));
if (Object.keys(G.products).join(",") !== want) bad.push("config map " + Object.keys(G.products).join(","));
if (C.products[3].technology.diagram.engine.outside !== true) bad.push("engine.outside lost");
const region = (t) => t.slice(t.indexOf("/* the-accelerator:BEGIN"), t.indexOf("/* the-accelerator:END */"));
for (const f of ["content.js", "config.js"]) {
  const src = fs.readFileSync(dir + "/site/data/" + f, "utf8"), old = fs.readFileSync(dir + "/" + f + ".pristine", "utf8");
  if (region(src) !== region(old)) bad.push("the accelerator region changed in " + f);
  if (src.indexOf("/* new-pack:BEGIN") === -1 || src.indexOf("/* new-pack:END */") === -1) bad.push("no markers around the new entry in " + f);
  if (src.indexOf("/* new-pack:END */") > src.indexOf("/* the-accelerator:BEGIN")) bad.push("the entry is not above the accelerator heading in " + f);
  if (/:END \*\/,/.test(src)) bad.push("a comma after an END marker in " + f);
}
const src = fs.readFileSync(dir + "/site/data/content.js", "utf8");
if (!/\/\* new-pack:BEGIN[^\n]*\*\/\n\s*\{\n\s*slug: "new-pack"/.test(src)) bad.push("the entry does not open under its marker");
const cfg = fs.readFileSync(dir + "/site/data/config.js", "utf8");
if (cfg.indexOf("\"new-pack\",\n    /* The accelerator closes the list. */") === -1) bad.push("productOrder heading split");
if (!/"new-pack": \{ marketplace: false, marketplaceUrl: "" \},\n\s*\/\* new-pack:END \*\//.test(cfg)) bad.push("the switch block does not carry its comma inside its region");
console.log(bad.join("; ") || "in place"); process.exit(bad.length ? 1 : 0);' "$R32"

  # Layouts the site may take (2026-12-11 review): a one-line productOrder, where the
  # new slug goes right before the accelerator and not first; an empty config map; the
  # last entry's comma before its END marker, where appending must not add a second one.
  R32E="$WORK/r32-edge"
  mkdir -p "$R32E/site/data" "$R32E/site/assets"
  cp "$R32/site.manifest.json" "$R32E/"; cp "$R32/site/assets/brand.js" "$R32E/site/assets/"
  cp "$R32/content.js.pristine" "$R32E/site/data/content.js"
  cp "$R32/site/data/content-case.js" "$R32E/site/data/"
  cat > "$R32E/site/data/config.js" <<'EOF'
window.SITE_CONFIG = {
  productOrder: ["older-pack", "later-pack", "plain-pack", "the-accelerator"],
  products: {
    "older-pack": { marketplace: false },
    "later-pack": { marketplace: false },
    "plain-pack": { marketplace: false },
    "the-accelerator": { marketplace: false }
  }
};
EOF
  printf '{ "products": {} }\n' > "$R32E/links.json"
  run_case "a one-line productOrder" 0 \
    node "$INSERTER" --content "$R32E/site/data/content.js" --entry "$R32/entry.js" \
    --config "$R32E/site/data/config.js" --config-entry "$R32/config-entry.js" --links "$R32E/links.json"
  cat > "$R32E/append-content.js" <<'EOF'
window.SITE_CONTENT = {
  site: { wordmark: window.brandAsset("ssMark", "assets/img/wordmark.svg") },
  products: [
    { slug: "older-pack", name: "Older pack" },
    /* later-pack:BEGIN */
    { slug: "later-pack", name: "Later pack" },
    /* later-pack:END */
  ]
};
EOF
  mkdir -p "$R32E/append/site/data" "$R32E/append/site/assets"
  cp "$R32/site.manifest.json" "$R32E/append/"; cp "$R32/site/assets/brand.js" "$R32E/append/site/assets/"
  cp "$R32E/append-content.js" "$R32E/append/site/data/content.js"
  printf 'window.SITE_CONFIG = {\n  products: {}\n};\n' > "$R32E/append/site/data/config.js"
  printf '{ "products": {} }\n' > "$R32E/append/links.json"
  run_case "an append after a comma and an END marker, into an empty config map" 0 \
    node "$INSERTER" --content "$R32E/append/site/data/content.js" --entry "$R32/entry.js" \
    --config "$R32E/append/site/data/config.js" --config-entry "$R32/config-entry.js" \
    --links "$R32E/append/links.json"
  run_case "both layouts hold the new slug in place" 0 node -e '
const vm = require("vm"), fs = require("fs"); const [dir, pristine] = process.argv.slice(1);
const load = (d) => { const box = { window: {} }; vm.createContext(box);
  for (const f of ["site/assets/brand.js", "site/data/content.js", "site/data/config.js"]) vm.runInContext(fs.readFileSync(d + "/" + f, "utf8"), box);
  return box.window; };
const bad = [], one = load(dir), app = load(dir + "/append");
const want = "older-pack,later-pack,plain-pack,new-pack,the-accelerator";
if (one.SITE_CONFIG.productOrder.join(",") !== want) bad.push("one-line productOrder " + one.SITE_CONFIG.productOrder.join(","));
if (Object.keys(one.SITE_CONFIG.products).join(",") !== want) bad.push("config map " + Object.keys(one.SITE_CONFIG.products).join(","));
const slugs = app.SITE_CONTENT.products.map((p) => p && p.slug);
if (slugs.length !== 3 || slugs.join(",") !== "older-pack,later-pack,new-pack") bad.push("appended products " + JSON.stringify(slugs));
if (Object.keys(app.SITE_CONFIG.products).join(",") !== "new-pack") bad.push("empty map now " + Object.keys(app.SITE_CONFIG.products).join(","));
const region = (t) => t.slice(t.indexOf("/* later-pack:BEGIN"), t.indexOf("/* later-pack:END */"));
if (region(fs.readFileSync(dir + "/append/site/data/content.js", "utf8")) !== region(fs.readFileSync(pristine, "utf8"))) bad.push("the later-pack region changed");
console.log(bad.join("; ") || "in place"); process.exit(bad.length ? 1 : 0);' "$R32E" "$R32E/append-content.js"
fi

# ------------------------------------------------ the exemplar and the site
# The listing's exemplar is extracted from the site manifest's exemplarProduct at each
# run by exemplar.mjs and never stored in the plugin: a stored copy drifted (a retired
# key, "Scale" for "Scaling", old category ids) and would have failed the site's own
# checker (2026-09-23). Against a scratch site the tool must blank the account-bound
# URLs, write what the inserter reads, pass --check on its own output, fail it once the
# site's entry changes, and refuse a deny-listed name without printing it.
say ""
say "exemplar.mjs (the exemplar, from the site)"
if ! command -v node >/dev/null 2>&1; then
  say "  (skipped: no node)"
else
  LISTING_TOOLS="$PLUGIN/skills/listing/tools"
  REFRESH="$LISTING_TOOLS/exemplar.mjs"
  run_case "--out is required" 2 node "$REFRESH" --site "$WORK"
  # Against the live site, a failed extraction is a WARNING: the site moves on its own
  # schedule and must not block an unrelated release, but the listing cannot run without it.
  SITE_ROOT="${ORACLE_SITE_ROOT:-$HOME/Documents/GitHub/Oracle-Solutions-Site}"
  if [ -f "$SITE_ROOT/site.manifest.json" ]; then
    LAST="$(node "$REFRESH" --site "$SITE_ROOT" --out "$WORK/live-exemplar.js" 2>&1)"; got=$?
    if [ "$got" = 0 ]; then
      ok "the live site's exemplar extracts"
    else
      printf '%s\n' "$LAST" | sed 's/^/       | /'
      warn "WARNING: the live site's exemplar did not extract (exit $got) — the listing's site step will fail the same way"
    fi
  else
    say "  (live site skipped: no site root)"
  fi

  MS="$WORK/mini-site"
  mkdir -p "$MS/site/assets" "$MS/site/data"
  cat > "$MS/site.manifest.json" <<'EOF'
{
  "contract": { "round": 99 },
  "exemplarProduct": "demo-pack",
  "paths": {
    "publishRoot": "site",
    "content": "site/data/content.js",
    "config": "site/data/config.js",
    "links": "links.json"
  }
}
EOF
  printf 'window.SITE_BRAND = {};\n' > "$MS/site/assets/brand.js"
  cat > "$MS/site/data/content.js" <<'EOF'
window.SITE_CONTENT = {
  products: [
    { slug: "other-pack", name: "Other pack" },
    {
      slug: "demo-pack",
      name: "Demo pack",
      oneLiner: "Plans the field week in minutes, and a dispatcher approves it.",
      technology: {
        line: "Plans stay in the customer's tenancy; a dispatcher approves each one.",
        oracle: [{ id: "oci", role: "Runs the planner" }],
        diagram: {
          source: { name: "Field service app", note: "jobs and crews" },
          destinations: [],
          toPlatform: "jobs, crews and skills",
          fromPlatform: "approved plans",
          platform: { label: "Oracle Cloud Infrastructure", services: "OCI Compute" },
          app: { name: "Demo pack by SoftServe", note: "plans the week" },
          engine: { name: "NVIDIA cuOpt", note: "solves the routes" }
        }
      },
      delivery: { povDuration: "8 weeks", scope: ["One region", "One country", "Every country"], rows: [], advanced: "multi-region" }
    }
  ]
};
EOF
  cat > "$MS/site/data/config.js" <<'EOF'
window.SITE_CONFIG = {
  productOrder: ["other-pack", "demo-pack"],
  products: {
    "other-pack": { marketplace: false, marketplaceUrl: "", video: false, videoPoster: "", successStoryUrl: "" },
    "demo-pack": { marketplace: true, marketplaceUrl: "", video: true, videoPoster: "", successStoryUrl: "" }
  }
};
EOF
  cat > "$MS/links.json" <<'EOF'
{
  "siteUrl": "https://example.com/site",
  "products": {
    "other-pack": { "onePager": "", "salesDeck": "", "featureList": "", "interactiveDemo": "", "interactiveDemoArtifact": "", "video": "" },
    "demo-pack": {
      "onePager": "",
      "salesDeck": "",
      "featureList": "",
      "interactiveDemo": "demo/demo-pack/index.html",
      "interactiveDemoArtifact": "https://claude.ai/code/artifact/test-only-artifact",
      "video": "https://video.example.com/test-only-recording"
    }
  }
}
EOF
  EX="$WORK/exemplar.js"
  run_case "the tool writes the exemplar from a scratch site" 0 \
    node "$REFRESH" --site "$MS" --out "$EX"
  run_case "the artifact URL and the recording are not in it" 1 grep -q "test-only" "$EX"
  run_case "block 3 carries interactiveDemoArtifact as \"\"" 0 \
    grep -q '"interactiveDemoArtifact": ""' "$EX"
  run_case "block 3 keeps the walkthrough path" 0 \
    grep -q '"interactiveDemo": "demo/demo-pack/index.html"' "$EX"
  # Since the site's round 22 the picture is the entry's own technology.diagram: the
  # extractor no longer needs paths.diagrams, and the retired figure is not in it.
  run_case "the exemplar carries the entry's strip" 0 grep -q '"toPlatform": "jobs, crews and skills"' "$EX"
  run_case "the exemplar carries no retired figure" 1 grep -q -E 'SITE_DIAGRAMS|diagrams\.js|block 4' "$EX"
  run_case "--check is clean on what the tool wrote" 0 \
    node "$REFRESH" --site "$MS" --out "$EX" --check
  run_case "a second run writes nothing" 0 node "$REFRESH" --site "$MS" --out "$EX"
  expect "the second run" "nothing written"

  # The inserter reads the generated file: the entry by its JSON-quoted "slug" key,
  # the switch block by its "<slug>": { key.
  IT="$WORK/insert-target"
  mkdir -p "$IT"
  printf 'window.SITE_CONTENT = {\n  products: [\n    { slug: "existing-pack", name: "Existing pack" }\n  ]\n};\n' \
    > "$IT/content.js"
  printf 'window.SITE_CONFIG = {\n  productOrder: ["existing-pack"],\n  products: {\n    "existing-pack": { marketplace: false }\n  }\n};\n' \
    > "$IT/config.js"
  run_case "the inserter takes the generated exemplar (dry run)" 0 \
    node "$LISTING_TOOLS/insert-product.mjs" --entry "$EX" --content "$IT/content.js" \
    --config "$IT/config.js" --config-entry "$EX" --dry-run
  expect "the dry run" '"demo-pack"' "1 → 2 products" "config.js switch block added"

  sed 's/in minutes, and/in an afternoon, and/' "$MS/site/data/content.js" > "$MS/content.edited"
  mv "$MS/content.edited" "$MS/site/data/content.js"
  run_case "--check fails once the site's entry changes" 1 \
    node "$REFRESH" --site "$MS" --out "$EX" --check
  expect "the drift" "drift" "block 1"

  # A deny-listed name in the site's copy: refused, named by its line, never printed.
  sed "s|Plans the field week|Plans the $DENY_NAME field week|" "$MS/site/data/content.js" > "$MS/content.edited"
  mv "$MS/content.edited" "$MS/site/data/content.js"
  cp "$EX" "$WORK/exemplar.before.js"
  run_case "a deny-listed name in the site's entry is refused" 1 \
    node "$REFRESH" --site "$MS" --out "$EX"
  expect "the refusal" "deny-list entry on line" "block 1" "oneLiner" "Nothing written"
  expect_absent "the refusal" "$DENY_NAME"
  run_case "the refused run left the exemplar as it was" 0 cmp -s "$WORK/exemplar.before.js" "$EX"

  run_case "no site root is a usage error" 2 \
    env -u ORACLE_SITE_ROOT node "$REFRESH" --out "$WORK/unused.js"
fi

# ------------------------------------------ the inserter and the product's lead (site round 13)
# Since site round 13 every product names its lead, an id in shared.people, and the site's
# checker fails a product without one. The inserter refuses such an entry before writing,
# and leaves a site (or a fixture) that defines no shared.people alone (2026-09-24).
say ""
say "insert-product.mjs and contactPerson"
if ! command -v node >/dev/null 2>&1; then
  say "  (skipped: no node)"
else
  LP="$WORK/lead-site"
  mkdir -p "$LP"
  cat > "$LP/content.js" <<'EOF'
window.SITE_CONTENT = {
  shared: {
    people: {
      "a-lead": { name: "A Lead", title: "Lead" }
    }
  },
  products: [
    { slug: "existing-pack", name: "Existing pack", contactPerson: "a-lead" }
  ]
};
EOF
  cp "$LP/content.js" "$LP/content.pristine.js"
  printf '{\n  slug: "no-lead",\n  name: "No lead"\n}\n' > "$LP/entry-no-lead.js"
  printf '{\n  slug: "wrong-lead",\n  name: "Wrong lead",\n  contactPerson: "nobody"\n}\n' > "$LP/entry-wrong-lead.js"
  printf '{\n  slug: "good-lead",\n  name: "Good lead",\n  contactPerson: "a-lead"\n}\n' > "$LP/entry-good-lead.js"
  run_case "an entry with no contactPerson is refused" 1 \
    node "$INSERTER" --content "$LP/content.js" --entry "$LP/entry-no-lead.js"
  expect "the refusal" "contactPerson" "nothing written"
  run_case "an unknown contactPerson is refused" 1 \
    node "$INSERTER" --content "$LP/content.js" --entry "$LP/entry-wrong-lead.js"
  expect "the unknown lead" "not an id in shared.people"
  run_case "the refused runs wrote nothing" 0 cmp -s "$LP/content.js" "$LP/content.pristine.js"
  run_case "a known contactPerson is inserted" 0 \
    node "$INSERTER" --content "$LP/content.js" --entry "$LP/entry-good-lead.js"
fi

# ------------------------------------------ the deny-list sweep of the site (Gate 3)
# Site round 28 names one cleared customer, so the sweep reads the manifest's
# neverShip.sweep.cleared: a cleared name passes in paths.content and nowhere else,
# while its misspellings, every other name and every path fragment still fail. The
# names here are fictional and the deny-list is written for the test, so no real
# customer is committed to this repo (2026-10-29).
say ""
say "sweep_site.py"
SWEEP="$PLUGIN/skills/listing/tools/sweep_site.py"
SW="$WORK/sweep-site"
mkdir -p "$SW/site/data" "$SW/site/demo/x" "$SW/site/assets"
printf 'Acme Air\nAcmeAir\n~Globex\nassets/img/logos/\n' > "$SW/deny.txt"
cat > "$SW/site.manifest.json" <<'EOF'
{ "paths": { "content": "site/data/content.js" },
  "neverShip": { "sweep": { "root": "site", "include": ["*.js", "*.css", "*.html"], "cleared": ["Acme Air"] } } }
EOF
printf 'window.SITE_CONTENT = { products: [{ overview: { caseStudy: { descriptor: "Acme Air" } } }] };\n' > "$SW/site/data/content.js"
printf '/* a walkthrough on synthetic data */\n' > "$SW/site/demo/x/demo.js"
printf '.case-logo { height: 4rem; }\n' > "$SW/site/assets/site.css"
run_case "a cleared name in paths.content passes" 0 "$PY" "$SWEEP" --site "$SW" --denylist "$SW/deny.txt"
expect "the clean sweep" "3 file(s) under site" "allowed in site/data/content.js: Acme Air (1)"
printf '/* built for Acme Air */\n' > "$SW/site/demo/x/demo.js"
run_case "a cleared name outside paths.content fails" 1 "$PY" "$SWEEP" --site "$SW" --denylist "$SW/deny.txt"
expect "the name outside its file" "site/demo/x/demo.js:1: SWP001" "cleared on the site for site/data/content.js only"
printf '/* a walkthrough on synthetic data */\n' > "$SW/site/demo/x/demo.js"
printf 'var a = "AcmeAir"; var b = "GLOBEX"; var c = "assets/img/logos/a.png";\n' >> "$SW/site/data/content.js"
run_case "a misspelling, any-case name and path fragment fail in paths.content too" 1 \
  "$PY" "$SWEEP" --site "$SW" --denylist "$SW/deny.txt"
expect "the three" '"AcmeAir" — on the practice deny-list' '"GLOBEX" — on the practice deny-list' '"assets/img/logos/" — on the practice deny-list'
printf 'window.SITE_CONTENT = { products: [{ overview: { caseStudy: { descriptor: "Acme Air" } } }] };\n' > "$SW/site/data/content.js"
printf '{ "paths": { "content": "site/data/content.js" }, "neverShip": { "sweep": { "root": "site", "include": ["*.js"] } } }\n' > "$SW/site.manifest.json"
run_case "with no cleared list the name fails, as before round 28" 1 "$PY" "$SWEEP" --site "$SW" --denylist "$SW/deny.txt"
printf '{ "paths": { "content": "site/data/content.js" }, "neverShip": { "sweep": { "root": "site", "include": ["*.js"], "cleared": ["Acme Air", "Initech"] } } }\n' > "$SW/site.manifest.json"
run_case "a cleared name the deny-list lacks is a warning" 0 "$PY" "$SWEEP" --site "$SW" --denylist "$SW/deny.txt"
expect "the warning" "SWP002" "never swept"
run_case "no deny-list fails closed" 2 "$PY" "$SWEEP" --site "$SW" --denylist "$SW/no-such-deny.txt"
run_case "a folder with no manifest is refused" 2 "$PY" "$SWEEP" --site "$SW/site" --denylist "$SW/deny.txt"

# ------------------------------------------------- where a pack's files go (2026-09-24)
# The spec lives in the packaging-skills repo; the artifacts and every other working file
# live in the local work folder. The repo's .gitignore keeps a pack's spec and its
# pictures and nothing else — the working record quotes the customer's documents and
# carries internal figures, and the architecture model is built from the spec, never
# stored — and pack_paths.py names both places.
# The slug below is made up, so no tracked file can mask a rule.
say ""
say "the repo keeps only the spec"
if ! command -v git >/dev/null 2>&1 || \
   ! git -C "$REPO" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  say "  (skipped: $REPO is not a git checkout)"
else
  P="packs/zz-layout-check"
  for shared in "$P/pack-spec.md" "$P/visuals/today-A.jpg"; do
    run_case "$shared is kept in the repo" 1 git -C "$REPO" check-ignore -q "$shared"
  done
  for local_only in "$P/intake.md" "$P/inventory.md" "$P/inventory/E1-scope.md" \
                    "$P/sources/scope.pdf" "$P/research/P1-domain.md" "$P/research-brief.md" \
                    "$P/decisions.md" "$P/artifacts/zz-layout-check-feature-list.docx" \
                    "$P/architecture.json"; do
    run_case "$local_only never enters the repo" 0 git -C "$REPO" check-ignore -q "$local_only"
  done
fi

say ""
say "pack_paths.py"
FAKE="$WORK/fake-checkout"
mkdir -p "$FAKE/.claude-plugin" "$WORK/nowhere" "$WORK/not-a-checkout"
printf '{ "name": "oracle-packaging-skills", "plugins": [] }\n' > "$FAKE/.claude-plugin/marketplace.json"
run_case "--json names where the files go" 0 \
  env ORACLE_PACKS_OUT="$WORK/out" "$PY" "$TOOLS/pack_paths.py" demo-pack --repo "$FAKE" --json
PP_JSON="$LAST"
run_case "the spec in the checkout, the work in ORACLE_PACKS_OUT" 0 \
  "$PY" -c 'import json, os, sys
got, fake, out = json.loads(sys.argv[1]), sys.argv[2], sys.argv[3]
want = {"spec_dir": os.path.join(fake, "packs", "demo-pack"),
        "spec": os.path.join(fake, "packs", "demo-pack", "pack-spec.md"),
        "work": os.path.join(out, "demo-pack"),
        "artifacts": os.path.join(out, "demo-pack", "artifacts"),
        "scratch": os.path.join(out, "demo-pack", ".scratch")}
off = {k: got.get(k) for k, v in want.items()
       if os.path.realpath(str(got.get(k))) != os.path.realpath(v)}
print(off or "the five paths as expected")
sys.exit(1 if off or got.get("spec_exists") is not False else 0)' "$PP_JSON" "$FAKE" "$WORK/out"
run_case "--create" 0 \
  env ORACLE_PACKS_OUT="$WORK/out" "$PY" "$TOOLS/pack_paths.py" demo-pack --repo "$FAKE" --create
run_case "--create made the spec folder" 0 test -d "$FAKE/packs/demo-pack"
run_case "--create made the work folder" 0 test -d "$WORK/out/demo-pack"
run_case "--create made the artifacts folder" 0 test -d "$WORK/out/demo-pack/artifacts"
run_case "--create made the scratch folder" 0 test -d "$WORK/out/demo-pack/.scratch"
run_case "and nothing else in the repo" 0 test -z "$(ls -A "$FAKE/packs/demo-pack")"
cp "$VALID" "$FAKE/packs/demo-pack/pack-spec.md"
run_case "an existing spec" 0 \
  env ORACLE_PACKS_OUT="$WORK/out" "$PY" "$TOOLS/pack_paths.py" demo-pack --repo "$FAKE"
expect "an existing spec" "spec_exists=true" "spec_sha=" "spec_commit=" "spec_dirty="
run_case "ORACLE_PACKS_ROOT names the checkout" 0 \
  env ORACLE_PACKS_ROOT="$FAKE" ORACLE_PACKS_OUT="$WORK/out" "$PY" "$TOOLS/pack_paths.py" demo-pack
expect "ORACLE_PACKS_ROOT" "fake-checkout/packs/demo-pack"
run_case "found from a folder inside the checkout" 0 \
  env -u ORACLE_PACKS_ROOT ORACLE_PACKS_OUT="$WORK/out" \
  sh -c 'cd "$1" && exec "$2" "$3" demo-pack' _ "$FAKE/packs" "$PY" "$TOOLS/pack_paths.py"
expect "found from the working directory" "fake-checkout/packs/demo-pack"
run_case "no checkout and no ORACLE_PACKS_ROOT is a usage error" 2 \
  env -u ORACLE_PACKS_ROOT \
  sh -c 'cd "$1" && exec "$2" "$3" demo-pack' _ "$WORK/nowhere" "$PY" "$TOOLS/pack_paths.py"
expect "no checkout" \
  "no checkout of the packaging-skills repo found: clone it and set ORACLE_PACKS_ROOT, or pass --repo"
run_case "and says so in one line" 0 test "$(printf '%s\n' "$LAST" | grep -c .)" -eq 1
run_case "an ORACLE_PACKS_ROOT that is no checkout is a usage error" 2 \
  env ORACLE_PACKS_ROOT="$WORK/not-a-checkout" "$PY" "$TOOLS/pack_paths.py" demo-pack
expect "not a checkout" "is not a checkout of the packaging-skills repo"
run_case "a bad slug is a usage error" 2 "$PY" "$TOOLS/pack_paths.py" Demo_Pack --repo "$FAKE"
expect "the bad slug" "is not a pack slug"

# ------------------------------------------ the spec stamp: which spec a file was built from
# Every builder writes `pack-spec sha256:<12> commit:<...>` into its file, and
# check_consistency.py compares the sha with the spec's: CON006 when the spec has moved on
# since the build, CON007 when a stampable file carries none. Both are warnings.
say ""
say "spec_stamp.py, CON006 and CON007"
STAMP_DIR="$WORK/stamp"
STAMP_SPEC="$STAMP_DIR/pack-spec.md"
mkdir -p "$STAMP_DIR"
cp "$VALID" "$STAMP_SPEC"
run_case "stamp() names the sha of the spec's data and its commit" 0 \
  "$PY" -c 'import hashlib, json, re, sys
sys.path.insert(0, sys.argv[1])
import packspec, spec_stamp
s = spec_stamp.stamp(sys.argv[2])
print(s)
data = packspec.load(sys.argv[2])[0]
sha = hashlib.sha256(json.dumps(data, sort_keys=True, default=str).encode("utf-8")).hexdigest()[:12]
sys.exit(0 if re.fullmatch(r"pack-spec sha256:%s commit:\S+" % sha, s) else 1)' "$TOOLS" "$STAMP_SPEC"
run_case "a stamped and an unstamped .docx are written" 0 \
  "$PY" -c 'import sys
sys.path.insert(0, sys.argv[1])
import spec_stamp
from docx import Document
stamped = Document()
stamped.add_paragraph("Workforce Optimization")
stamped.core_properties.identifier = spec_stamp.stamp(sys.argv[2])
stamped.save(sys.argv[3])
bare = Document()
bare.add_paragraph("Workforce Optimization")
bare.save(sys.argv[4])' "$TOOLS" "$STAMP_SPEC" "$STAMP_DIR/stamped.docx" "$STAMP_DIR/unstamped.docx"
run_case "a file built from this spec" 0 \
  "$PY" "$TOOLS/check_consistency.py" "$STAMP_SPEC" "$STAMP_DIR/stamped.docx"
expect_absent "the current stamp" CON006 CON007
run_case "spec_stamp.py reads the stamp back" 0 "$PY" "$TOOLS/spec_stamp.py" "$STAMP_DIR/stamped.docx"
expect "the stamp read back" "pack-spec sha256:"
# A whitespace-only edit — blank lines a hand edit leaves — changes the bytes, not the data.
"$PY" -c 'import sys
path = sys.argv[1]
text = open(path, encoding="utf-8").read()
open(path, "w", encoding="utf-8").write(text.replace("\n## Workflow\n", "\n\n\n## Workflow\n"))' "$STAMP_SPEC"
run_case "a whitespace-only edit does not mark the file stale" 0 \
  "$PY" "$TOOLS/check_consistency.py" "$STAMP_SPEC" "$STAMP_DIR/stamped.docx"
expect_absent "the whitespace edit" CON006
run_case "the spec is edited after the build" 0 \
  "$PY" "$PACKSPEC" set "$STAMP_SPEC" meta.status draft
run_case "the spec moved on after the build: a warning, not a failure" 0 \
  "$PY" "$TOOLS/check_consistency.py" "$STAMP_SPEC" "$STAMP_DIR/stamped.docx"
expect "an earlier spec" CON006 "rebuild before sending"
run_case "a file with no stamp: a warning, not a failure" 0 \
  "$PY" "$TOOLS/check_consistency.py" "$STAMP_SPEC" "$STAMP_DIR/unstamped.docx"
expect "no stamp" CON007 "no spec stamp"

# The builders stamp what they write: the feature list and the one-pager's HTML and the
# deck built above, and the one-pager's PDF through pypdf (Chrome is not run here).
for built in "$WORK/fl-none/workforce-optimization-feature-list.docx" "${OP:-}" "${DECK:-}"; do
  { [ -n "$built" ] && [ -f "$built" ]; } || continue
  run_case "$(basename "$built") carries its spec stamp" 0 \
    "$PY" -c 'import sys
sys.path.insert(0, sys.argv[1])
import spec_stamp
found = spec_stamp.read_stamp(sys.argv[2])
print(found)
sys.exit(0 if spec_stamp.stamp_sha(found) else 1)' "$TOOLS" "$built"
done
run_case "the one-pager's PDF takes the stamp as /PackSpec" 0 \
  "$PY" -c 'import shutil, sys
from pathlib import Path
sys.path.insert(0, sys.argv[1])
sys.path.insert(0, sys.argv[2])
import build_one_pager, spec_stamp
pdf = Path(sys.argv[4])
shutil.copy(sys.argv[3], str(pdf))
s = spec_stamp.stamp(sys.argv[5])
written = build_one_pager.stamp_pdf(pdf, s)
found = spec_stamp.read_stamp(str(pdf))
print(found)
sys.exit(0 if written and found == s else 1)' \
  "$PLUGIN/skills/build/one-pager/tools" "$TOOLS" "$WORK/one-pager.pdf" \
  "$STAMP_DIR/one-pager.pdf" "$STAMP_SPEC"

# --------------------------------------------------------------- context_budget
# EVERY skill must stay inside its per-step reading budget, read from the Card lines of
# its SKILL.md; a card that grows past its share or its cap fails here, not in a live run.
# The loop finds the skills rather than listing them, so a new skill is covered the day
# it lands, and every card must be loaded by some skill's step.
say ""
say "context_budget.py"
SKILL_FILES="$(find "$PLUGIN/skills" -name SKILL.md | sort)"
if [ -z "$SKILL_FILES" ]; then
  bad "no SKILL.md found under $PLUGIN/skills"
else
  for s in $SKILL_FILES; do
    run_case "$(basename "$(dirname "$s")") is within budget" 0 \
      "$PY" "$TOOLS/context_budget.py" "$s" --quiet
  done
fi
run_case "a missing SKILL.md is a usage error" 2 \
  "$PY" "$TOOLS/context_budget.py" "$WORK/no-such-skill"
mkdir -p "$WORK/budget/skills/fat/references/cards" "$WORK/budget/skills/bare"
awk 'BEGIN { for (i = 0; i < 320; i++) printf "word "; print "" }' \
  > "$WORK/budget/skills/fat/references/cards/long.md"
printf -- '---\nname: fat\n---\n\n## 1. Build\n\nCard: `long`.\n' > "$WORK/budget/skills/fat/SKILL.md"
run_case "a card over 300 words fails" 1 \
  "$PY" "$TOOLS/context_budget.py" "$WORK/budget/skills/fat/SKILL.md" --quiet
expect "the card and its count" "card over 300 words" "long"
printf -- '---\nname: bare\n---\n\n## 1. Build\n\nRead the card you need (card: `x`).\n' \
  > "$WORK/budget/skills/bare/SKILL.md"
run_case "a SKILL.md naming no card on a Card line fails" 1 \
  "$PY" "$TOOLS/context_budget.py" "$WORK/budget/skills/bare/SKILL.md" --quiet
expect "the reason" "NO STEPS"

say ""
say "orphan cards"
run_case "every card is loaded by some skill's step" 0 \
  "$PY" "$TESTS/check_orphans.py" "$TOOLS" "$PLUGIN"
mkdir -p "$WORK/orphans/skills/y/references/cards"
printf -- '---\nname: y\n---\n\n## 1. Build\n\nCard: `used`.\n' > "$WORK/orphans/skills/y/SKILL.md"
printf 'used\n' > "$WORK/orphans/skills/y/references/cards/used.md"
printf 'left behind\n' > "$WORK/orphans/skills/y/references/cards/stub.md"
run_case "a card no step loads fails" 1 \
  "$PY" "$TESTS/check_orphans.py" "$TOOLS" "$WORK/orphans"
expect "the orphan" "orphan card: skills/y/references/cards/stub.md"

# Every spec key a card names is one the spec's writer knows: the workflow card once said
# `hitl` for `human_in_the_loop`, and the packages card `packages[]` for `packages.tiers[]`,
# which sends the model to write fields no builder reads (2026-09-24).
say ""
say "the spec keys the cards name"
run_case "every key a card names is in packspec's layout" 0 \
  "$PY" "$TESTS/check_card_keys.py" "$TOOLS" "$REPO"
mkdir -p "$WORK/bad-cards/plugins/x/skills/y/references/cards"
printf '**Fills:** `workflow.steps[]` (`hitl`), `packages[]` — `price_services`.\n' \
  > "$WORK/bad-cards/plugins/x/skills/y/references/cards/bad.md"
run_case "a card naming unknown keys fails" 1 \
  "$PY" "$TESTS/check_card_keys.py" "$TOOLS" "$WORK/bad-cards"
expect "the unknown keys" "hitl" "packages[]" "price_services"

# ----------------------------------------------------- the deck builder + linter
# Lives with its skill (it needs python-pptx and the deck base), so it runs as a
# sub-suite: its own assertions are printed, and it counts here as one result.
DECK_TESTS="$PLUGIN/skills/build/deck/tests/test_lint_deck.sh"
if [ -x "$DECK_TESTS" ]; then
  say ""
  say "deck builder and lint_deck.py"
  LAST="$(PY="$PY" "$DECK_TESTS" 2>&1)"; got=$?
  printf '%s\n' "$LAST" | sed 's/^/  /'
  case "$got" in
    0) ok "the deck sub-suite" ;;
    2) say "  (skipped: $PY has no python-pptx / Pillow)" ;;
    *) bad "the deck sub-suite failed" ;;
  esac
fi

# The exemplar builder's own checks: both fixture specs built into a scratch folder,
# ten slides in order, the lockup, the cover hero, the architecture drawn from each spec.
DECK_V2_TESTS="$PLUGIN/skills/build/deck/tests/test_build_deck_v2.py"
if [ -f "$DECK_V2_TESTS" ]; then
  say ""
  say "the exemplar deck builder"
  if "$PY" -c "import pptx, PIL" >/dev/null 2>&1; then
    run_case "test_build_deck_v2.py" 0 "$PY" "$DECK_V2_TESTS"
    printf '%s\n' "$LAST" | tail -2 | sed 's/^/  /'
  else
    say "  (skipped: $PY has no python-pptx / Pillow)"
  fi
fi

# --------------------------------------------------------------------- report
say ""
[ -n "$WARNINGS" ] && printf '%s' "$WARNINGS"
if [ "$FAIL" -eq 0 ]; then
  say "run_tests: $PASS passed, 0 failed"
  exit 0
fi
say "run_tests: $PASS passed, $FAIL FAILED (work dir kept: $WORK)"
KEEP=1
exit 1
