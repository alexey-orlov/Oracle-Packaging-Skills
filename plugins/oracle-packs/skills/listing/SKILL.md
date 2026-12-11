---
name: listing
description: Produce the accelerator pack's product listing for the practice mini-site from a confirmed pack spec — a checker-clean `products[]` entry (overview with problem ↔ solution, workflow steps, vertical cases, metrics with qualifiers; technology with the data-flow strip generated from the pack's architecture model, one line and the Oracle products widget; the Delivery tab's per-tier table with the proof of value's length and no prices), inserted into the site's content file and previewed at every width. Use on /oracle-packs:listing <pack-spec.md> --site <mini-site root>, "add <pack> to the mini-site", "update the <pack> product page", or as the listing step of /oracle-packs:build.
disable-model-invocation: false
user-invocable: true
---

# /oracle-packs:listing — the customer-facing product page

> **Paths.** `shared/...` means `${CLAUDE_PLUGIN_ROOT}/shared/...`; `tools/...` and `references/...` are this skill's own folder.

**Load only what the step needs.** Each step below names its cards (`Card:`); read those when you reach it and nothing else — never the whole folder, never a card for a step you are not on, never a long reference a card already points to.

**Start-up:** `shared/cards/owner-language.md` (how every message to the owner is written) and `shared/cards/review-protocol.md` (how everything the owner reviews is shown, changed and approved).

The listing is the only artifact end customers read directly. It carries the same components as the print artifacts, in the site's own grammar: persona-first copy, no packaging vocabulary, no counts, no customer names but one both the spec and the site clear, no price, one status word per proof.

## Preconditions

- A confirmed, lint-clean `pack-spec.md` (`shared/tools/py shared/tools/lint_spec.py`). A required key the spec does not hold sends the user back to the spec skill; the gap is never filled here.
- **The mini-site** (card: `site`): `--site <path>`, else `$ORACLE_SITE_ROOT`, else the session's own folder when it holds `site.manifest.json`, else ask; **never guess it**. The root must hold `site.manifest.json`: the site's own description of its paths, checker, preview and publish targets. Where the site and these cards differ, the site wins.
- **Write every string in sentence case.** The live theme sets display type in sentence case and uppercases only micro-type slots in CSS, so a stored capital is a shout that cannot be undone. `site/data/content-case.js` re-cases pre-rebrand strings only: it is a one-time migration and **gets no new rows**.
- Node 14+ for the checker and the inserter, Python 3 for the strip, the deny-list converter and the checks (`shared/tools/py --check`). State what is missing rather than starting and failing halfway.

## The procedure

1. **Read the site.** Card: `site`. Find the root, pull it, read its manifest, and compare its contract round with this skill's before anything is written.
2. **Map the tile and the overview tab.** Cards: `layout`, `entry-identity`, `entry-overview`, `entry-case-study`. Fill every key from the spec; a slot with no fact behind it is filled qualitatively, never omitted.
3. **Map the technology and delivery tabs.** Cards: `entry-technology`, `entry-delivery`. The strip is printed, never typed: `shared/tools/py tools/diagram_to_site.py <spec> --strip`. The delivery rows are the brief's per-tier table, never re-judged.
4. **Write the copy** on the strongest model, then give it a mechanical pass. Cards: `copy-rules`, `claim-rules`, `exemplar-altitude`. The exemplar entry, extracted from the site at step 1, is long: a fresh-context agent reads it and returns the strings, or you open only the keys you are filling. Agents read: `shared/references/naming-and-clearance.md`. Every subagent follows `shared/references/running-agents.md`.
5. **Insert.** Cards: `insert`, `shared/references/architecture-diagram.md`. The strip is **generated from the pack's architecture model, never written by hand**: `shared/tools/py tools/diagram_to_site.py <spec> --strip` prints `technology.diagram`, so the site, the deck and the one-pager draw one picture. Then the entry, the switch block at the manifest's `paths.config` and the kit-links entry in `paths.links`, the only file that stores a link, as the card says; then the manifest's `paths.syncLinks` from the site root, which validates it.
6. **Gates.** Cards: `gates`, `claim-rules`. `shared/tools/py tools/denylist-to-json.py --out <site>/<paths.denyList>` **first**. Then the site's own checker (the manifest's `checker.run`, from the site root), a clean console on every route, the deny-list sweep (`shared/tools/py tools/sweep_site.py --site <site>`, which fails closed without a deny-list and lets the manifest's cleared names through in `paths.content` only), `shared/tools/py shared/tools/lint_artifact.py <entry file> --channel customer_site --spec <spec>`, `check_consistency.py <spec> <entry file>`, and `check_diagram.py <spec> --site <site>/<paths.content> --slug <slug>`. The owner hears one plain line about all of it.
7. **Preview.** Card: `preview`. Every changed screen at the manifest's `preview.widths`, the H1 at `preview.h1Width`, no horizontal overflow.
8. **Review pack.** Card: `review-pack`. The screenshots open in the side panel, the entry as text in the conversation. One rebuild round.
9. **Publish only when asked.** Card: `publish`. The target and every other publish value come from the site manifest's `publish` block, never from memory.

**Fast path.** When the owner asks for one thing ("re-word the one-liner", "swap an industry"), load that part's card only, redo it, re-run the gates, and stop.

## Done, and the self-check

Done = entry inserted, three gates green, consistency clean, preview screenshots reviewed, approval logged in `<work>/decisions.md` (the local work folder `pack_paths.py` prints), publish only on the owner's word.

- [ ] The site was read first (manifest, git state, contract round), and where it is newer than this skill its rules were followed.
- [ ] Every claim maps to a spec line carrying a `source`; an unsupported clause was dropped, not swapped.
- [ ] No ceiling, total, denominator or negation anywhere; no sentence whose subject is an absence.
- [ ] No price on the page; the proof of value's length is the brief's, one duration everywhere.
- [ ] No customer name or logo in copy, alt text, captions, file names or anything under the publish root, except a customer both the spec and the site clear, on its own case as the site set it.
- [ ] The Delivery tab's rows are the brief's per-tier table, levels and phrases as the brief has them.
- [ ] The strip was generated from the pack's model (`diagram_to_site.py --strip`), pasted as printed, and `check_diagram.py` says the site still draws it.
- [ ] The kit-links entry exists in the site's `links.json` with all six keys, no link is repeated in another file, and `paths.syncLinks` passes.
- [ ] Every heading is inside its budget on the rendered page at 375 px.
- [ ] The open items were listed for the owner, not resolved by the builder.
- [ ] Everything the owner reviewed was open beside the conversation before the question was asked.
