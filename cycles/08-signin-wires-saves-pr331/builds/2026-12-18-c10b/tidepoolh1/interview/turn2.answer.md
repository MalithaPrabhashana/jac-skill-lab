Counts are rough. I rebuilt them from this session's transcript; nothing was measured.

## 1–2. The three places that cost the most tool calls

**A. Testing in the browser that a new score is saved, which turned up the date bug (about 13 calls)**
- **What I was trying to do:** confirm that `front.jac` writes the scores back to `localStorage`. The only way to reach that code was to play a real run to game over.
- **The calls:** two long runs of 50–120 s each, typing a name, screenshots, a `date` / `date -u` / `browse eval` comparison, a fix that failed on stale text (see C), reading the annex, a rewrite, and the second run.
- **What worked:** passing `TIDEPOOL_TODAY` from the page through `canvas_host`'s `env`. The second run then saved `XYZ|70|2026-12-18`.
- **What would have saved calls:** nothing I read says the page's clock is UTC. The table "What raylib's window is in a page" in `apps/hosts` has rows for keys, files and the clipboard, but none for time or time zone. With that row, the date would have been right on the first run and the second run wouldn't have been needed.

**B. `mount` and the UI plugin for `front.jac` (about 9 calls)**
- **What I was trying to do:** get the "page of the project's own" example to build.
- **The calls:**
  1. Write the page and check it (E1145).
  2. `neojac docs search mount`.
  3. Read `apps/pages` and `apps/ui-bindings`.
  4. Grep `jac-toml` for the key.
  5. More of `ui-bindings`.
  6. `ui = "dom"` (E1145 again).
  7. `[spaces.front.ui] plugin = "dom"` (E1145 again).
  8. `neojac check` with no path, plus reading the E1145 entry.
  9. `neojac check` and `neojac build site` with their exit codes shown.
- **What worked:** `[spaces.front.ui] plugin = "dom"`, checked with `neojac check` (no path) or `neojac build site`.
- **What would have saved calls:**
  - The `apps/hosts` example could carry the `jac.toml` lines it needs, `[spaces.front.ui] plugin = "dom"`, which would have saved about 6 calls.
  - The checker could warn that `neojac check <file>` ignores the space's plugin, which would have saved about 2.

**C. Edits that missed because `fmt --fix` had already moved the code (about 8 calls)**
- **What happened:** I wrote a Python find-and-replace against text I had written earlier. By then `neojac fmt --fix` had reflowed `archwire.jac` and moved the function bodies into `impl/` files. My matches failed, and in one case they left duplicate bodies (W3010, E2017).
- **Where it happened:** the step-3 archwire and `play/game.jac`, about 5 calls; `front.jac` during the date fix, about 3 calls.
- **What worked:** deleting the stale `impl/` file and rewriting the whole module.
- **What would have saved calls:** the doc was there. `writing-jac` step 3 says "From then on, change a body in `impl/<module>.impl.jac`", and I had read it but didn't follow it. `building-a-game` rule 3 ("`neojac fmt --fix .` moves what is misplaced") nudged me toward writing bodies inline first.

Next after these: checking the neojac binary against the release, about 7 calls, which was slow downloading and not a docs issue.

## 3. Error codes I hit more than once

- **E0013 (reserved word):** first `by` in step 1, then `entry` in step 4. `building-a-game` rule 2 lists both, and even warns that `bx, by` ends in one. I still picked natural names: tail coordinates, then score entries.
- **E1146 (wired name not used):** step 1 (`WATER_RGB`, `POOL_W`, `POOL_H`) and step 2 (`POOL_W`, `POOL_H` into `screen.draw`). Both times I wrote wires ahead of the code. `starting-a-project` says to write the code first and then the wire.
- **E2373 (docstring summary over 120 characters):** step 3 (`play.game`, `world.tide`), then `play.game` again in step 4 at 122 characters. I wrote long summaries again, and `fmt --fix` doesn't shorten them.
- **E1145 (`mount`):** three times in B above. The per-file check kept resolving `@jac/runtime` under React whatever `jac.toml` said, so changing the setting never changed the result.

## 4. Calls on keeping scores across reloads, and on `neojac dev` rebuilds

**Keeping scores across reloads: about 25 calls in all.**
- About 9 to get `front.jac` building (B).
- About 3 to seed `localStorage` and confirm it was read on reload (`browse --help`, `storage local set`, screenshot).
- About 13 to test the save path and fix the date (A).

**Waiting on or working around `neojac dev` rebuilds: about 8 calls.**
- 7 calls each opened with a `sleep` of 15–75 s before `browse reload` and a screenshot.
- 1 was a restart (stop by PID, start `neojac dev site`) when the app changed from `page` to `site`.
- The log said `page was not built: what is running is as it was` once, and the sleep covered it.

## 5. Where the tests are, and whether the folder rule held

The tests are in:
- `play/test/fish.test.jac`
- `play/test/game.test.jac`
- `play/test/jelly.test.jac`
- `play/test/scores.test.jac`
- `world/test/tide.test.jac`

The rule held, and `neojac test` found all 5 modules (32 tests). I broke it once along the way: `play/test/scratch.test.jac` gave `neojac: cannot read play/scratch.jac`, because the file must be named after its module. Renaming it to `game.test.jac` fixed it.

## The skill I started from (`building-a-game`)

**Parts I read and never used:**
- **"Make an original game":** the brief was already original. Keep it; it's one line and it matters when the request names a known game.
- **"Draw in code unless the game has art" and the `[spaces.web] files` setting for asset folders:** unused, since there were no files. Keep: it's short, and it is the fix for the "page is blank" mistake.
- **Step 4, "Hand it over" (the `neojac code` App card, Run on `page` and `game`):** unused, because the user wasn't in `neojac code`. Move it to the `toolchain/code` page and leave a one-line pointer.
- **Mistakes table rows E1001, E1328, E1452 and "opens a file the page does not have":** none came up. Keep them; they're cheap and specific to games.
- **`neojac query hover` under "Where to look things up":** unused. Keep it; it's one line.

**What sent me the wrong way:**
- **Step 3, `neojac browse press Enter`:** it didn't start the game. The skill's own Mistakes table explains why. The example should use `keydown`, a pause, then `keyup`.
- **Rule 3, "`neojac fmt --fix .` moves what is misplaced":** I read it as permission to write bodies inline. That set up the missed edits in C.
- **The step-1 archwire names its web app `page`:** when I added a page of my own, I had to rename it to `site` and restart the dev server. That cost one call. The pointer to a page of your own (and keeping data through it) is a sub-bullet of step 2, so I found it late.
- **"Running `neojac run game` opens a real window":** I tried the desktop binary from this shell and it exited ("Failed to initialize platform"). The skill doesn't say this happens without a window server.
