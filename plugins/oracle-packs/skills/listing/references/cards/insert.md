# Inserting the entry

**What this is.** Writing the finished entry into the site at the paths its manifest names: one `products[]` entry in `paths.content`, its `technology.diagram` included; one switch block and the slug in `productOrder` in `paths.config`; one kit-links entry in `paths.links`. Nothing else is touched: the rest belongs to whoever owns the site.

**The checks**

1. **Read the current files from disk first**, after the `site` card's pull; the owner hand-edits delivered files, so never regenerate over them. A file the environment cannot reach is deferred and retried, never recorded as absent.
2. **The strip is generated, never hand-written**: `shared/tools/py tools/diagram_to_site.py <spec> --strip` prints `technology.diagram` from the pack's one architecture model, at the site's word budgets. Paste it as printed. Its stderr notes say which slot was shortened; a slot still over its budget is fixed in the brief's words, never in the entry.
3. **Insert by a reviewed patch.** `insert-product.mjs` and `exemplar.mjs` predate the site's round 22: they expect `paths.diagrams` and write a `media` entry the site retired. Until they are updated, a script adds the entry before the accelerator, touching only the new rows; then `node --check` every changed `.js`.
4. **The switch block** carries the keys the site's `docs.config` lists, booleans real, never a quoted `"false"`. A new slug joins `productOrder` before the accelerator, which closes the list.
5. **The kit links live only in `links.json`**, keyed by the slug: all six keys, empty but for the walkthrough's path. Then `paths.syncLinks` from the site root validates it. No link is repeated in any other file.
6. `content.js` is one view-source away from a customer: no seller notes, internal file names or paths.

**Fills / reads:** the whole entry; `technology.diagram` from the brief's `architecture`, through the model; the switch block; the kit-links entry.
