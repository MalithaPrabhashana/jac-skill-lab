Answers drawn only from what happened in this session.

## 1. Wrong (copied from a skill or docs page, then failed)

None. Every error I hit came from my own code, not from copied text.

## 2. Missing (needed, not in anything I opened)

- **Signing up with an email and no username.** The accounts plugin needs a username, and `apps/server` ("The accounts plugin") says a username "never holds `@` or `:`". Nothing I read said how to make an email-only account. What I did: stored each email as the username with `@` turned into `~`, and widened `[auth.accounts] username` to accept that.
- **Getting the signed-in caller's email.** `caller()` (`apps/server`, "Who is calling") gives the username. Nothing I read gives the email the account was registered with. What I did: turned the `~` back into `@`.
- **Data that several accounts share, with access by membership.** `apps/data` ("Whose root") offers each caller's `root`, `root.shared` and `allroots()`, but no pattern for data shared by a group of accounts. What I did: one `Registry` node under `root.shared`, with a membership check (`member_trip`) on every endpoint.
- **Running something once a day.** `@schedule(interval=...)` (`apps/server`, "Scheduled functions") only takes an interval. Nothing covers a time of day, or how to avoid running twice after a restart. What I did: `interval=3600.0`, plus a `reminded_day` field on the membership edge.
- **Narrowing `jobj`'s `any` result inside a conditional expression.** This is not covered. It caused E1178 (`edges lead from nodes, found any`) and E1097 in `delete_payment`. What I did: a separate `if not isinstance(...) { raise }`, then a typed local `pay: Payment = found;`.
- **`neojac browse select`.** I used it without reading its docs. It worked.

## 3. Examples each pattern was based on

- **Data storage and links:**
  - `building-an-app` step 2: the bullets "A node type per kind", "An edge type per relationship", "A link … is an edge, not an id", and the filter form `[?:T, f == v]`, from the `Note`/`Tag` example.
  - `apps/data`: the `jobj`/`remove` example and the "Whose root" table.
  - `start/primer`: the `Person`/`Knows` example, for `[edge a ->:E:->]`.
  - `language/edges`, "An edge's ends": `[e -->][0]`.
- **Endpoints:**
  - `building-an-app` step 2, for `def:prot`.
  - `apps/server`, "Who is calling": the `remove_post` example, for `RemoteRejected` and `caller()`.
  - `apps/server`, "Calls at once": the `sell` example with `threading.Lock`.
  - `apps/server`, "Scheduled functions": the `heartbeat` example.
- **Pages and state:**
  - `pages-and-components` step 5: the page example.
  - `apps/components-forms`, "Handlers that await": the `submit`/`finish` example.
  - `apps/pages`, "A page's own sign-in": the `sign_in_asks`/`sign_in_with` example, and its layout example.
  - `apps/ui-bindings`, "dom": HTML attribute names.
  - `apps/pages`, "A space with no bundler": the `[spaces.site.document]` and `ui.plugin = "dom"` toml.
- **AI calls:** none; the app makes no model calls.
- **Archwire:**
  - `starting-a-project` step 4: the wire rules and the form `core ++> [main { now }, view { Tick }]`.
  - `pages-and-components` step 1, and the "smallest project" in `apps/index`.
  - `building-an-app` step 5: types shared by both sides go in a module no space holds. That is why `model` and `money` are not in a space.
- **Tests:** `testing-and-formatting` step 1.

## 4. Unclear

- **`apps/data`, the `jobj` section: "Test what it gives with `isinstance` before using it as a `Note`."** I first read this as covering `[found <-:Records:<-] if isinstance(found, Payment) else []`. It doesn't: that gave E1178. Narrowing worked in an `if … or …` test (`member_trip`) but not in a conditional expression.
- **`apps/data`, "Whose root": `root.shared` is "public data, and what anonymous callers and scheduled functions work on".** This can be read as anonymous-only. Using it from `:prot` endpoints for data signed-in members share did work.

## 5. Hard to find

- **How `@schedule` is imported.** First looked: `apps/server`, "Scheduled functions", which shows no import. Found: `apps/stdjac-server`, "What a program imports" ("`schedule` … are built in").
- **That the accounts plugin's `login` also takes an email, and that usernames can't hold `@`.** First looked: `building-an-app` step 4, which only shows registering with a username. Found: `apps/server`, "The accounts plugin".
- **How to read an edge's ends.** First looked: `start/primer`. Found: `language/edges`, "An edge's ends".

## 6. Partial reads

- **`apps/server`**: output was cut off and saved to a file. I saw a 2KB preview, the heading list, lines 93–652 (Endpoints to the start of Limits) and lines 909–948 (Scheduled functions, the start of Jobs). Not seen: the shortest-server section, most of Limits, `@restspec`, the rest of Jobs, Pages of other origins, and Environment variables.
- **`apps/ui-bindings`**: lines 15–200 plus the heading list. My first `sed /^## dom/` printed nothing. Not seen: its own-plugin section, Bundlers, "What is rejected".
- **`apps/components-forms`**: `head -150`.
- **`apps/components`**: `head -400`, then lines 400–520. That probably covers the whole page.
- **`apps/index`**: `head -200`. Its output reached the closing table, so probably the whole page.
- **`apps/stdjac-server`**: a grep for email/account/caller/headings, then lines 28–60.
- **`crossings`**: a grep around "access tag", then lines 258–275.
- **`reference/jac-toml`**: lines 574–604 ("A space's document" and `[apps.<app>]`).
- **`apps/browser-js`**: only the grep hits for `location`, `localStorage`, `setTimeout` and `window.`.
- **`toolchain/projects`**: lines 1–80.
- **`modelling-with-graphs` skill**: first 5 lines only.
- **`testing-and-formatting` skill**: `head -150`, which cut it at "Where to look things up".
- **`language/edges`**: a grep for source/target, then lines 70–100.
- **`language/nodes`**: first 20 lines (via `neojac docs jid`).
- **`language/edge-references`**: grep context around lines 106–230.
- **`language/connecting`**: only the grep hits for `del`.
- **`browse` docs**: only the grep hits for `dialog` and `confirm`.

Read in full: `start/primer`, `apps/data`, `apps/pages`, and the skills `building-an-app`, `writing-jac`, `starting-a-project` and `pages-and-components`.
