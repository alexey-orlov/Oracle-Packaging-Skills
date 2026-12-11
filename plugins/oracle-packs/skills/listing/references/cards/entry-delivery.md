# The delivery tab

**What this is.** Since the site's round 22 the Delivery tab is the one-pager's service-packages table without its price rows, and nothing else: the entry's `delivery`. The tiers, their sizes, Integration's and Scaling's durations, the legend and the footnote are the site's own (`shared.delivery`), the same on every product; the proof of value's length is the pack's. The site's `docs.schema` › `delivery` holds the current shape.

**The checks**

1. **`scope` is three lines, one per tier**, ≤ 18 words each: what that tier delivers, the one-pager's tier line (`one_pager.tier_scope`).
2. **`rows` are the brief's 4–8 capability areas** (`packages.capability_handling`), each with one cell per tier: `mark` is the brief's level at that tier, `partial` (◐), `included` (●), `advanced` (●●) or `none` (—), and `text` its phrase, ≤ 24 words, required unless the mark is `none`. Never re-judged here: a cell the brief does not settle goes back to the brief.
3. **`advanced`** is the legend's words for ●● on this pack, as its one-pager words them (*multi-region / advanced*).
4. **`povDuration`** is `"<n> weeks"`, one whole number: the brief's proof-of-value length. Never a range, never a price.
5. **No price anywhere in it**: no currency sign, *K* figure or price word in a scope line or a cell, no duration inside a phrase (durations live in the Duration row), no *PoV* or *Roll-out* as a tier word. The site's checker fails each.
6. **Retired, and refused by name**: `jumpstart`, with its `title`, `promise`, `durationShort`, `pillars`, `outcomes`, `timeline`, `needs`, `investment` and `next`, the older `pov`, and the three-string `durations`.

**Fills / reads:** `one_pager.tier_scope`, `packages.capability_handling[]` with its `levels`, the proof of value's `duration_weeks`.
