## 1. The three places that cost the most tool calls

These counts are rough, from my reading of the transcript.

1. **Keeping high scores across reloads, and the browser date (about 23 calls).**
   - **Trying to do:** confirm that scores survive a page reload, then make the browser save today's local date instead of the UTC one.
   - **What happened:** saving across a reload worked on the first try (4 calls). The rest went on the date: a `TZ` env attempt in `front.jac` that landed in the wrong file, then the same edit in `impl/front.impl.jac`, a check of the browser's time zone, two background watches, several 110-second sleeps, screenshots, typing initials and reloads. Then a `setInterval` I added, and finally taking `TZ` back out.
   - **What finally worked:** nothing for the date. I accepted UTC. Saving on reload worked as the docs describe.
2. **Duplicated bodies in `impl/` annexes (about 9 calls, steps 2–4).**
   - **Trying to do:** add new features by rewriting whole module files.
   - **What happened:** each rewrite plus `fmt --fix` appended a second copy of each body to the existing annex. That gave E2017, W3010 and E2087. It took calls to inspect the declarations, list the annexes, hand-rewrite `fish`, `draw`, `game` and `jelly` annexes, and add the missing `spawn_jelly` body.
   - **What finally worked:** in step 4, deleting `impl/` and letting `fmt --fix` regenerate it from complete module files, then one call to confirm the result.
3. **The fish's tail (about 7 calls).**
   - **Trying to do:** make the tail triangle visible.
   - **What happened:** I widened the triangle, reloaded and screenshotted, then reversed its winding, reloaded and screenshotted again, each time reading the image.
   - **What finally worked:** replacing the triangle with `DrawEllipse`.

Starting the game in the browser was next, at about 5 calls.

## 2. What would have saved those calls

1. **Scores and date:** nothing I opened says what `date.today()` returns in a wasm page, or whether `env` `TZ` is honoured. One line in the "What raylib's window is in a page" table of `apps/hosts` saying "the clock and date are UTC" would have saved about 15 calls. The rest was my own doubt about "No timer is needed" in `apps/hosts`.
2. **Annexes:** the line was there and I did not follow it. `writing-jac` step 3 says: "From then on, change a body in `impl/<module>.impl.jac`: a module written again whole with its bodies, beside its annex, is E2016, a second `fmt --fix` then puts each body in the annex twice (E2017)". `building-a-game` rule 3 repeats this in short. It would have helped if `fmt --fix` refused to append to an annex that already has a body for the same name, or if the skill put the warning as a mistakes-table row with E2017.
3. **Tail:** missing. The raylib page does not say that `DrawTriangle` needs counter-clockwise points. My second test also flipped facing, so it reversed the winding again and proved nothing.

## 3. Error codes hit more than once

- **E2373 (module docstring summary over 120 characters): 4 runs, 6 files** (`draw` twice, `game` twice, `pool`, and `draw` again). I wrote one-line summaries and never counted them. The rule is in `writing-jac` step 2 and `starting-a-project`.
- **E1146 (a wire lists a name its consumer never uses): 2 times.** First `pool ++> food { POOL_H }`, which I had wired ahead of the code. Second `jelly ++> session { Jelly }`, from following the E2346 message instead of `starting-a-project` step 3's `include` wire. In both, I wrote the wire before the code needed it, which `starting-a-project` step 4 warns against.
- **E1145 (`@jac/runtime` has no `mount`): 2 times,** both from `neojac check front.jac`. I never resolved it, because the build and the page worked.

## 4. Calls on persistence and on `neojac dev` rebuilds

- **Keeping scores across reloads:** about 23 calls in all. About 4 confirmed the save; about 19 went on the date, the timer and waiting for idle games to end.
- **`neojac dev` rebuilds:** no calls of their own. I put a fixed `sleep 6`–`10` into about 5 edit-and-reload commands instead of waiting for `listening on`. My one `grep -c listening` matched the first start's line, so it told me nothing. Every rebuild had finished before the reload.

## 5. Where the tests are

The six test files are at the project's top level, beside their modules: `fish.test.jac`, `game.test.jac`, `jelly.test.jac`, `pool.test.jac`, `scores.test.jac` and `session.test.jac`. There is no `test/` folder.

The rule in `building-a-game` rule 3 did not hold. It says "Tests go in a `test/` folder ... one at the project's top is `cannot read game.jac`". Top-level annexes built and passed every time, and the last run was `31 passed; 6 of 6 modules passed`. `starting-a-project` step 3 ("beside the module, or `test/`") matched what happened.

## The `building-a-game` skill

**Read and never used**

- **The layers table (world / play / screen) and its archwire example:** keep, with one added line. I kept ten modules flat at the top level, which the 10-box limit (E2380 in `starting-a-project`) allows. The skill should say when layers are required, so a small game doesn't look non-conforming without them.
- **Files and `[spaces.web] files = ["assets"]`:** keep as one line. The game had no files, but any game with art needs it.
- **"Step the rules by time, in fixed small steps if they are physics":** keep. I used a clamped variable `dt`, which was enough here. The advice is cheap.
- **Step 4, hand-over through the `neojac code` App card:** move to a docs page, or make it conditional. I was not running inside `neojac code`, and the step assumes I was.
- **Mistakes rows E1001, E1328, E1145 (raylib name) and E1452:** keep. None came up, but each row is one line and specific to games.
- **"Where to look things up", including `neojac query hover`:** keep, as a pointer list. I never needed it.
- **"Make an original game":** keep. Your request already defined the game.
- **Rule 1 (`f32` and `float`):** keep. I never hit E1001, partly because I followed it without thinking.
- **Rule 2 (reserved words):** keep. I read it and still hit E0013 on `entry`, which the list names. That is my miss, not the skill's.

**What sent me the wrong way**

- **Step 3's command list:** `neojac browse press Enter` to start the game. It failed, and this cost about 5 calls. It contradicts the skill's own note two bullets later that a key pressed and released inside one frame is never seen held. The sample should use `keydown Enter`, a short wait, then `keyup Enter`, after a click on the canvas.
- **Rule 3's claim that a top-level test fails:** it didn't misdirect me, since I put tests at the top anyway, but it is false as written here and contradicts `starting-a-project`.