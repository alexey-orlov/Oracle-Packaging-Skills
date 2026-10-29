#!/usr/bin/env python3
"""sweep_site.py — the listing's Gate 3: the practice deny-list over the site's publish root.

    shared/tools/py tools/sweep_site.py --site <mini-site root>
    shared/tools/py tools/sweep_site.py --site <root> --denylist <file>

WHY A TOOL
    Gate 3 was a grep the model composed from the deny-list and the site manifest's
    `neverShip.sweep` block, and a composed grep drifts: a name typed without word
    boundaries, a case rule lost, a path fragment forgotten, and since site round 28
    a name the site is cleared to print reported as a leak. This reads both lists
    and matches each entry by the shared loader's own rules (shared/tools/packlint.py),
    so every run sweeps the same way. It is independent of the site's checker on
    purpose: it catches files the data layer never mentions.

WHAT IT SWEEPS
    Every file under `neverShip.sweep.root` whose name matches one of
    `neverShip.sweep.include`, against every deny-list entry: a name on word
    boundaries (any case for a `~name`), a path fragment as a substring in any case.

THE CLEARED NAMES
    `neverShip.sweep.cleared` lists the customers the site is cleared to name. Each
    may appear in the manifest's `paths.content` and in no other swept file; the
    site's own checker confines it further, to that customer's case study and home
    card. Every other spelling on the deny-list (a misspelling, a group name) is
    still a finding, in `paths.content` too. A cleared name that is not on the
    deny-list is a warning: then it was never swept, and nothing is being allowed.
    The deny-list itself stays whole, because packs never name a customer.

EXIT CODES
    0 clean · 1 findings · 2 usage: no manifest, no `neverShip.sweep` block, or no
    readable deny-list (the sweep fails closed: an unconfigured list is not a clean one)
"""

from __future__ import annotations

import argparse
import fnmatch
import json
import os
import sys
from pathlib import Path

PROG = "sweep_site"
HERE = Path(__file__).resolve().parent
for _up in range(2, 6):                     # the shared loader: the plugin's shared/tools
    _shared = HERE.parents[_up] / "shared" / "tools" if len(HERE.parents) > _up else None
    if _shared is not None and (_shared / "packlint.py").is_file():
        sys.path.insert(0, str(_shared))
        break

import packlint as PL  # noqa: E402


def load_manifest(site: Path) -> dict:
    path = site / "site.manifest.json"
    if not path.is_file():
        PL.die_usage(PROG, "no site.manifest.json in %s — not a site root" % site)
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError) as exc:
        PL.die_usage(PROG, "cannot read %s: %s" % (path, exc))


def swept_files(root: Path, include):
    for dirpath, dirnames, filenames in os.walk(root):
        dirnames[:] = sorted(d for d in dirnames if d not in PL.SKIP_DIRS and not d.startswith("."))
        for name in sorted(filenames):
            if any(fnmatch.fnmatch(name, pattern) for pattern in include):
                yield Path(dirpath) / name


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(prog=PROG, description="Sweep the mini-site's publish root "
                                 "with the practice deny-list (the listing's Gate 3).")
    ap.add_argument("--site", required=True, help="the mini-site root, the folder holding site.manifest.json")
    ap.add_argument("--denylist", "--deny-list", dest="denylist",
                    default=os.environ.get("ORACLE_PACK_DENYLIST") or PL.DEFAULT_DENYLIST,
                    help="deny-list file (default: $ORACLE_PACK_DENYLIST, else shared/tools/denylist.txt)")
    args = ap.parse_args(argv)

    site = Path(args.site).expanduser().resolve()
    manifest = load_manifest(site)
    sweep = PL.dig(manifest, "neverShip", "sweep")
    if not isinstance(sweep, dict):
        PL.die_usage(PROG, "site.manifest.json has no neverShip.sweep block")
    root = site / str(sweep.get("root") or "site")
    include = [str(p) for p in (sweep.get("include") or []) if str(p).strip()]
    if not root.is_dir() or not include:
        PL.die_usage(PROG, "neverShip.sweep needs a root that exists and an include list")
    cleared = [str(n).strip() for n in (sweep.get("cleared") or []) if str(n).strip()]
    content_rel = str(PL.dig(manifest, "paths", "content", default="") or "")
    content = (site / content_rel).resolve() if content_rel else None

    deny = PL.load_denylist(args.denylist, PROG)
    rep = PL.Report(PROG)
    terms = {entry.term for entry in deny}
    for name in cleared:
        if name not in terms:
            rep.warn("site.manifest.json", 1, "SWP002",
                     'neverShip.sweep.cleared lists "%s", which is not on the deny-list — '
                     "it was never swept, so nothing is being allowed" % name)

    files, allowed, hits = 0, {}, {}
    for path in swept_files(root, include):
        rel = str(path.relative_to(site))
        try:
            doc = PL._read_text_file(str(path))
        except OSError as exc:
            rep.cannot_check("%s (%s)" % (rel, exc))
            continue
        files += 1
        in_content = content is not None and path.resolve() == content
        for entry in deny:
            for match in entry.regex.finditer(doc.text):
                if entry.term in cleared and in_content:
                    allowed[entry.term] = allowed.get(entry.term, 0) + 1
                    continue
                key = (rel, entry.term)
                if key in hits:
                    hits[key][1] += 1
                    continue
                line, _ = doc.where(match.start())
                why = ("cleared on the site for %s only" % content_rel) if entry.term in cleared \
                    else "on the practice deny-list"
                hits[key] = [line, 1, '"%s" — %s' % (match.group(0), why)]
    for (rel, _), (line, count, message) in hits.items():
        rep.fail(rel, line, "SWP001", message + (" (%d occurrences)" % count if count > 1 else ""))

    extra = "%d file(s) under %s" % (files, root.relative_to(site))
    if allowed:
        extra += " · cleared names allowed in %s: %s" % (
            content_rel, ", ".join("%s (%d)" % (name, n) for name, n in sorted(allowed.items())))
    return rep.render(extra)


if __name__ == "__main__":
    raise SystemExit(main())
