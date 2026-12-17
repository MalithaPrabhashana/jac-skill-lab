Your first six questions never got an answer: my last turn ended while I was still checking the transcript. So both sets are below. Everything comes from the build transcript, which had 183 tool calls.

## The first six questions

**1. Wrong** (a step from a skill that failed as written)
- **Wire rule.** `writing-jac` / `starting-a-project` ("Wire the modules") say `neojac check` prints the missing wire (E2346), "except for a type named only in a signature, which is E2018". In step 4, though, a type named only in a page's state got E2018 with no wire printed: `pages/impl/trip.impl.jac:9:21: error[E2018]: unknown type 'AccountLine'`, from `has lines: list[AccountLine] = [];`. It also caused follow-on errors: `error[E1001]: expected list[<error>], found list[AccountLine]`. So the exception covers more than signatures.
- **The E2016/E2017 sequence.** `writing-jac` step 3 says a module rewritten whole beside its annex is E2016, and that "a second `fmt --fix`" then gives E2017. I never saw E2016. The workflow the skills prescribe is `fmt --fix` before `check`, and one run of it after the rewrite gave ten E2017s (`impl/api.impl.jac:45:1: error[E2017]: 'me' has an impl already`, and nine more).

**2. Missing**
- **Data several accounts share.** The `apps/data` "Whose root" table says `root.shared` holds "public data, and what anonymous callers and scheduled functions work on". Nothing says where to keep data that several signed-in people share, such as a trip and its members. I put trips under `root.shared` and checked membership with `caller()` in every endpoint.
- **Which field takes the email at login.** `apps/server` ("The accounts plugin") says `login` "also takes" an email, but not in which field. I sent `{"username": "ana@example.com", ...}` to `/__jac/auth/login`, and it worked.
- **Calendar day and timestamps.** No page I opened covered them. I used `time.strftime("%Y-%m-%d")` for the reminder's day, `time.time_ns()` for expense order, and `random` for invite codes, all from what I know of Python. All three worked.

**3. Examples each pattern came from**
- **Data storage and links:**
  - `building-an-app` step 2 bullets: a node per kind of thing, an edge per relationship, `project +>:Holds:+> task`, and filters. These became `Member: Trip --> Person` and `Holds: Trip --> Expense`.
  - The `apps/data` example with `jobj(id)`, `isinstance` and `remove(n)` became `trip_of`, `expense_of` and `remove_expense`.
  - `root.shared` came from `building-an-app` step 5 (`count_notes`) and the `apps/data` table.
- **Endpoints:** `apps/server` "Who is calling", the `def:prot remove_post` example with `caller()` and `raise RemoteRejected(detail=...)`. I tested them with the call paths in `building-an-app` step 4.
- **Pages and state:**
  - `apps/pages` "Signing in", the example with `has` state, `async def`, `sign_in()` and `except RemoteRejected`.
  - `apps/pages` layout example (`Link`, `Outlet`).
  - `apps/ui-bindings` dom `Counter`.
  - The rules in `pages-and-components`.
- **AI calls:** none.
- **Archwire:**
  - `building-an-app` step 5's archwire, with an unplaced `model` module.
  - `apps/archwire` line 252, `app api { run api; serve site; }`.
  - Include wires from `starting-a-project` step 3 (`include store ++> main { reset }`) and `language/modules-wiring`.
- **Schedule:** the `heartbeat` example in `apps/stdjac-server`.

**4. Unclear**
- **"Public data" in `apps/data`.** The phrase could mean any caller may read it. I took it to mean only a storage location and wrote my own access checks.
- **`writing-jac` step 3 on bodies.** It says what goes wrong, and that "deleting `impl/` deletes the bodies", but not what to do. That line reads as a warning, yet deleting one module's annex before rewriting the module was the fix I used five times.

**5. Hard to find**
- **The accounts plugin's rules.** Two lookups failed:
  - `neojac docs accounts` gave `nothing is named 'accounts' (did you mean 'accounts.db'?)`.
  - `neojac docs auth.accounts` gave `nothing is named 'auth.accounts' (did you mean 'auth.contract'?)`, although `[auth.accounts]` is a jac.toml table.

  I found them with `neojac docs search email`, which pointed to `apps/server` line 471, under "The accounts plugin" (line 464).
- **`sign_out`.** `neojac docs sign_out` printed the top of the Pages page, not the entry. `docs search sign_out` then pointed to `apps/pages` line 261, with the full section at line 325.
- **The jac.toml key for a space's UI plugin.** I looked in `apps/ui-bindings` first, but my `head -150` cut it off right at "Choosing a space's plugins". I found `spaces.<space>.ui` in `reference/jac-toml` line 499. That one was my slice, not the docs.

**6. Partial reads**
- `apps/server`: lines 1–400 and 440–560, plus grep hits. I never saw lines 401–439, the page after line 560, or its "Scheduled functions" section.
- `apps/pages`: lines 1–200, a grep around "Signing in" (325–365), and greps around `@jac/runtime` (138–147, 244–284).
- `apps/stdjac-server` (via `docs schedule`): the first 120 lines.
- `apps/ui-bindings`: the first 150 lines.
- `apps/plugins`: the first 120 lines.
- `crossings`: the first 220 lines, plus a grep of "How a crossing fails" (410–422).
- `toolchain/projects`: the first 90 lines.
- `language/modules-wiring`: a grep of "include" (about lines 23–109).
- `reference/jac-toml`: headings and keys only, by grep.
- `apps/archwire`: grep hits for "serve" only.
- `toolchain/browse`: grep hits for "session", "select" and "check" only.
- `docs sign_out`: its first 5 lines.

Read whole: the skills `starting-a-project`, `building-an-app`, `writing-jac`, `testing-and-formatting`, `modelling-with-graphs`, `pages-and-components` and `designing-interfaces`, and the page `apps/data`.

## Follow-up questions

**1 and 2. The three costliest places**

**(a) Function bodies and impl annexes, steps 2–5: about 35 calls.**
- 5 calls deleted an annex before a rewrite.
- About 20 calls re-read files that `fmt --fix` had just rewritten, which I must do before editing them again.
- About 8 calls fixed E2017 duplicates.

I was writing modules with bodies inline and letting `fmt --fix` move them out, as `building-an-app` "Before you start" suggests ("The steps below write bodies inline… run `neojac fmt --fix .`"). What finally worked: delete a module's annex before writing the module whole, edit the annex to change a body, and remove duplicate impls by hand.

What would have saved the calls: `writing-jac` step 3 giving the procedure, not just the failure. That is: "to rewrite a module whole, delete `impl/<module>.impl.jac` first; to add a function, add its declaration and its impl to the annex; never give a body to a declaration whose impl exists."

**(b) Step 1, signing in through the browser: about 18 calls.** I was checking sign-in and sign-out through the page.
- My page called `sign_in()` only when it loaded, so the signed-out page was blank.
- `browse wait` for text I had guessed timed out twice ("waited 10 seconds for --text Sign in to continue").
- The fix needed a rebuild and restart.
- The username "bo" was refused by the plugin's rule.
- One stale ref gave "cannot act on @e1: it is not laid out".

What worked: a layout that checks `signed_in()` and shows a Sign in button otherwise, a username of at least 3 characters, and a fresh snapshot before every click.

What would have saved the calls: a layout example in `apps/pages` "Signing in" that checks `signed_in()` and shows a sign-in button. The only example there signs in from a handler. The username rule was on a page I had read, so that one was my slip.

**(c) Docs reading before step 1: 15 calls, 5 of them hunting the accounts plugin's rules** (username required, email login, `email_required`). What worked was `docs search email`.

What would have saved the calls: a word entry for `accounts` and `auth.accounts` that points to `apps/server#the-accounts-plugin`. It would also help if `building-an-app` "Where to look things up" named the plugin's rules. It lists `apps/server` only for "signing in".

A close fourth was driving the expense form in step 3: 10 calls, because each render changed the element refs and every action needed a new `snapshot -i`.

**3. Error codes hit more than once**
- **E2373** came up in two steps: in step 2 for `trips.jac` (182 characters) and `model.jac` (141), and in step 4 for `ledger.jac` (125), `expenses.jac` (132) and `pages/trip.jac` (170). The rule is in `writing-jac` step 2. Each time I wrote a new module, I put a full description in the first paragraph instead of a short summary.
- **E2017** came up in two steps:
  - Step 4: I rewrote `api.jac` whole, with bodies, while its annex still existed. That gave ten duplicates.
  - Step 5: I replaced the declaration of `pay` with a body, but its impl was already in the annex.
- E2018 ×2, E1001 ×2 and E1146 ×3 each came from a single check run with one cause, so they did not recur.

**4. Sign-in and keeping trips apart**
- **Sign-in** uses the standard `accounts` auth plugin, with `[auth] email_required = true`. Every endpoint is `def:prot`, and `caller()` gives the username.
- **Trips are not under each person's root.** They live under `root.shared`, because one trip belongs to several people. Each person is a `Person` node, each membership a `Member` edge from the trip to the person.
- **Every endpoint checks membership.** `trip_of` raises `RemoteRejected("no such trip is yours")`, and `trips_of` lists only the caller's trips. There is no table of my own.
- **Where I learned it:** `apps/server` ("The accounts plugin", "Who is calling"), `apps/data` ("Whose root"), `building-an-app` steps 2 and 5, and `apps/pages` "Signing in". Using `root.shared` plus my own checks for shared data was my own decision; no page covered that case.

**5. The daily reminder**
- `@schedule(interval=3600.0)` on `daily_reminders`, in `reminders.jac`. A server runs it as it starts and then every hour.
- It makes at most one `Reminder` per person, per trip, per day, keyed by `time.strftime("%Y-%m-%d")`. Running hourly rather than daily means a restart or a missed run still catches up the same day.
- The home page loads `my_reminders` and shows them until the person dismisses them.
- **Where I learned it:** the table row and `heartbeat` example in `apps/stdjac-server` ("the first time as it starts"), found via `neojac docs schedule`. That a scheduled function works on `root.shared` came from `apps/data`.
- I verified it by restarting the server, as described in my last report.

**6. How amounts are kept**
- Amounts are whole cents in an `int`.
- `parse_cents` reads text such as "12.50" into 1250 without going through a float. It refuses more than two decimals and anything that is not digits.
- `show_cents` formats the result back.
- Equal splits hand out the leftover cents one at a time, so the shares always add up to the total.
- **Why:** the spec demands exact-to-the-cent money, and floats can't hold cents exactly. This was my own choice; I didn't open `library/decimal` or any money guidance.

## The skill I started from: `building-an-app`

Parts I read and never used:

| Part | Recommendation | Why |
|---|---|---|
| Step 2's walker examples (`AddNote`, `MyNotes` with `can … with Root entry` and `report`) | Keep | I used only `def` endpoints, but walkers are a main pattern. |
| Step 5's command-line client (`client.jac`, `[apps.cli.remote]`, `RemoteError` in a native program) | Move to a docs page, keep the archwire | I used only its archwire and its unplaced `model` module, which were my template. |
| Step 6 (build and run both, `JAC_DEPLOY_KEY`) | Move to `apps/building` | Only for apps with two programs. |
| Step 7's streams paragraph | Move to `apps/server` | Not needed here. |
| Step 7's `threading.Lock` advice | Keep | I didn't follow it and should have. `new_code` checks then writes a unique invite code, and the reminder job checks then writes a reminder. Neither is guarded. |
| Step 8 (deploy, desktop installers, `webwindow`) | Move to `apps/building` / `installing` | Not part of building a served app. |
| "What a correct result looks like", client lines | Cut | They go if the client moves out. |
| Mistakes table rows E1212, E1182, E1211, E1210, E0013 | Keep | None came up, but the table is short and cheap. |
| "Never write `human_mode = true`" | Cut | `writing-jac` already says it. |
| "Before you start" reading list (`apps/index`, `graph spaces`) | No change | I never opened these, so I can't judge them. |

What sent me the wrong way: "The steps below write bodies inline to be short… run `neojac fmt --fix .` before `check`". I took that as the way to work: write bodies inline and let `fmt` move them. In a module whose annex already exists, that is exactly what produced the ten E2017s in step 4. It cost the most calls of anything in the build.