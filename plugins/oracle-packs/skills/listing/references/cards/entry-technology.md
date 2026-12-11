# The technology tab

**What this is.** Since the site's round 22: the pack's data-flow strip, one line under it, and the Oracle products widget beside it (`technology.diagram`, `.line`, `.oracle`). The site's `docs.schema` › `technology` holds the shape; where it differs, the site wins.

**The checks**

1. **`diagram` is generated, never written.** `shared/tools/py tools/diagram_to_site.py <spec> --strip` prints it from the pack's one architecture model: the one-pager's composition at the site's word budgets (the source box's line ≤ 14 words, 0–2 destination boxes with lines ≤ 12, pipe labels ≤ 10, the app's and the engine's lines ≤ 8). Paste it as printed; a slot still over its budget is fixed in the brief's words, never in the entry.
2. **`engine.outside: true`** (round 32) comes from the model when the company brings its own engine; the site then draws the engine under the cloud. An engine the pack hosts stays inside the cloud even where part of it runs on site devices: its line says where it runs.
3. **`line` is one sentence, ≤ 20 words**: what the picture cannot show, such as where it runs, who approves before anything is written back, or that no data moves. It never restates the boxes.
4. **`oracle` names two or three products**, each `{ id, role }`: `id` a key of the site's `shared.oracleProducts.items`, `role` this pack's two to four words for that system's job. The platform the pack runs on, plus an Oracle application it really reads from or writes to. No plumbing (Object Storage, OKE, API Gateway), no optional alternative, no NVIDIA: the strip carries the engine.
5. **Retired, and refused by name** by the site's checker and the inserter: `narrative`, `stack`, `capabilities`, `governance`, and the older `groups`, `layers`, `integration`, `notUsed`, `flow`, `security`.

**Fills / reads:** `architecture` (through the model), `oracle_products[].role`.
