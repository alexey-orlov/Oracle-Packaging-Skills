# The case-study callout

**What this is.** `overview.caseStudy` — the delivered engagement's telling, or `null`. The key is always present; `null` renders nothing, with no empty state.

**The checks**

1. **Named only when both sides clear it**: the spec's `clearance.customer_name_allowed.customer_site` is true and the manifest's `neverShip.sweep.cleared` lists the customer; then `descriptor` and `logo` are the site's, never added here. Otherwise `descriptor` is industry and scale only, nothing that narrows to one company, and a medallion stands where a logo would. One side only: keep the site's case and tell the owner which side is missing. No permitted telling for the customer site: `null`. **Clearance is revocable**: re-check every round.
2. `status` is `measured` | `modeled` | `in-preparation`, and this is **the only place the status word is set**; it is said once, in the chip.
3. `metrics` is 1–2 figures, `value` ≤ 20 chars. Where nothing is published, a short qualitative outcome — never an invented number, never a restatement of the mechanic, never a side-rail tile repeated.
4. `story` is 2–3 sentences — what was done, on what data, with which stack — **closing on the caveat that qualifies the figures**, in the chip's own plain word, never its negation. A story with no caveat clause fails the checker.
5. `scope` is **exactly three** `{label, value}` facts the rest of the card does not carry: no contract value, contract duration, headcount or money figure.
6. `customer`, `logoStacked`, `image` and `metricsEyebrow` are build failures if they return, and `logo` off a named case. `downloadLabel` renders only where the success-story switch is non-empty.
7. `ndaLine` closes it, with no NDA on a named case. A case in preparation offers no reference call about results that do not exist yet.

**Fills / reads:** `meta.source_engagement`, `clearance.anonymized_descriptor`, `clearance.customer_name_allowed.customer_site`, `kpis[]` and `kpis[].figure_status`; the manifest's `neverShip.sweep.cleared`.
