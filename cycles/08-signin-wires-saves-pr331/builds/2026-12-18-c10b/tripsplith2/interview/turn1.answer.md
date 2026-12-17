Everything below comes from this session only.

## 1. Wrong (copied, then failed)

- **List rows in JSX under `dom`.**
  - **What happened:** I wrote list rows as a comprehension inside JSX, as the skill shows. On the trip page, each member row had live values: `value={amounts.get(m.username, "")}` and `checked={m.username in shared}`. Every row's amount field showed the last member's value. Editing "Taxi" (Bea 6.00, Cy 3.00) filled both fields with 3.00. Rows of plain text rendered correctly.
  - **Where it showed:** `neojac browse snapshot -i` printed `textbox "bea@example.com": 3.00`. The compiled `.jac/build/.../site-dist/pages/trip.mjs` declares the loop variables once for the whole component (`m`, `x = {v: undefined}`), so every row reads the same one.
  - **Source:** `pages-and-components` step 5, `<ul>{[<li key={i}>{i}</li> for i in items]}</ul>`. `apps/ui-bindings` ("dom") says an attribute "is kept current only when its own code reads state", which is what these rows did.
  - **Fix:** a helper function per row that takes the username as a parameter (`share_box(u)`, `exact_field(u)`).

## 2. Missing (needed, not in anything opened)

- **Sign-out did not reset the page.** `sign_out()` followed by `navigate("/")` left the page showing "Signed in as bea@example.com". Nothing I opened says whether `navigate` re-runs a page's `can with entry`. I used `window.location.reload()` instead.
- **Accounts made from an email alone.** The `accounts` plugin needs a username, and a username may not contain `@` (`apps/server`, "The accounts plugin"). Nothing I opened shows how to sign up with only an email and a password. I derived the username from the email (`ana@example.com` becomes `ana_at_example.com`). I then wrote my own form with `sign_in_asks` and `sign_in_with`.
- **Reactive values in JSX loops under `dom`.** Nothing says these share one loop variable (see item 1). I found it by reading the compiled `.mjs`.
- **A page calling endpoints from two server modules.**
  - **What happened:** `pages.index` called functions from `trips` and from `reminders`. `neojac check` and `neojac test` passed. `neojac run tripsplit` / `neojac build` failed with `RuntimeError: what is known of trips.__jac_endpoint_my_trips is read where it is not held`. Nothing I opened says whether that setup is allowed.
  - **What I did:** I narrowed it down in a scratch copy of the project, then merged `reminders` into `trips`.
- **The 401 in the browser console.** A signed-out page logs `Failed to load resource ... 401 (/__jac/auth/me)`. Nothing I opened says whether that is expected. I left it alone.

## 3. Examples each pattern was based on

- **Data storage and links:**
  - Node, edge and filter shapes come from the `modelling-with-graphs` program (`Team`, `Person`, `edge Member: Team --> Person { has since }`, `[root --> [?:Team, name == called]]`).
  - The `Share` edge holding cents follows `building-an-app` step 2: "a record whose only job is to join two nodes, with data of its own … is an edge with fields".
  - `root.shared`, `jobj`, `remove` and `jid` come from the `apps/data` examples (`note_ids`, `read`, `drop`).
- **Endpoints:**
  - `def:prot` / `def:pub` follow `building-an-app` step 2 (`greet`, `walker:prot MyNotes`).
  - The membership check (`trip_for`, `RemoteRejected`, `caller()`) follows `remove_post` in `apps/server`, "Who is calling".
  - `@schedule(interval=...)` follows the `heartbeat` example in `apps/server`, "Scheduled functions".
- **Pages and state:**
  - `has`, `async can with entry`, `onSubmit` with `e.preventDefault()` and `onInput` follow `pages-and-components` step 5. The layout with `<Outlet />` follows its `pages/layout.jac` example.
  - `try`/`except RemoteError` follows the "Signing in" example in `apps/pages`.
  - `sign_in_with(action, given)` and `[a for a in asks.actions if a.name == ...][0]` come from the table in `apps/pages`, "A page's own sign-in".
- **AI calls:** none.
- **Archwire:**
  - `pages-and-components` step 1 (`space site: browser { entry web; pages.*; }`, `app ... { run api; serve site; }`).
  - `starting-a-project` step 4 for wires, and step 3 for the test-only `include` wire.
- **Tests:** `testing-and-formatting` step 1, and the test block in `modelling-with-graphs` that builds a small graph and asserts on it.

## 4. Unclear (or first read the wrong way)

- **Space or app in the endpoint URL.** In the `building-an-app` example, the space and the app are both called `api`. I used the app's name, `/__jac/call/tripsplit/account/who`, and got `"no such endpoint"`. It needed the space, `/api/account/who`.
- **Where `jid` comes from.** `apps/data` says "Every node and edge has an id, `jid(x)` … These functions, from `stdjac`, work with ids:". I read that as `jid` coming from `stdjac`. `import from stdjac { RemoteRejected, jid }` in `trips.test.jac` then failed with `E1145 module 'stdjac' has no 'jid'`.
- **The `;` after imports.** `writing-jac` rule 12 shows `import os;` with a `;` and `import from os.path { join, basename }` without one. I wrote `import from stdjac { ... };` and got `E0030 unexpected ';' at module level`.
- **Wiring a type returned from another space.** `starting-a-project` step 4 says such a type is wired when "the call crosses to another space, as a page's call of a server function does (E1182)". I wired `TripView` into `pages.trip` and got `E1146 ... never uses it`, because the page held the value as `any`. The text does not say the wire is needed only when the consumer actually writes the type's name.

## 5. Hard to find

- **Calling `window` from a page:** not in `pages-and-components`. Found in `apps/browser-js` (grep: "`window`, `document`").
- **Choosing a `<select>` option, and taking a screenshot:** neither is in the `pages-and-components` browse list. Found in `toolchain/browse` by grep (`select <element> <option>`, `neojac browse screenshot page.png`).
- **`[spaces.<space>.document]` (`title`, `lang`):** `pages-and-components` names only `[spaces.<space>.ui]`. Found in `reference/jac-toml`.
- **Why every row showed the same amount:** in no docs page. Found in the compiled `.jac/build/<hash>/tripsplit/site-dist/pages/trip.mjs`.

## 6. Partial reads

- **`building-an-app`:** the output was cut to a 2 KB preview (its top, up to step 1's archwire). I then printed from line 40 onward with `tail -n +40`. The lines between the end of the preview and line 40 may not have been seen.
- **`apps/server`:** I printed its first 14,000 bytes, then the next 16,000, ending inside "Signing in through GitHub". From the rest I saw only grep hits: `@schedule` at lines 909–937 and a few `Scheduled functions` lines. Never seen: GitHub and Google sign-in, `@restspec`, `@limit`, most of `@job`, and mail.
- **`apps/pages`:** only `grep -A30 "signing in"`, about lines 261–291 and 325–430 (the `@jac/runtime` names, calling the server, signing in, a page's own sign-in).
- **`apps/ui-bindings`:** only grep windows, lines 85–117 (dom) and 279–311.
- **`reference/jac-toml`:** only lines matching `spaces|ui]|[auth|schedule|[apps`.
- **`toolchain/projects`:** the first 80 lines.
- **`apps/browser-js`:** only lines matching `window|location|reload`.
- **`toolchain/browse`:** only lines matching `select|check` and `screenshot|pdf|image`.
- **Read whole:** `writing-jac`, `starting-a-project`, `pages-and-components`, `modelling-with-graphs`, `testing-and-formatting`, `apps/data`.
- **Never opened:** `start/primer`, which `writing-jac` says to read once per session.
