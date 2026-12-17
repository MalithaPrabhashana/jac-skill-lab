## 1. The three biggest costs

**a) Downloading the v0.6.15 release binary: about 13 calls, and it never worked.**
- I was trying to get the 288 MB macOS file and check its sha256.
- The `gh release download` call hit the 10-minute limit. One curl resume failed with exit 92, an HTTP/2 PROTOCOL_ERROR. A second resume, over HTTP/1.1, was stopped when the session ended. About seven progress checks rode along on other commands.
- What finally worked was only a side check: fetching `neojac-0.6.15-commit.txt` showed that the installed binary is the release's commit. The download itself never finished.

**b) Archwire wires: about 5 extra calls.**
- Each time, I wrote the wire for a page or module before the code that used it.
- The errors were:
  - E1146 for `whoami` wired into `pages.index`. Fixing it took a Read, a Write and a recheck.
  - E1146 for `pay` wired into `pages.trip` before the page called it. I removed the name and added it back later.
  - E2346 for `ReminderView`, which needed a regex edit of `archwire.jac`.
- Each time, `neojac check` told me the exact wire to add or the name to drop, and following it worked.

**c) Naming a component prop `entry`: 3 extra calls.**
- The expense form took an `entry` prop, which gave E0013 twelve times.
- My first rename used `sed` with `\b`, which macOS sed doesn't support, so nothing changed. A Python rename to `item` worked.

A close fourth was zsh not splitting `$IDS` when I scripted test data, about 2 calls. I fixed it by writing `api.py`.

## 2. What would have saved them

- **a)** Nothing in the skills covers this; it is the network plus a large file. I never opened `neojac docs toolchain/update`, so I can't say whether it offers a better way to install a set version.
- **b)** The line was already there. starting-a-project step 4 says: "Write the code first, then the wire: `neojac check` prints the wire a new use needs (E2346…) and names a wired name no code uses any more (E1146). A name wired ahead of the code that spells it is E1146." I did the opposite.
- **c)** That line was already there too. writing-jac rule 8 lists `entry` as reserved. It's easy to miss in a long list. A one-line reminder in pages-and-components that props are names too, and that `entry` and `item`-like words such as `entry` clash, would likely have caught it.

## 3. Error codes hit more than once

Only **E1146**, in two separate incidents (`whoami`, then `pay`). Both times the cause was the same: I wired a name ahead of the code that spells it. E0013 showed up twelve times, but that was one incident with one cause. Every other code appeared once: E0005, E1452, E2346, and E1111/E1053, which were knock-on errors from the E1452.

## 4. Sign-in and keeping trips apart

- **Sign-in** uses the standard `accounts` auth plugin, configured only through `[auth] email_required` and an `[auth.accounts] username` rule. Each email maps to a reversible username, and people sign in with their email. The sign-in page draws its own form with `sign_in_asks` and `sign_in_with`. Every endpoint is `:prot`.
- **Keeping trips apart** does not use a root per person. Everything hangs off `root.shared`:
  - A `Person` node is keyed by `caller()`.
  - Membership is a `Member` edge from the trip to the person.
  - Every trip access goes through `trip_of`, which takes the id from the caller, uses `jobj` and `isinstance`, and checks membership. An outsider gets the same refusal as for a trip that doesn't exist.
  - I chose this because a trip belongs to several people at once, and a per-person root can't hold that. No page I read covers data shared by a subset of users, so this was my own design.
- **Where I learned the parts:**
  - The accounts plugin: apps/server "The accounts plugin".
  - `:prot`, `caller()` and `RemoteRejected`: apps/server "Who is calling".
  - `root.shared`, `jobj` and `jid`: apps/data "Whose root" and "Several instances on one store".

## 5. The daily reminder

- It is a schedule: `@schedule(interval=3600.0) def daily_reminders`. It runs when the server starts and then every hour.
- "Once a day" comes from each `Reminder` node keeping its `day`, so a member gets at most one reminder per trip per day. Restarts don't repeat it.
- Reminders hang off the `Person` through a `Told` edge. `home_of` returns the ones not dismissed.
- I learned `@schedule` from apps/server "Scheduled functions". That it needs no import came from `neojac docs schedule`. The hourly check keyed by day was my design, because the schedule only takes an interval.

## 6. How amounts are kept

- They are whole cents as `int`, everywhere: stored on nodes and edges, summed, split and settled. Text is converted only at the edges, by `parse_cents` and `show_cents`.
- The reason is that the brief requires exact cents and balances that add up to zero. Integers make that exact, and floats don't. writing-jac rule 13 says `int` is 64-bit.
- The pattern comes from the "Prices in cents" example in testing-and-formatting step 1.
- I didn't consider `decimal` and didn't open library/decimal.

## The skill I started from: building-an-app

I read it in the same call as writing-jac.

**Read but never used:**

| Part | What it covers | Recommendation | Why |
|---|---|---|---|
| Step 5 | A command-line program that calls the server: `model.jac`, `graph import` into `client`, `[apps.cli.remote]`, the untagged `count_notes` | Move to apps/crossings, with a one-line pointer | It's a whole second app shape that most server-plus-pages apps don't need |
| Step 6 | Building both apps with `JAC_DEPLOY_KEY` and running from `dist/` | Move to apps/building | It's tied to step 5 |
| Step 7, streams paragraph | Iterator endpoints | Move | apps/server "Streams" already covers it fully |
| The walker endpoints `AddNote` and `MyNotes`, and the `/__jac/spawn` calls | Walkers as endpoints | Keep | They're the main example, and the graph bullets I did use hang off it |
| Mistakes table rows E1212, E1182, E1211 | Errors I never hit | Keep | They're one line each and cheap |
| Step 8, deploy | Running the built app elsewhere | Keep | It's short, and every app eventually needs it |

**Did anything in it send me the wrong way?** No. One thing I didn't follow: the bullet "Nodes picked by their fields are a filter, not a loop or a comprehension with an `if`". `entry_of` and `member_by_id` loop and compare `jid(...)`, because an id isn't a field a filter can name. The skill doesn't say what to do when a node is picked by its id. I also renamed a local to `wanted` because the filter example `name == self.tag` doesn't say how a bare name with the same name as the field resolves. That was caution, not a wrong turn.
