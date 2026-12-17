## 1–2. The three places that cost the most tool calls

**1. Downloading the v0.6.15 binary: about 11 calls, never finished.**
- **What I was trying to do:** fetch `neojac-0.6.15-macos-aarch64.gz` with `gh release download`, then with resumable `curl`. That meant one 600 s timeout, progress checks with `ls`/`ps`, killing stuck downloads, restarting, and a final `ls`.
- **What finally worked:** nothing did; only 7.8 MB of 288 MB arrived. I fell back to the installed `~/.local/bin/neojac`. Its `--version` shows commit `62e4844c7e6d`, which matches the release's `neojac-0.6.15-commit.txt`.
- **What would have helped:** this was GitHub's download speed, not the skills. I never opened `start/install`, so I can't say whether it covers checking an installed binary against a release. The version-plus-commit check worked well.

**2. Keeping `archwire.jac` wires in step with the code: about 12 calls, across steps 2–5.**
- **What happened:**
  - Step 2: `check api.jac` and `check --space site` gave E2018 and W2001, so I rewrote the `graph import` block with a Python script.
  - Step 3: E2346 for `add_expense`, `edit_expense` and `delete_expense`, then a `grep` and a `sed` to fix it.
  - Step 4: E1146 for `record_payment`/`delete_payment`, because I wired them before `api` used them.
  - Step 5: E2018 for `ReminderView`, then two `sed` calls to view the file, a Python edit, and E1146 again, for `ReminderView`, `send_reminders`, `my_reminders` and `dismiss`.
- **What finally worked:** writing the code first, then adding exactly the wire each error asked for.
- **What would have saved the calls:** `starting-a-project` step 4 already says it: "Write the code first, then the wire … A name wired ahead of the code that spells it is E1146." I read that line and didn't follow it.
- **What was missing:** the same bullet says `check` "prints the wire a new use needs (E2346, E2018 for a type)". The E2018 I got said only `unknown type 'TripSummary'` and named no wire. Only E2346 printed the wire to add.

**3. Driving the browser to verify forms: roughly 20 browse calls; the extra ones were about 6.**
- **What happened:**
  - In step 2, `browse open` landed on `/signin` and `wait --text "Invite code"` timed out. My last action in step 1 had left the browser signed out.
  - `fill 'input[aria-label="ana\x27s share"]'` matched nothing because of my own quoting. Taking a `snapshot -i` and using the ref `@e15` worked.
  - The "Record" button opened a `confirm()` that blocked the page. I grepped the browse docs, then `browse dialog accept` worked.
- **What would have saved the calls:** the browse command list in `pages-and-components` step 7 doesn't mention dialogs. I found `dialog accept` in the `browse` docs ("Tabs, frames and dialogs"). The rest was my own mistakes; the skill's advice to act on snapshot refs is what got me past the selector.

## 3. Error codes hit more than once

- **E2018 (unknown type), twice.** In step 2, `TripSummary` and `TripView` were used in `api.jac` and the pages before `model ++>` wired them. In step 5, `ReminderView` was used in `trips.jac` before it was wired. It happened again for the same reason both times: I added a new shared type to `model.jac` without adding its wire in the same edit.
- **E1146 (wired but never used), twice.** In step 4 (`record_payment`, `delete_payment`) and step 5 (`ReminderView`, `send_reminders`, `my_reminders`, `dismiss`). Both times I wired ahead of the code, against the skill's advice. I didn't change my order of work after the first time.

## 4. Sign-in and keeping each person's trips apart

- **Sign-in:** the standard `accounts` auth plugin, set in `jac.toml` with `[auth] email_required = true` and a widened `[auth.accounts] username`. Every endpoint is `def:prot` and reads `caller()`. The sign-in page uses `sign_in_asks`/`sign_in_with`.
- **Keeping trips apart:** not by each person's own `root`, because trips are shared between people. There is one `Registry` node under `root.shared`, with a `Member` edge from each `Person` to each trip they're in. Every read and change goes through `member_trip`/`found_expense`, which refuse non-members.
- **Where I learned it:**
  - `apps/server`: "Who is calling" (`caller()`, `RemoteRejected`) and "The accounts plugin".
  - `apps/data`: "Whose root" (`root.shared`) and `jobj`.
  - `apps/pages`: "A page's own sign-in".
  - The membership check was my own design.

## 5. The daily reminder

- **How:** `@schedule(interval=3600.0) def daily_reminders` in `api.jac`. It runs hourly and once at start. For each trip, each member owing over 20.00 gets a reminder at most once per calendar day, recorded in a `reminded_day` field on their `Member` edge. Reminders are `Reminder` nodes, and the home page lists them until they are dismissed.
- **Where I learned it:**
  - `apps/server`, "Scheduled functions": interval, runs at start, `root.shared` only.
  - `apps/stdjac-server`, "What a program imports": `schedule` is built in.
  - The "once a day" logic was mine, because `@schedule` only takes an interval.

## 6. How amounts are kept

- **Integer cents everywhere.** `parse_cents` reads text and `fmt_cents` writes it. `split_equal` gives the leftover cents to the earliest members, and `settle` works on int balances.
- **Why:** the brief requires exact cents and balances that add up to zero. Integer arithmetic guarantees both; floats wouldn't.
- **Where it came from:** my own choice. I didn't consult `library/decimal`. The pattern matches `testing-and-formatting` step 1's `cents()`/`label()` example.

## The skill I started from (`building-an-app`)

**Parts I read and never used:**

| Part | What it covers | Recommendation and why |
|---|---|---|
| Step 5 | A program that calls the server: `client.jac`, `graph import` into a cli space, `RemoteError`, the deployment key, `[apps.cli.remote]` | Move to `crossings`, leaving a one-line pointer. It's a different kind of app, and it's the longest part of the skill. |
| Step 6 | Building and running both apps with `JAC_DEPLOY_KEY` | Move with step 5; it only matters for that arrangement. |
| Step 7, streams paragraph | `Iterator[...]` endpoints | Cut from the skill. `apps/server` "Streams" covers it fully. |
| Step 8 | Deploy env vars | Keep. It's short, and `JAC_<APP>_LISTEN` was the variable I used on every run. |
| Mistakes table | E1212, E1182, E1211 rows | Keep. One row each is cheap, and E1182 is likely in any app with pages. |
| Step 2 | `AddNote`/`MyNotes` walker example | Keep. I used functions, not walkers, but its graph-modelling bullets are what I built the data model from. |

**Parts I did use:**
- The step 7 rule "a field added without a default makes the next start refuse the kept data". I gave `made`, `reminded_day` and the new `TripView` lists defaults, and the server restarted on its kept data each time.
- The step 5 sentence that the deployment-key caller "reads `root.shared`, not `root`", which pointed me at `root.shared` for shared data.

**Anything in the skill that sent me the wrong way:** none in this session. The E2018 message that named no wire, the only mismatch I hit, came from `starting-a-project`, not this skill.
