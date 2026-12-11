# The three gates

**What this is.** The checks between a written entry and a published one. **All three must be green — nothing publishes on two out of three.** The owner hears one line: the checks passed, or what one found, in plain words.

**The order, and why**

1. **Write the site's copy of the deny-list first**, never by hand: `shared/tools/py tools/denylist-to-json.py --out <site>/<paths.denyList>` converts the practice's one list, so names cannot diverge.
2. **Gate 1 — the site's checker.** `node --check` on every changed `.js`, then the manifest's `checker.run`, from the site root, prints `checker.pass`. This skill keeps no copy: a port once lagged the site's gate.
3. **Gate 2 — the console**, clean on **every route**, not only the one you changed. A renderer that throws on an unopened tab is still broken.
4. **Gate 3 — the deny-list sweep**: `shared/tools/py tools/sweep_site.py --site <site>`, never a hand-composed grep. It reads the practice deny-list itself and fails closed without one, sweeps the manifest's `neverShip.sweep` files, and catches what the data layer never mentions. A name the manifest's `cleared` lists passes in `paths.content` only, where the site's checker confines it to its own case.
5. Then, all under `shared/tools/` and all clean: `lint_artifact.py <entry file> --channel customer_site --spec <spec>`, `check_consistency.py <spec> <entry file>`, and `check_diagram.py <spec> --site <site>/<paths.content> --slug <slug>` — the strip still draws the pack's model. Drift is fixed by regenerating it.
6. **Turn every new owner rule into a checker assertion in the same pass** — a rule that lives only in prose is one the next rebuild loses — and update the site's schema, config and grammar docs wherever the contract moved, with `contract.round` bumped.

**Reads:** the inserted entry, the spec, the practice deny-list, the manifest's `neverShip.sweep`.
