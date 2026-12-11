#!/usr/bin/env node
/**
 * insert-product.mjs — splice one product entry into a practice site's data files.
 *
 *   node insert-product.mjs --entry entry.js --content <site>/site/data/content.js \
 *        [--config <site>/site/data/config.js --config-entry entry.js] \
 *        [--links <site>/links.json [--demo-path demo/<slug>/index.html]] \
 *        [--before <slug>] [--dry-run]
 *
 * WHY A TOOL. The entry goes inside `products: [ … ]`, which is 2,000 lines into
 * a 190 KB file whose last element has no trailing comma. Hand-editing it is how
 * a build breaks silently: an entry pasted after the closing bracket parses fine
 * and renders nothing. This does the splice, then re-runs the file through a
 * sandbox and refuses to write unless the catalog actually grew by one. With
 * --links it also writes the product's kit-links entry (site round 12), because
 * the site's checker fails a product that has none, and a step done by hand is
 * the step a rebuild forgets.
 *
 * WHAT IT REFUSES TO DO
 *   - overwrite a slug that already exists (there is no --force: replacing an
 *     entry is an edit of the site's own copy, made in the site's own repo);
 *   - write anything when the spliced file does not evaluate, or when the
 *     product count did not go up by exactly one;
 *   - touch config.js unless both --config and --config-entry are given;
 *   - write an entry with no `contactPerson`, or one that is not an id in the site's
 *     `shared.people` (site round 13), where the site defines `shared.people`;
 *   - on a site whose manifest (above --content) declares contract round 22 or
 *     later, write a solution entry in a shape the site retired in that round: one with
 *     `technology.narrative`, `.stack` or `.capabilities`, or a `jumpstart` block, or
 *     one missing `technology.line`, `.diagram`, `.oracle` or `delivery`; or one whose
 *     `technology.diagram.engine.outside` is not a real boolean (round 32: `true`
 *     draws an engine the company brings under the cloud). An accelerator
 *     (`kind: "accelerator"`) has its own shape and is left to the site's checker;
 *   - accept `--figure-alt`: the content.js `media` map it wrote is retired, and the
 *     product page draws the strip from the entry's own `technology.diagram`;
 *   - add a kit-links entry that links.json already carries, or write to a
 *     links.json that is not valid JSON or has no `products` object. Every
 *     refusal comes before the first write: a refused run writes nothing anywhere.
 *
 * INPUTS
 *   --entry <file>         a file holding ONE product object literal. Leading and
 *                          trailing comments are fine, and so are the extra blocks
 *                          of an exemplar tools/exemplar.mjs wrote: the first balanced
 *                          {...} carrying a `slug:` key — bare, or JSON-quoted
 *                          `"slug":` as the generated exemplar writes it — is taken
 *                          and the rest ignored.
 *   --content <file>       the target site/data/content.js.
 *   --config <file>        the target site/data/config.js (optional).
 *   --config-entry <file>  a file holding ONE `"<slug>": { … }` switch block, or
 *                          the exemplar file, from which the block whose key is
 *                          this slug is taken (optional; requires --config).
 *                          The slug also joins `productOrder`, before the first
 *                          accelerator, which closes the list (else at its end).
 *   --links <file>         the site's links.json, at the repo root (optional).
 *                          Adds `products["<slug>"]` with the six kit keys in the
 *                          site's order, every one "" until its artifact exists.
 *   --demo-path <path>     the walkthrough's path inside the publish root, written
 *                          as `interactiveDemo` (optional; requires --links). Pass
 *                          it only once the walkthrough is on disk: the site's
 *                          sync-links step fails a path that is not.
 *   --before <slug>        insert before that entry. Default: before the first
 *                          accelerator in the array, else at its end.
 *   --dry-run              report what would change; write nothing.
 *
 * BACKUPS. Every file a run changes is copied first, to
 * <site root>/.work/insert-product/<ISO timestamp, colons as dashes>/<its name>,
 * the site root being the nearest folder above --content that holds
 * site.manifest.json. The site repo autosyncs and git-ignores only .work/, so a
 * backup beside content.js would be committed. With no manifest above --content
 * (a scratch copy), each backup sits beside its file as <name>.bak. The run
 * prints where they went.
 *
 * After a run, run the site's paths.syncLinks from the site root: it validates
 * links.json and rewrites the kit email's catalog from content.js, and the
 * checker fails a stale one. Then the site's checker.run.
 *
 * Exit 0 written (or dry-run clean) · 1 refused · 2 an input missing or not found.
 * Dependency-free: any Node ≥ 14.
 */

import { readFileSync, writeFileSync, existsSync, copyFileSync, mkdirSync } from "node:fs";
import { resolve, basename, dirname, join } from "node:path";
import vm from "node:vm";

const ARGV = process.argv.slice(2);
const opt = (n) => { const i = ARGV.indexOf("--" + n); return i !== -1 && i + 1 < ARGV.length ? ARGV[i + 1] : ""; };
const has = (n) => ARGV.indexOf("--" + n) !== -1;

if (has("help") || !ARGV.length) {
  /* The header comment is the help: every line from `/**` to its closing `*\/`. */
  const lines = readFileSync(new URL(import.meta.url)).toString().split("\n");
  const end = lines.findIndex((l, i) => i > 1 && /^\s*\*\/\s*$/.test(l));
  console.log(lines.slice(2, end === -1 ? lines.length : end).join("\n").replace(/^ ?\*\/?/gm, ""));
  process.exit(0);
}

const die = (code, msg) => { console.error("insert-product: " + msg); process.exit(code); };
const need = (p, what) => { if (!p) die(2, "missing --" + what); const a = resolve(p); if (!existsSync(a)) die(2, what + " not found: " + a); return a; };

const ENTRY = need(opt("entry"), "entry");
const CONTENT = need(opt("content"), "content");
const CONFIG = opt("config") ? need(opt("config"), "config") : "";
const CONFIG_ENTRY = opt("config-entry") ? need(opt("config-entry"), "config-entry") : "";
const LINKS = opt("links") ? need(opt("links"), "links") : "";
const DEMO_PATH = opt("demo-path");
const BEFORE = opt("before");
const DRY = has("dry-run");
if (has("figure-alt")) {
  die(2, "--figure-alt is retired: since the site's round 22 the product page draws the strip from the " +
    "entry's own technology.diagram, and content.js has no media map — drop the flag");
}
if (CONFIG && !CONFIG_ENTRY) die(2, "--config needs --config-entry");
if (CONFIG_ENTRY && !CONFIG) die(2, "--config-entry needs --config");
if (has("links") && !LINKS) die(2, "--links needs a file: the site's links.json");
if (has("demo-path") && !DEMO_PATH) die(2, "--demo-path needs a path, e.g. demo/<slug>/index.html");
if (DEMO_PATH && !LINKS) die(2, "--demo-path needs --links");

/* ---------------------------------------------------------------- scanning */
/* A source-aware bracket walk: it steps over strings, template literals and
   comments, so a `]` inside a sentence of body copy cannot end the array. */
function matchBracket(src, openIdx) {
  const open = src[openIdx];
  const close = open === "[" ? "]" : "}";
  let depth = 0;
  for (let i = openIdx; i < src.length; i++) {
    const c = src[i];
    if (c === '"' || c === "'" || c === "`") {
      const q = c;
      i++;
      while (i < src.length && src[i] !== q) { if (src[i] === "\\") i++; i++; }
      continue;
    }
    if (c === "/" && src[i + 1] === "/") { while (i < src.length && src[i] !== "\n") i++; continue; }
    if (c === "/" && src[i + 1] === "*") { i += 2; while (i < src.length && !(src[i] === "*" && src[i + 1] === "/")) i++; i++; continue; }
    if (c === open) depth++;
    else if (c === close) { depth--; if (depth === 0) return i; }
  }
  return -1;
}

/* The first balanced {...} that carries a `slug:` key — so the exemplar file,
   which also holds a config block and a diagram block, yields the right one.
   SLUG_KEY accepts the key bare (`slug:`) or JSON-quoted (`"slug":`): the site
   writes keys bare, tools/exemplar.mjs serializes the exemplar as JSON. */
const SLUG_KEY = "\\bslug[\"']?\\s*:\\s*";
function firstObjectWith(src, keyRe) {
  for (let i = 0; i < src.length; i++) {
    if (src[i] !== "{") continue;
    const end = matchBracket(src, i);
    if (end === -1) continue;
    const body = src.slice(i, end + 1);
    if (keyRe.test(body)) return { text: body, start: i, end };
    i = end;
  }
  return null;
}

function slugOf(text) {
  const m = text.match(new RegExp(SLUG_KEY + "[\"']([^\"']+)[\"']"));
  return m ? m[1] : "";
}

/* The site's content.js resolves logo paths through window.brandAsset(), which the
   site's assets/brand.js defines; the site's own checker runs brand.js first, and so
   does this sandbox — without it the live content.js does not evaluate (2026-09-24). */
const BRAND_JS = join(dirname(CONTENT), "..", "assets", "brand.js");
const PRELUDE = existsSync(BRAND_JS) ? readFileSync(BRAND_JS, "utf8") : "";
function evalSite(src, filename) {
  const box = { window: {} };
  vm.createContext(box);
  if (PRELUDE) vm.runInContext(PRELUDE, box, { filename: "brand.js" });
  vm.runInContext(src, box, { filename });
  return box.window;
}

/* The site: the nearest folder above --content that holds site.manifest.json, and
   the contract round it declares (0 for a scratch copy with no manifest). */
function siteRootOf(file) {
  for (let dir = dirname(file); ; dir = dirname(dir)) {
    if (existsSync(join(dir, "site.manifest.json"))) return dir;
    if (dirname(dir) === dir) return "";
  }
}
const SITE_ROOT = siteRootOf(CONTENT);
let ROUND = 0;
if (SITE_ROOT) {
  try { ROUND = Number((JSON.parse(readFileSync(join(SITE_ROOT, "site.manifest.json"), "utf8")).contract || {}).round) || 0; }
  catch (e) { die(2, "site.manifest.json above --content cannot be read: " + e.message); }
}

/* ------------------------------------------------------------------ entry */
const entrySrc = readFileSync(ENTRY, "utf8");
const found = firstObjectWith(entrySrc, new RegExp(SLUG_KEY + "[\"']"));
if (!found) die(1, "no product object literal (an object carrying a `slug:` key) found in " + basename(ENTRY));
const slug = slugOf(found.text);
if (!slug) die(1, "the entry has no readable slug");

/* ---------------------------------------------------------------- content */
const contentSrc = readFileSync(CONTENT, "utf8");
const before = evalSite(contentSrc, "content.js").SITE_CONTENT;
if (!before || !Array.isArray(before.products)) die(1, "content.js does not define window.SITE_CONTENT.products");
if (before.products.some((p) => p && p.slug === slug)) {
  die(1, 'slug "' + slug + '" is already in the catalog — edit that entry in the site repo instead; this tool never overwrites one');
}

const arrIdx = contentSrc.search(/\n\s*products\s*:\s*\[/);
if (arrIdx === -1) die(1, "no `products: [` array found in content.js");
const openIdx = contentSrc.indexOf("[", arrIdx);
const closeIdx = matchBracket(contentSrc, openIdx);
if (closeIdx === -1) die(1, "the `products: [` array is not balanced");

/* Keep the file's comma discipline: entries are separated by `,`, the last one
   carries none. The entry goes in verbatim — its own internal indentation is
   left alone, because reflowing someone's copy is how a diff stops being
   reviewable. Only the first line is re-indented to the array's depth. */
const indent = (contentSrc.slice(0, openIdx).match(/\n(\s*)products\s*:\s*\[?\s*$/) || ["", "    "])[1] + "  ";
const normalized = found.text.replace(/^\s+/, "");
/* The entry is the inserting session's region, marked as the site's sessions mark
   theirs, so a later session patches it rather than rebuilding around it. The
   comma stays inside the region; no other region is touched. */
const BEGIN = (pad) => pad + "/* " + slug + ":BEGIN (oracle-packs listing, insert-product.mjs) */\n";
const END = (pad) => pad + "/* " + slug + ":END */\n";

/* The array's own elements, found by walking it (a regex from the top of the file
   matched the first `{` line anywhere above the array, so --before always failed). */
function elementsOf(src, open, close) {
  const els = [];
  for (let i = open + 1; i < close; i++) {
    const c = src[i];
    if (c === "/" && src[i + 1] === "/") { while (i < close && src[i] !== "\n") i++; continue; }
    if (c === "/" && src[i + 1] === "*") { i += 2; while (i < close && !(src[i] === "*" && src[i + 1] === "/")) i++; i++; continue; }
    if (c !== "{") continue;
    const end = matchBracket(src, i);
    if (end === -1 || end > close) break;
    els.push({ start: i, end, slug: slugOf(src.slice(i, end + 1)) });
    i = end;
  }
  return els;
}
const elements = elementsOf(contentSrc, openIdx, closeIdx);

/* Where a new entry goes in above the line at `lineStart`: a block comment on its own
   line(s) directly above is that line's heading (a BEGIN marker, a note) and stays with
   it; a region's END marker belongs to the entry before and never moves, or the new
   entry would land inside that entry's region. Comments do not nest, so the last
   opening above the line is the only candidate. `from` bounds the search. */
function headingStart(src, from, lineStart) {
  const above = src.slice(from, lineStart);
  const k = above.lastIndexOf("/*");
  if (k === -1) return lineStart;
  const c = above.slice(k);
  if (!/^\/\*[^]*?\*\/[ \t]*\n$/.test(c) || c.indexOf("*/") !== c.lastIndexOf("*/")) return lineStart;
  if (/^\/\*\s*[\w.-]+:END\b/.test(c)) return lineStart;
  const cStart = above.lastIndexOf("\n", k) + 1;
  return /^[ \t]*$/.test(above.slice(cStart, k)) ? from + cStart : lineStart;
}
const esc = (s) => s.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
/* The block comments that end a piece of source (an entry's END marker): a comma
   before them still separates that entry, so they are left out when looking for one. */
const TRAILING_COMMENTS = /(?:\s*\/\*(?:[^*]|\*(?!\/))*\*\/)+\s*$/;
const needsComma = (head, open) => {
  const bare = head.replace(TRAILING_COMMENTS, "");
  return !(bare.endsWith(",") || bare.endsWith(open) || !bare.trim());
};

/* Where it goes: before --before, else before the first accelerator (the site keeps
   it last in products[], PROVENANCE §74), else at the end. An element's leading
   comment block stays with it, so the new entry lands above that comment. */
const accelerator = before.products.find((p) => p && p.kind === "accelerator");
const beforeSlug = BEFORE || (accelerator ? accelerator.slug : "");
let out;
let where;
let index = elements.length;
if (beforeSlug) {
  const at = elements.findIndex((el) => el.slug === beforeSlug);
  if (at === -1) die(1, '--before "' + beforeSlug + '" names no entry inside the products array');
  index = at;
  const el = elements[at];
  const prevEnd = at > 0 ? elements[at - 1].end + 1 : openIdx + 1;
  let lineStart = contentSrc.lastIndexOf("\n", el.start) + 1;
  if (!/^[ \t]*$/.test(contentSrc.slice(lineStart, el.start))) {
    /* The target shares its line (`}, {`): the new entry goes in on that line. */
    out = contentSrc.slice(0, el.start) + normalized + ", " + contentSrc.slice(el.start);
  } else {
    lineStart = headingStart(contentSrc, prevEnd, lineStart);
    const pad = (contentSrc.slice(lineStart).match(/^[ \t]*/) || [""])[0];
    out = contentSrc.slice(0, lineStart) + BEGIN(pad) + pad + normalized + ",\n" + END(pad) + "\n" +
      contentSrc.slice(lineStart);
  }
  where = BEFORE ? "before " + BEFORE : "before the accelerator " + beforeSlug;
} else {
  /* Append: the previous last entry needs the comma it does not have. It goes after
     that entry's END marker, if it has one, so its region is left as it was. */
  const head = contentSrc.slice(0, closeIdx).replace(/\s*$/, "");
  const tail = contentSrc.slice(closeIdx);
  const sep = needsComma(head, "[") ? "," : "";
  out = head + sep + "\n\n" + BEGIN(indent) + indent + normalized + "\n" + END(indent) + indent.slice(0, -2) + tail;
  where = "at the end of the array";
}

/* The site's sentence-case overlay (content-case.js, loaded after content.js)
   re-cases the older entries by their index: an entry inserted at or before one
   of them would move the overlay onto the wrong product. */
const CASE_JS = join(dirname(CONTENT), "content-case.js");
if (existsSync(CASE_JS)) {
  const caseIdx = [...readFileSync(CASE_JS, "utf8").matchAll(/products\[(\d+)\]/g)].map((m) => Number(m[1]));
  const lastCased = caseIdx.length ? Math.max(...caseIdx) : -1;
  if (index <= lastCased) {
    die(1, "inserting at products[" + index + "] would shift products[" + lastCased + "], which " +
      basename(CASE_JS) + " re-cases by index — pass --before an entry after it — nothing written");
  }
}

/* -------------------------------------------------------------- verify */
let after;
try {
  after = evalSite(out, "content.js (spliced)").SITE_CONTENT;
} catch (e) {
  die(1, "the spliced content.js does not evaluate — nothing written: " + e.message);
}
if (!after || !Array.isArray(after.products)) die(1, "the spliced file lost window.SITE_CONTENT.products — nothing written");
if (after.products.length !== before.products.length + 1) {
  die(1, "the spliced file holds " + after.products.length + " products, expected " + (before.products.length + 1) + " — nothing written");
}
if (!after.products.some((p) => p && p.slug === slug)) die(1, 'slug "' + slug + '" is not in the spliced catalog — nothing written');

/* Site round 13: every product names its lead, an id in shared.people, and the site's
   checker fails a missing or unknown one — so refuse here, before anything is written.
   A site (or a fixture) that defines no shared.people is left alone. */
const people = after.shared && after.shared.people;
if (people && typeof people === "object" && !Array.isArray(people)) {
  const inserted = after.products.find((p) => p && p.slug === slug) || {};
  const ids = Object.keys(people).join(", ");
  if (typeof inserted.contactPerson !== "string" || !inserted.contactPerson) {
    die(1, "the entry has no contactPerson — the site names each product's lead, an id in shared.people (" + ids + ") — nothing written");
  }
  if (!Object.prototype.hasOwnProperty.call(people, inserted.contactPerson)) {
    die(1, 'contactPerson "' + inserted.contactPerson + '" is not an id in shared.people (' + ids + ") — nothing written");
  }
}

/* ---------------------------------------------------------------- shape */
/* Site round 22: the Technology tab is the strip (`technology.diagram`, printed by
   diagram_to_site.py --strip), one line and the Oracle products widget; the Delivery
   tab is the packages table. The shapes the listing wrote before it render nowhere and
   fail the site's checker by name, so they are refused here, before anything is
   written. Round 32's `engine.outside` is a real boolean or absent: a quoted "true"
   would draw the engine inside the cloud and nothing would say so. An accelerator
   (`kind: "accelerator"`) has its own shape, which only the site's checker holds. */
const newEntry = after.products.find((p) => p && p.slug === slug) || {};
if (ROUND >= 22 && newEntry.kind !== "accelerator") {
  const t = newEntry.technology && typeof newEntry.technology === "object" ? newEntry.technology : {};
  const problems = [];
  ["narrative", "stack", "capabilities"].forEach((k) => {
    if (t[k] !== undefined) problems.push("technology." + k + " is retired (round 22)");
  });
  if (newEntry.jumpstart !== undefined) problems.push("jumpstart is retired (round 22: the Delivery tab is `delivery`)");
  if (typeof t.line !== "string" || !t.line.trim()) problems.push("technology.line is missing");
  if (!t.diagram || typeof t.diagram !== "object") {
    problems.push("technology.diagram is missing (diagram_to_site.py <spec> --strip prints it)");
  } else if (t.diagram.engine && t.diagram.engine.outside !== undefined && typeof t.diagram.engine.outside !== "boolean") {
    problems.push("technology.diagram.engine.outside is " + JSON.stringify(t.diagram.engine.outside) + ", not true or false");
  }
  if (!Array.isArray(t.oracle) || !t.oracle.length) problems.push("technology.oracle is missing");
  if (!newEntry.delivery || typeof newEntry.delivery !== "object") problems.push("delivery is missing");
  if (problems.length) die(1, "the entry is not in the site's current shape: " + problems.join("; ") + " — nothing written");
}

/* --------------------------------------------------------------- config */
let cfgOut = "", cfgNote = "";
if (CONFIG) {
  const cfgEntrySrc = readFileSync(CONFIG_ENTRY, "utf8");
  const keyRe = new RegExp('["\']' + slug.replace(/[.*+?^${}()|[\]\\]/g, "\\$&") + '["\']\\s*:\\s*\\{');
  const km = cfgEntrySrc.match(keyRe);
  if (!km) die(1, 'no `"' + slug + '": { … }` switch block found in ' + basename(CONFIG_ENTRY));
  const blockOpen = cfgEntrySrc.indexOf("{", km.index + km[0].length - 1);
  const blockEnd = matchBracket(cfgEntrySrc, blockOpen);
  if (blockEnd === -1) die(1, "the config switch block is not balanced");
  const block = '"' + slug + '": ' + cfgEntrySrc.slice(blockOpen, blockEnd + 1);

  const cfgSrc = readFileSync(CONFIG, "utf8");
  const cfgBefore = evalSite(cfgSrc, "config.js").SITE_CONFIG;
  if (cfgBefore && cfgBefore.products && cfgBefore.products[slug]) {
    die(1, 'config.js already carries "' + slug + '" — nothing written');
  }
  const pIdx = cfgSrc.search(/\n\s*products\s*:\s*\{/);
  if (pIdx === -1) die(1, "no `products: {` map found in config.js");
  const pOpen = cfgSrc.indexOf("{", pIdx);
  const pClose = matchBracket(cfgSrc, pOpen);
  if (pClose === -1) die(1, "the `products: {` map is not balanced");
  /* The switch block goes in where the products array put the entry: before the first
     accelerator's block, above its heading (the site's sessions keep the accelerator
     last and in its own marked region), so the new block carries its own comma inside
     its own region and no other region is touched; else at the end of the map. */
  const accSlugs = before.products.filter((p) => p && p.kind === "accelerator").map((p) => p.slug);
  let accAt = -1, accSlug = "";
  for (const s of accSlugs) {
    const m = new RegExp('["\']' + esc(s) + '["\']\\s*:\\s*\\{').exec(cfgSrc.slice(pOpen, pClose));
    if (m && (accAt === -1 || pOpen + m.index < accAt)) { accAt = pOpen + m.index; accSlug = s; }
  }
  const accLine = accAt === -1 ? -1 : cfgSrc.lastIndexOf("\n", accAt) + 1;
  if (accLine !== -1 && /^[ \t]*$/.test(cfgSrc.slice(accLine, accAt))) {
    const at = headingStart(cfgSrc, pOpen + 1, accLine);
    const pad = (cfgSrc.slice(at).match(/^[ \t]*/) || [""])[0] || "    ";
    cfgOut = cfgSrc.slice(0, at) + BEGIN(pad) + pad + block + ",\n" + END(pad) + cfgSrc.slice(at);
    cfgNote = " before " + accSlug;
  } else {
    const cHead = cfgSrc.slice(0, pClose).replace(/\s*$/, "");
    const cTail = cfgSrc.slice(pClose);
    const cSep = needsComma(cHead, "{") ? "," : "";
    cfgOut = cHead + cSep + "\n" + BEGIN("    ") + "    " + block + "\n" + END("    ") + "  " + cTail;
  }

  /* productOrder is owner-controlled: a new slug joins it before the first
     accelerator, which closes the list (PROVENANCE §74), above that slug's own
     heading comment; else at the end. The owner moves it. An absent productOrder
     is left absent. */
  const orderRe = /(productOrder\s*:\s*\[)([^\]]*)(\])/;
  if (orderRe.test(cfgOut)) {
    cfgOut = cfgOut.replace(orderRe, (all, a, body, z) => {
      if (new RegExp('["\']' + esc(slug) + '["\']').test(body)) return all;
      let at = -1, atSlug = "";
      for (const s of accSlugs) {
        const m = body.match(new RegExp('["\']' + esc(s) + '["\']'));
        if (m && (at === -1 || m.index < at)) { at = m.index; atSlug = s; }
      }
      if (at === -1) {
        const trimmed = body.replace(/\s*$/, "");
        const sep2 = needsComma(trimmed, "[") ? "," : "";
        cfgNote += " · appended to productOrder";
        return a + trimmed + sep2 + '\n    "' + slug + '"\n  ' + z;
      }
      const nl = body.lastIndexOf("\n", at);
      if (nl === -1 || !/^[ \t]*$/.test(body.slice(nl + 1, at))) {
        /* The accelerator shares its line (a one-line list, or a slug before it on its
           line): the new slug goes in on that line, right before it. */
        cfgNote += " · added to productOrder before " + atSlug;
        return a + body.slice(0, at) + '"' + slug + '", ' + body.slice(at) + z;
      }
      const lineStart = headingStart(body, 0, nl + 1);
      const pad = (body.slice(lineStart).match(/^[ \t]*/) || ["    "])[0] || "    ";
      cfgNote += " · added to productOrder before " + atSlug;
      return a + body.slice(0, lineStart) + pad + '"' + slug + '",\n' + body.slice(lineStart) + z;
    });
  }
  try {
    const cfgAfter = evalSite(cfgOut, "config.js (spliced)").SITE_CONFIG;
    if (!cfgAfter || !cfgAfter.products || !cfgAfter.products[slug]) throw new Error("slug not present after splice");
  } catch (e) {
    die(1, "the spliced config.js does not evaluate — nothing written: " + e.message);
  }
}

/* ---------------------------------------------------------------- links */
/* The kit-links entry (site round 12): the six keys in the site's own order,
   each "" until its artifact exists. links.json is JSON, so it is parsed and
   re-serialized rather than spliced; a round trip keeps its key order. */
const LINK_KEYS = ["onePager", "salesDeck", "featureList", "interactiveDemo", "interactiveDemoArtifact", "video"];
let linksOut = "", linksNote = "";
if (LINKS) {
  let links;
  try {
    links = JSON.parse(readFileSync(LINKS, "utf8"));
  } catch (e) {
    die(1, basename(LINKS) + " is not valid JSON — nothing written: " + e.message);
  }
  const isMap = (v) => v !== null && typeof v === "object" && !Array.isArray(v);
  if (!isMap(links) || !isMap(links.products)) die(1, basename(LINKS) + " has no `products` object — nothing written");
  if (Object.prototype.hasOwnProperty.call(links.products, slug)) {
    die(1, basename(LINKS) + ' already carries "' + slug + '" — nothing written');
  }
  const linkEntry = {};
  for (const key of LINK_KEYS) linkEntry[key] = key === "interactiveDemo" ? DEMO_PATH : "";
  links.products[slug] = linkEntry;
  linksOut = JSON.stringify(links, null, 2) + "\n";
  linksNote = " · links.json kit-links entry added (" +
    (DEMO_PATH ? "interactiveDemo " + DEMO_PATH + ", the other five empty" : "all six keys empty") + ")";
}

/* ---------------------------------------------------------------- write */
const summary =
  'insert-product: "' + slug + '" ' + where + " — content.js " +
  before.products.length + " → " + after.products.length + " products" +
  (CONFIG ? " · config.js switch block added" + cfgNote : "") + linksNote;

if (DRY) { console.log("[dry-run] " + summary); console.log("[dry-run] nothing written"); process.exit(0); }

/* Backups leave the site's tree (header, BACKUPS): into the git-ignored
   .work/ of the nearest folder above --content that holds site.manifest.json,
   else beside each file as <name>.bak. */
const BACKUP_DIR = SITE_ROOT
  ? join(SITE_ROOT, ".work", "insert-product", new Date().toISOString().replace(/:/g, "-"))
  : "";
function backup(file) {
  const to = BACKUP_DIR ? join(BACKUP_DIR, basename(file)) : file + ".bak";
  if (BACKUP_DIR) mkdirSync(BACKUP_DIR, { recursive: true });
  copyFileSync(file, to);
  return to;
}

const backups = [backup(CONTENT)];
writeFileSync(CONTENT, out, "utf8");
if (CONFIG) {
  backups.push(backup(CONFIG));
  writeFileSync(CONFIG, cfgOut, "utf8");
}
if (LINKS) {
  backups.push(backup(LINKS));
  writeFileSync(LINKS, linksOut, "utf8");
}
console.log(summary);
console.log(BACKUP_DIR
  ? "insert-product: backups in " + BACKUP_DIR + "/ (" + backups.map((b) => basename(b)).join(", ") + "), inside the site's git-ignored .work/"
  : "insert-product: no site.manifest.json above " + basename(CONTENT) + ", so the backups sit beside the files: " + backups.join(", "));
console.log("insert-product: now run, from the site root, the manifest's paths.syncLinks (it validates links.json and " +
  "rewrites the kit email's catalog from content.js), then its checker.run, before anything else.");
