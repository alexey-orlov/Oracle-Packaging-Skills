# The architecture diagram — one model, three levels, one reviewer pass

_The deck, the one-pager and the mini-site draw the SAME picture, detailed to each level: built once, reviewed once, rendered three times. Rewritten to current truth, never appended._

## The model

`shared/tools/build_diagram.py <pack-spec.md>` derives it from the brief and prints it in sentences; it is never stored, because every renderer builds it from the same brief with the same function: `architecture.inputs[]`, `.stack[]`, `.outputs[]`, `oracle_products[]`, the catalog, `meta.name` in the channel's variant, and the workflow's human step. Also a library (`build_model(spec) -> dict`) the renderers call.

```
sources[]      {name, data, detail}     data = the arrow's label in
platform       {label, services[]}      "Oracle Cloud Infrastructure"
app            {name, line, detail}     name = "<pack> by SoftServe"
engine         {name, line, detail,     name = catalog names, " · "-joined
                outside}                outside: the pack does not host it
destinations[] {name, data, writeback}  writeback: also a source
gate           {name, line} | null       the workflow's human step
note           the one invariant
```

**Levels of detail are the contract.** `name` prints everywhere; `line` (≤ 8 words) on the deck and the one-pager; `detail` (≤ 25 words) on the mini-site only. **The systems are not a level**: all three name every source, the app, the engine and every destination; the printed two also carry every `data` string. Only the descriptive lines get shorter. A renderer that wants more shortens the model, never invents a second truth.

## The rules the model enforces

`--check` (and the library) fails plainly when: a source has no edge (`architecture.inputs[].data` rides the arrow); an output has no destination (`architecture.outputs[].system` names its box); the engine would be unnamed (no `catalog_id`, no catalog product in `items` — an unnamed engine tells the seller nothing); the app box lacks the pack's name.

And by construction: **arrow labels are the data**, not verbs. **A system that is both input and output is ONE box with two arrows** (a write-back), never a reversed arrow. Sources and destinations are **named systems in the buyer's words**; infrastructure is **one line** of OCI services. **Nothing on the picture lacks a model entry.** **The platform frame holds only what runs on the platform**: an engine the pack does not host (its stack layer's vendor is the customer's choice, such as the AI tool the company already licenses) is `outside` and stands below the frame on every drawing, joined to the app by its two arrows. A frame labelled Oracle Cloud Infrastructure around Microsoft Copilot says something false. An engine the pack hosts stays inside the frame even where part of it runs on the site's own devices (models trained in OCI and run on a camera box): its line says where it runs.

## The composition

**The one-pager's strip is the reference** (owner, 2026-09-23): source box(es) left, destination boxes under them, two labelled pipes, the OCI box right holding the app and the engine joined by ↔. CSS: `one-pager/assets/one-pager-template.html` (`.arch`).

- **Deck** (`build_deck_v2.py::architecture()`): the model in the exemplar's frame — sources left, the platform container, destination-only systems right; the gate rides the subline. Write-back systems in adjacent rows keep each pair of arrows inside its own row, so every label there gets one line. A product or service name of up to four words never breaks across lines; the line breaks between names. A system name wider than the reference's column widens the column to keep one line, as long as the platform keeps its minimum width. An `outside` engine: the frame keeps the platform's line on top and the app under it, the engine stands below the frame at the app's width, and the system column keeps the reference's band.
- **One-pager**: the strip above. Every destination-only system is its own box carrying what it receives; a write-back keeps the source box, and the return pipe carries its data; with several, it carries every one as `<name>: <data>`, the box's own system first, then in the box's order. Beyond two boxes the extras share the last (`· <name>`) with a stderr note — never dropped. An `outside` engine stands under the OCI box joined by ↕; the two pipes then sit together level with the box, and the label of the pipe back hangs under it.
- **Mini-site** (`products[].technology.diagram`, the site's strip since its round 22): printed by `listing/tools/diagram_to_site.py <pack-spec.md> --strip`, never hand-written. The one-pager's composition at the site's word budgets (the source box's line ≤ 14 words, each pipe ≤ 10, the app's and the engine's lines ≤ 8), each slot shortened by one rule in order (names only; then the first item of each system's data) with a stderr note. An `outside` engine carries `outside: true`, and the site draws it under the Oracle box, joined by ↕.

Boxes of one role share one geometry (rule 2); app and engine differ in weight and shape, not tint (rule 5). No decoration.

## One reviewer pass, not three

Reviewed **once**, in `/oracle-packs:build`, after the feature list, before the deck — never again when an artifact is built. A **fresh-context subagent** (`opus`) gets only the rendered one-pager strip (or, with no Chrome, the deck's slide), the spec's `architecture` component and this file — never the build conversation — and returns this checklist, pass/fail with a reason each. Fails are fixed in the model and re-rendered; stop on a pass or after three rounds, and put what still fails to the owner in plain words, never as a rule number.

1. The app box shows the pack's name with "by SoftServe".
2. The engine box names a catalog product; no box is an unnamed role.
3. Every source box has a labelled arrow into the app.
4. Every output has a destination box with a labelled arrow from the app.
5. No arrow runs from the app back to a source unless that system is an output too.
6. The system of record named in the footnote or tiers is on the picture.
7. Boxes of one role share one geometry; app and engine are distinguishable.
8. Every label is readable at the rendered size, and none is truncated.
9. Nothing on the picture lacks a model entry.

## The check

`shared/tools/check_diagram.py <pack-spec.md> [--deck <pptx>] [--one-pager <html>] [--site <site>/site/data/content.js --slug <slug>]` reads the picture back out of each artifact (the site's from the entry's `technology.diagram`): every artifact names **every** system, letter for letter, the site's strip its first source as the box, the others on its line and up to two destination boxes; the deck and the one-pager carry **every** edge label too; no artifact draws a box the model has never heard of. It runs in the build's consistency gate and each artifact skill's check step. Exit 1 is drift: rebuild from the model, never patch the artifact.
