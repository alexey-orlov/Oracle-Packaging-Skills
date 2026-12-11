# Publishing

**What this is.** Putting the changed site live, **only when the owner asks**, with the three gates green. Every value comes from the site manifest's `publish` block and the site's `startHere`, never from memory: the page is `publish.target` (`publish.targetSlug`); `publish.neverPublishTo` is refused; any other target makes a *second* page.

**The checks**

1. **Sessions share the site.** Before publishing, ask any other session working on it to hold, and publish on the version the last publish left.
2. **Read who will see it first**: the page's sharing (`get_artifact` › `read`). The go-ahead question names them ("everyone in your organization").
3. **Stage, never publish from the tree**: `publish.stage.run`, from `publish.stage.from`, writes `publish.stage.out` and the list `publish.stage.fileList`. The stage holds only what the page references, with code comments removed and `data/links.js` built from `links.json`; `publish.neverInArtifact` is never in it. Where the page tools cannot read the site root, copy the stage into the scratchpad and publish from there.
4. **Only the changed files**: `list_files` gives each live file's `sha256`; `shasum -a 256` the staged copies; publish those that differ, and name in `remove` a live file the stage no longer holds.
5. **Read each differing file's diff first** (`read_file` gives the live copy). When it holds more than your change, another session's unfinished work is in the tree: publish the live file plus your hunks.
6. **`publish_files`** with `slug` = `publish.targetSlug`, `base_version` from `list_files`, `shared_live` = the page's `read` value once shared.
7. **A refusal is a conflict**: `list_files` again, compare again, publish on the new version. Never force past it.
8. **Confirm with `list_files`**: every new file is live, and nothing that should not be.
9. **A walkthrough is its own page**: publish it standalone, record its URL in `links.json` (`interactiveDemoArtifact`), run `paths.syncLinks`; the next stage builds it into `data/links.js`.
