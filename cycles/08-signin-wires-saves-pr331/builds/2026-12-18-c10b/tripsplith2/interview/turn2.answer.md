## 1. The three places that cost the most tool calls

**A. The server build crash in step 5 (about 11 calls).**
- **What I was doing:** adding the reminders. `neojac check` and `neojac test` passed, but `neojac run tripsplit` failed with `RuntimeError: what is known of trips.__jac_endpoint_my_trips is read where it is not held`.
- **The calls:** read the log, then narrowed it down in a scratch copy of the project. I rebuilt the copy with the whole project, without the `@schedule` decorator (twice, because I botched the first attempt), without the test-only `include` wire, without the page's reminder calls, and with `reminders` merged into `trips` (twice, botched once). Then I applied the merge to the real project, checked, tested and restarted.
- **What worked:** moving the reminder endpoints into `trips.jac`, so the page calls endpoints from one server module only.

**B. The edit form showing the last member's amount in every field (about 9 calls).**
- **What I was doing:** testing Edit in the browser. Taxi was saved as Bea 6.00 and Cy 3.00, but the edit form filled both fields with 3.00.
- **The calls:** two snapshots, compared with `trip_detail` over curl, tried Edit on Dinner, grepped the build for `start_edit`, read the compiled `trip.mjs` twice, grepped and read the impl file, then rewrote the page.
- **What worked:** a helper function per row (`share_box(u)`, `exact_field(u)`) that takes the username as a parameter.

**C. Wires and impl files churning in steps 1–3 (about 12 check runs).**
- **Step 1:** a broken `sed`; then `rm -rf impl` deleted the bodies (E2087), so I rewrote four files.
- **Step 2:** I rewrote `pages/index.jac` whole, which left a second `impl page` (E2017). I had to inspect the impl file and cut the old body out.
- **Across steps 1–3:** a run of E1146, E2346 and E2018 wire errors.
- **What worked:** writing the code first and then adding the wire that `check` printed.

## 2. What would have saved those calls

- **A (build crash):** nothing I read covers it. Nothing says whether a browser page may call endpoints from two native modules of one space. `check` accepts it and only the build crashes. A check-time error, or one line in `pages-and-components` or `apps/archwire`, would have saved the narrowing-down. The `writing-jac` order (check, then build or run) would at least have caught it before I restarted the server, if I had run `neojac build` before every restart.
- **B (shared loop variable):** missing. The "dom" section of `apps/ui-bindings`, or `pages-and-components` step 5, needs a line saying that a value read inside a JSX comprehension is shared by every row, so each row needs its own function or component.
- **C (wire and impl churn):** the lines were there and I didn't follow them.
  - `starting-a-project` step 4: "Write the code first, then the wire … A name wired ahead of the code that spells it is E1146."
  - `writing-jac` step 3: "From then on, change a body in `impl/<module>.impl.jac`: a module written again whole … is E2016, a second `fmt --fix` then puts each body in the annex twice (E2017), and deleting `impl/` deletes the bodies."

## 3. Error codes hit more than once

- **E1146 (five rounds):**
  - `who` and `shown_as` in step 2.
  - `TripView` wired into `pages.trip`.
  - `settle`, `cents_text`, the expense endpoints and `record_payment` in steps 3–4.
  - `NoticeRow`, `Member`, `record`, `my_reminders` and `dismiss_reminder` in step 5.

  **Why it came back:** each time, I wrote the archwire before the code that used the names.
- **E2373 (three times):** `pages/index.jac` (122 characters), `money.jac` (121) and `pages/trip.jac` (135). **Why it came back:** I wrote long module docstrings without counting them against the 120-character limit.

Every other code (E0030, E2087, E2017, E2201, E2346, E2018, E1145, E1098) came up in one round only.

## 4. Sign-in and keeping each person's trips apart

- **Sign-in:** the built-in `accounts` auth plugin, through `/__jac/auth/register` and `/__jac/auth/login`. My page calls it with `sign_in_asks()` and `sign_in_with()`. Every endpoint is `def:prot`.
- **Trips are not in each person's own `root`.** They are shared between people, so every `Trip` hangs off `root.shared`. Each trip has `Member` nodes that hold a username, linked by `Has` edges.
- **Keeping trips apart:** a check in code. `trip_for(caller(), id)` raises `RemoteRejected` unless the caller is an active member. `my_trips` keeps only the trips where the caller is a member.
- **Where I learned it:**
  - `building-an-app`: `:prot` and `/__jac/auth/register`.
  - `apps/data`: the "Whose root" table, for `root` versus `root.shared`.
  - `apps/server`: "Who is calling", for `caller()` and `RemoteRejected`, and "The accounts plugin", for login accepting an email.
  - `apps/pages`: "A page's own sign-in", for `sign_in_with`.

## 5. The daily reminder

- **How it runs:** `@schedule(interval=86400.0) def daily_reminders` calls `refresh_reminders()`. It runs when the server starts and then every 24 hours.
- **What it does:** keeps `Reminder` nodes under `root.shared`, one per person and trip while they owe more than 20.00. It updates the amount and removes the reminder once the debt is 20.00 or less. The home page reads them through `my_reminders`.
- **Where I learned it:** `building-an-app` points to `apps/server` for `@schedule`, and the `heartbeat` example in its "Scheduled functions" section has the details. That section also says it "runs … the first time as the server starts" and that "`root` raises there", which is why everything is in `root.shared`.

## 6. How amounts are kept

- **Form:** whole cents as an `int`, everywhere: expense amounts, the cents on `Share` edges, balances and transfers. The page sends amounts as text such as `"12.50"`, and `parse_cents` turns that into an int, refusing more than two decimals.
- **Why:** the spec asks for exactness to the cent and balances that sum to exactly zero. Integer arithmetic has no rounding error. An equal split hands the leftover cents out one by one, so the shares always add up to the total.
- **Where it came from:** `parse_cents` and `cents_text` follow the `cents()` and `label()` example in `testing-and-formatting`.

## The skill I started from: `building-an-app`

**Parts I read and didn't use:**

| Part | Recommendation | Why |
|---|---|---|
| Step 5–6: the command-line client app and its wiring (`client.jac`, `[apps.cli.remote]`, `count_notes` with the deploy key, building both apps with `JAC_DEPLOY_KEY`) | Move to `apps/crossings` | It's a second kind of program; a web app doesn't need it. I did use one idea from step 5: types shared by both sides go in a module no space holds (`model.jac`). Keep that sentence. |
| Walker endpoints (`AddNote`, `MyNotes`, the `/__jac/spawn/...` URLs) | Keep, shorter | I used only functions, but it's the core of the endpoint model. |
| Step 7: `threading.Lock`, streams, `commit()` | Keep | I didn't use them, but I should have: `join_trip` and `record` read and then write shared nodes. |
| Step 7: data that no longer fits and `--fresh` | Keep | Didn't come up, because I gave the new field a default. It's a likely trap. |
| Step 8: deploy and environment variables | Keep as a short pointer | I used only `JAC_<APP>_LISTEN`. |
| Mistakes table rows E1212 and E1211 | Keep | Short. |

**Where the skill sent me the wrong way:**
- **Space and app share a name.** Its example names both the space and the app `api`, so the endpoint URL's `<space>` is ambiguous. I used the app's name (`/__jac/call/tripsplit/account/who`) and got `no such endpoint`.
- **The E1182 row.** It says "Add the wire the message gives and annotate: `s: Summary = f()`". Together with `starting-a-project`'s line on crossing calls, that led me to wire `TripView` into `pages.trip` before any error asked for it. The page held the value as `any`, so the result was `E1146`.
- **Step 2's notes.** Its examples all hang a caller's data off `here` or `root`, which suggests one root per person. Shared trips needed `root.shared`, which I got from the `apps/data` table instead. That one cost no errors, only a detour.
