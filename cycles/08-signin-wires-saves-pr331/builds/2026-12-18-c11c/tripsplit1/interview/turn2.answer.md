## 1. The three places that cost the most tool calls

**A. Wiring and placing modules in `archwire.jac`: about 12 calls.** I was trying to add each new module, type or function and get `neojac check` to pass.
- **Step 1:** E2098 on `site`, `pages.index`, `pages.layout` and `ui.auth`, because I wrote the archwire before those files existed. One extra run. Then E2346 (`AuthForm` not wired) and E1278 (`lambda { load(); }`): one fix call.
- **Step 2:** the same E2098 on `pages.trip` and `ui.home`. One extra run.
- **Step 3:** E2201 (`money` placed nowhere) and the move past ten modules: I read `neojac docs layer` and rewrote the archwire with layers, 2 calls. Then W2001 because `ledger` used `money`'s names unwired, 1 call. Then E2018 `unknown type 'Expense'`: a grep, a sed and a fix, 3 calls.
- **Step 5:** E1146 on `ReminderView`, `my_reminders` and `dismiss_reminder`, plus E2018 on `ReminderView`: one call to inspect, one to fix.
- **What worked:** writing the module before its wire, and adding each type a signature names to the wire from the module that declares it.

**B. Finding how to set up the browser space and sign-in: about 9 calls, before any code.**
- `apps/server`: the output was saved to a file, so 1 call for its headings, 2 reads and 1 more read for `@schedule`.
- `apps/pages` sliced to "Signing in": 1 call.
- `apps/ui-bindings` with `sed '/^## dom/...'` printed nothing, because the heading is `### dom`: 1 call wasted, then 1 for headings plus a docs search.
- 1 call to read `apps/ui-bindings` 58–200 and `apps/pages` "A space with no bundler", and 1 for the `jac.toml` document keys.
- **What worked:** `[spaces.web.ui] plugin = "dom"` plus `[spaces.web.document]`; `sign_in_asks` / `sign_in_with` from `apps/pages`; and the account's field names, which I got from `curl /__jac/auth/` on the running server.

**C. Driving pages with `neojac browse`: about 6 calls.**
- `click 'text=Create trip'` gave an invalid-selector error, so I took a snapshot: 2 calls.
- `browse find` doesn't exist: 1 call.
- `fill 'input.exact >> nth=0'` did nothing, so I took another snapshot: 1 call.
- Answering the confirm dialog: `neojac help browse` and a retry, 2 calls.
- **What worked:** `snapshot -i` and then refs (`@e12`), plain CSS selectors, and `browse dialog accept`.

W3040 came close behind, at about 5 calls across three occurrences.

## 2. What would have saved those calls

- **A.** Mostly the lines were already there and I didn't follow them.
  - The `starting-a-project` skill, step 4: "Write the code first, then the wire", and "Up to ten modules may stand at the top; more need layers (E2380)".
  - `neojac docs layer`: "add each new module to that line when you write its file, since a name with no module is E2098".
  - The E2018 case is in the skill too: "a type named only in a signature, which is E2018 `unknown type` with no wire: add the declaring module's wire for it".
  - What would have saved calls: E2018 printing the wire to add, as E2346 does.
- **B.** The `pages-and-components` skill names `[spaces.<space>.ui] plugin = "dom"`, but it sends you to `apps/index` for the setup, and that page is about React and Vite.
  - A complete `jac.toml` block for a `dom` space in the skill (ui plus document) would have saved about 3 calls.
  - The accounts plugin's field names and action names (`username`, `email`, `password`; `login`, `register`) belong next to the `sign_in_with` example in `apps/pages`. I had to get them from the running server.
  - How an endpoint reads the caller's email is missing everywhere I looked.
- **C.** The `pages-and-components` skill's step 7 command list has no `dialog`, `eval` or `screenshot --full`. It says "a ref from the snapshot, or a CSS selector", but adding "no `text=` or `nth=` selectors" would have stopped my Playwright habits.

## 3. Error codes hit more than once

| Code | Times | Why it came back |
|---|---|---|
| W3040 | 3 (`user == user`, `code == code`, `day == day`) | I kept naming a parameter or local after the field I was filtering on. No skill mentions this rule, so I only learned it one error at a time. |
| E2098 | 2 (step 1, step 2) | I wrote the archwire listing new modules in the same command as `check`, before writing their files. |
| E2018 | 2 (`Expense`, `ReminderView`) | I added a declaration naming a new type but only added the type to other wires, not to the one into `trips`. |
| W2001 | 2 | The first was `ledger` using `money`'s names before they were wired. The second was a `sed` rename that missed `day=day`, because `fmt` had already split that call over several lines. |

## 4. Sign-in and keeping each person's trips apart

- **Accounts:** the standard `accounts` auth plugin, with `:prot` endpoints and `caller()`. I didn't use a root per person.
- **Storage:** everything hangs off `root.shared`. A `Person` node is found by the `caller()` username. Membership is a `Member` edge from the person to the trip.
- **Access check:** every trip endpoint goes through `trip_for`. It checks the node really is a `Trip` (`jobj` plus `isinstance`) and that it is among the caller's `[p ->:Member:->]`. Otherwise it raises `RemoteRejected`.
- **Why not a root per person:** a trip must be shared by several accounts, and each caller's `root` is their own.
- **Where I learned it:**
  - `apps/data`, "Whose root" table: `root`, `root.shared`, and the `jobj`/`isinstance` example.
  - `apps/server`, "Who is calling": `caller()`, and `RemoteRejected` in `remove_post`.
  - `apps/server`, "The accounts plugin": the `username` regex setting, which I used for the ` at ` workaround.
  - `apps/pages`, "A page's own sign-in": `sign_in_with`.

## 5. The daily reminder

- **How it runs:** `@schedule(interval=3600.0)` on `remind_daily` in `trips.jac`. It runs as the server starts and then every hour.
- **Once a day:** each `Reminder` node carries a `day` string, and `remind_debtors` skips a member who already has one for that trip and day. A new day's reminder marks the previous undismissed one dismissed.
- **Showing it:** the home page reads the reminders when it loads; it doesn't do the check itself.
- **Where I learned it:** `apps/server`, "Scheduled functions: @schedule". That section's heartbeat example and the rule "runs for no caller: `root` raises there, and `root.shared` ... are what it has" told me to keep the data on `root.shared`.

## 6. How amounts are kept

- **As `int` cents, everywhere:** in the graph (`Expense.amount`, `Owes.cents`, `Payment.amount`), in the views, and in the settle-up maths.
- **Reading input:** `cents_of` reads typed text digit by digit, never through a float. It sits in `model` so the browser preview and the server rule use the same code.
- **Why:** the requirement was exact to the cent, 10.00 split as 3.34 / 3.33 / 3.33, with balances adding to exactly zero. Integer cents make the split (`total // n`, with the leftover cents to the first members) and the zero-sum exact.
- **Where it came from:** my own choice. I didn't open any docs page for it; the `decimal` library page exists but I never looked at it.

## The skill I started from: `starting-a-project`

**Read but never used:**

| Part | Recommendation | Why |
|---|---|---|
| `create` refusing when git has no name or email (step 1) | Keep | Not hit here, but it's a hard stop with a clear fix, and it's short. |
| "A directory that holds source already is refused" (step 1) | Keep | One line, and it prevents a dead end. |
| `include` wire for names only tests use (step 3) | Keep | Short; it's the answer to an E1146 in tests. |
| `neojac build shelf -o shelf --release` (step 4) | Move to docs | The `building-an-app` skill and `apps/building` cover building. |
| E2381 and E2379 rows in the layers table | Move to docs | Rare; `neojac docs layer` already has them. |
| Step 5, `.gitignore` | Cut to one line | `create` writes the file. |
| "Mistakes to expect" rows for W2083, `git: command not found`, `create: ... holds source files`, E2373, E2377, W3050, W3051 | Keep E2377 and W3050/W3051; move the git rows to `toolchain/git` | I hit none of them. E2377 and W3050/W3051 shaped how I wrote files from the start. The git rows matter only for projects written by hand. |
| "Where to look things up" table | Keep | Cheap, though I didn't use it. |

**What sent me the wrong way, even briefly:**
- Nothing in it was wrong.
- **Briefly misled:** "What a correct result looks like" checks with `neojac check main.jac`. A server app has no main module: I deleted the `main.jac` that `create` wrote, and the skill doesn't say what to do with it. The check that worked, `neojac check --space <space>`, came from the `pages-and-components` skill.
- **Missing that cost calls:** it never names W3040, which cost about 5 calls.