I've answered from what happened in this session only. Where something was my own mistake and not the docs', I've left it out.

## 1. Wrong (copied from a skill or doc, then failed)

- **`mount` in the "page of the project's own" example.**
  - **What happened:** I copied `front.jac` and its archwire (`space front: browser { entry front; }`, `app site { serve front, web; }`) from that example. It failed as written, because a browser space uses the React UI plugin by default, and `mount` exists only under the `dom` plugin. It worked once I added `[spaces.front.ui] plugin = "dom"` to `jac.toml`.
  - **Error:** `neojac check front.jac` → `error[E1145]: module '@jac/runtime' has no 'mount'`.
  - **Where:** `apps/hosts`, "A program in a page", the line `import from "@jac/runtime" { mount }`.
- **`neojac browse press Enter` in step 3 of the game skill.**
  - **What happened:** I used it as the skill shows it, and the game stayed on its title screen. Holding the key worked: `keydown Enter`, wait 0.3 s, `keyup Enter`.
  - **Where:** `building-a-game` step 3, the line `neojac browse press Enter`. The same skill's "Mistakes to expect" table explains why it fails, so the example contradicts its own table.

## 2. Missing (needed, and in nothing I opened)

- **Raylib draws `DrawTriangle` only with counter-clockwise points.** The fish's tail did not appear, which I saw in the step-1 screenshot. I swapped two points from my own knowledge of raylib. The parts of the `library/raylib` page I read don't say this.
- **In the browser, `date.today()` gives the UTC date, not the local one.** A saved score showed 2026-12-17 when the local date was 2026-12-18. I found it by comparing `date`, `date -u` and `neojac browse eval "new Date().toString()"`. I fixed it by having the page pass `TIDEPOOL_TODAY` through `canvas_host`'s `env`. It isn't in the part of `apps/hosts` I read, though the unread "Where the language differs by host" section may cover it.
- **`neojac check <file>` does not use the space's `ui` plugin from `jac.toml`.** After `plugin = "dom"` was set, `neojac check front.jac` still gave E1145, while `neojac check` with no path and `neojac build site` both passed. I switched to `neojac check` with no path.
- **Jac has no `pass` statement.** No page I opened says so. The checker told me: `error[E2225]: Jac has no 'pass' statement: leave the block empty, {}`.
- **The desktop build cannot open a window from a shell with no window server.** The binary printed `WARNING: SYSTEM: Failed to initialize platform` and exited. Nothing I opened covers that case; I didn't work around it, and reported the desktop window as unverified.

## 3. Examples each pattern was based on

- **Archwire (layers, wires, spaces, apps):**
  - The layers, the edge rules and the `desktop`/`web` spaces on one `main` come from the archwire in `building-a-game` step 1.
  - The `front` browser space and `app site { serve front, web; }` come from `apps/hosts`, "A program in a page".
- **Main loop and the `Pad` record:** `building-a-game` step 2, `main.jac`.
- **Module, impl annex and test annex layout:** `starting-a-project` steps 2–3 (the `Shelf` example).
- **Page and state (the browser page, and scores kept in `localStorage`):** the `front.jac` example in `apps/hosts`, "A program in a page" (`program_files`, `canvas_host`, the `pagehide` handler that keeps the scores).
- **Data storage:** plain objects and a `scores.txt` text file, not graph nodes or edges. The file code follows the `with open(path) as f` line in `language/context-managers` and the `try`/`except` example in `language/exceptions`. The date code follows the first example in `library/datetime`.
- **Drawing with raylib:** the first example in `library/raylib`.
- **Endpoints:** none.
- **AI calls:** none.

## 4. Unclear (could be read two ways, or I first read it wrongly)

- **`apps/hosts`, the `front.jac` example:** it reads as working with a browser space's default settings, and it never says it needs the `dom` plugin.
- **`reference/jac-toml`, the `spaces.<space>.ui` row:** it gives the type as "table" and the default as `plugin = "react"`. I first wrote `ui = "dom"` as a string. No error said the form was wrong, because E1145 came back either way.
- **`building-a-game` step 3 against its own "Mistakes to expect" table:** `browse press` is shown as the way to start the game, while the table says a quick press can be missed.
- **`writing-jac` step 4:** "`neojac check <main.jac>` checks that module…" reads as being the same as a project check. For a browser-space module it isn't (see section 2).
- **`building-a-game` rule 3 on test files:** I first read it as allowing any name inside `test/`. My `play/test/scratch.test.jac` failed with `neojac: cannot read play/scratch.jac`, because the file has to be named after its module.

## 5. Hard to find (first place looked → where it was found)

- **Where `mount` comes from:** first in the `apps/hosts` example. Found with `neojac docs search mount` in `apps/pages` (the `@jac/runtime` table, about line 269) and `apps/ui-bindings` (about line 84).
- **How to choose a space's UI plugin:** first `apps/ui-bindings` lines 1–58, which don't give the key. Found by grepping `reference/jac-toml`, line 499, `spaces.<space>.ui`.
- **How a raylib program runs in a page:** first `neojac docs apps/hosts | head -120`, which stops before the wasm section. Found with `neojac docs wasm`, lines 276–478.
- **Reading and setting `localStorage` from `browse`:** `building-a-game` lists only open, press, keydown, keyup, screenshot and close. Found in `neojac browse --help` (`storage local set`).

## 6. Partial reads

- **`writing-jac`, `testing-and-formatting`, `pages-and-components`:** one command printed all three, and the 29.7 KB output was cut to a 2 KB preview of `writing-jac`. I read `writing-jac` in full later. `testing-and-formatting` and `pages-and-components` I never saw at all.
- **`library/raylib`:** the first 150 lines, up to the start of "Without a window".
- **`apps/hosts`:** lines 1–200 and 276–478, plus a list of its headings.
  - Missed: lines 200–275, most of "What a wasm space takes from its page".
  - Missed: everything after line 478, including node, cpython, Desktop apps, and "Where the language differs by host".
- **`toolchain/projects`:** the first 80 lines.
- **`language/exceptions`:** the first 60 lines.
- **`language/context-managers`:** the first 40 lines.
- **`library/datetime`:** the first 40 lines.
- **`apps/pages`:** lines 250–290, plus a grep for import, mount and render.
- **`apps/components`:** the first 60 lines.
- **`apps/ui-bindings`:** lines 1–100.
- **`reference/jac-toml`:** grep hits only, for "document" and for "ui".
- **`E1145` entry:** the first 30 lines.
- **`neojac docs search mount`:** the first 30 lines.
- **`neojac dev --help`:** the first 20 lines.
- **`neojac browse --help`:** the first 40 lines.
- **Read in full:** `building-a-game` and `starting-a-project`.
