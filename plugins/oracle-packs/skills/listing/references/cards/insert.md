# Inserting the entry

**What this is.** Writing the finished entry into the site at the paths its manifest names: one `products[]` entry in `paths.content`, its `technology.diagram` included; one switch block and the slug in `productOrder` in `paths.config`; one kit-links entry in `paths.links`. Nothing else is touched: the rest belongs to whoever owns the site.

**The checks**

1. **Read the current files from disk first**, after the `site` card's pull; the owner hand-edits delivered files, so never regenerate over them. A file the environment cannot reach is deferred and retried, never recorded as absent.
2. **The strip is generated, never hand-written**: `diagram_to_site.py <spec> --strip`, pasted as printed (card `entry-technology`).
3. **Insert with the tool**, `--dry-run` first: `node tools/insert-product.mjs --content <site>/<paths.content> --entry <entry file> --config <site>/<paths.config> --config-entry <switch block file> --links <site>/<paths.links>`. It refuses a shape the site retired, an entry without its strip and a quoted `engine.outside`; it puts the entry, the switch block and the slug in `productOrder` before the accelerator, each in its own marked region, touching no other; and it refuses a place the site's `content-case.js` would shift. Then `node --check` every changed `.js`.
4. **The switch block** carries the keys the site's `docs.config` lists, booleans real, never a quoted `"false"`.
5. **The kit links live only in `links.json`**, keyed by the slug: all six keys, empty but for the walkthrough's path. Then `paths.syncLinks` from the site root validates it and rewrites the kit email's catalog. No link is repeated in any other file.
6. `content.js` is one view-source away from a customer: no seller notes, internal file names or paths.

**Fills / reads:** the whole entry; `technology.diagram` from the brief's `architecture`, through the model; the switch block; the kit-links entry.
