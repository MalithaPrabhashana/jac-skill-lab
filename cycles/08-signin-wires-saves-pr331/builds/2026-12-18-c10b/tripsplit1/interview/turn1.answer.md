Every answer below comes from what happened in this session. One thing first: **the v0.6.15 release download never finished.** The last resume attempt was stopped when the session ended, the partial file is about 69 of 288 MB, and its checksum was never checked. The app was built with the installed `neojac`, which reports 0.6.15 and commit `62e4844c7e6d`, the commit the release names.

## 1. Wrong
None. Everything that failed was my own mistake, and in each case the docs described the rule correctly:
- **E0013:** I named a prop `entry`. writing-jac rule 8 lists `entry` as reserved.
- **E1146:** I wired `whoami` into `pages.index` after that page had stopped using it.
- **E1452:** I bound the local `mine` to two types.

## 2. Missing
- **Signing up with an email alone.** The `accounts` plugin needs a username, and apps/server ("The accounts plugin") says a username "never holds `@`… nor the name of an account". Nothing I opened said how to make an account from an email only.
  - What I did: I turned each email into a reversible username (`account_for` / `email_of` in `ledger.jac`), allowed it with `[auth.accounts] username`, and signed people in by email, which `login` accepts.
- **Deleting every edge of one type out of a node, with no target node.** language/edges only shows `a del ->:Wrote:-> b`. I did not open language/connecting.
  - What I did: looped over `[edge e ->:PaidBy:->]` and ran `del` on each edge.
- **Whether `root.shared` and `jid`/`jobj` work inside `neojac test`.** Nothing I opened said so.
  - What I did: wrote the tests against them and they passed.
- **Making every page require a signed-in person.** apps/pages lists `signed_in_as`, but gives no pattern for guarding all routes.
  - What I did: in the layout's entry effect, I call `signed_in_as()` and then `window.location.replace("/signin")`.
- **Some `neojac browse` commands.** `select`, `eval`, `reload` and `screenshot --full` are not in the pages-and-components step 7 list.
  - What I did: guessed them, and they worked. `dialog` I found by grep (see 5).

## 3. Examples
- **Data storage and links:**
  - Nodes and edges, including edges with fields (`Member` with `joined`, `Owes` with `cents`): building-an-app step 2 (Note/Tag/Tagged and its bullets) and language/edges ("Declaring an edge", Author/Wrote).
  - `root.shared`: apps/data "Whose root".
  - `jobj` + `isinstance` + `remove`: apps/data, the `note_ids`/`read`/`drop` example.
  - The lock: apps/server "Calls at once" (`sell`).
- **Endpoints:**
  - `def:prot` plus `caller()` plus `RemoteRejected`: apps/server "Who is calling" (`remove_post`).
  - Calling with a bearer token: building-an-app step 4.
  - `@schedule`: apps/server "Scheduled functions" (`heartbeat`).
- **Pages and state:**
  - Page state, effects and forms: pages-and-components step 5 (`has`, `async can with entry`, `onSubmit` with `preventDefault`, `onInput`).
  - Sign-in page: apps/pages "A page's own sign-in" (`sign_in_asks`, `sign_in_with`).
  - Layout: apps/pages "The layout". Entry: apps/pages "The entry".
  - Effects with a dependency list (`[stamp]`): apps/components "Effects".
  - Component props: apps/components "Props".
  - dom rules (one `return` expression, `class`, `for`): apps/ui-bindings "dom".
- **AI calls:** none in this app.
- **Archwire:**
  - Spaces and app: pages-and-components step 1 (`space api` / `space site`, `app … { run api; serve site; }`, `pages.* | ui.*`).
  - Wire forms, including `p ++> [a { x }, b { y }]`: starting-a-project step 4.
- **jac.toml:** `[spaces.site.ui] plugin = "dom"` and `[spaces.site.document]` come from apps/pages "A space with no bundler". `[auth.accounts]` comes from apps/server's settings table.
- **Tests:** test blocks and catching an expected exception come from testing-and-formatting step 1. The test annex comes from starting-a-project step 3.

## 4. Unclear
- language/edges: "`a del ->:Wrote:-> b` removes the `Wrote` edges from `a` to `b`". I read it as allowing the target to be left out, wrote `e del ->:PaidBy:->;`, and got E0005 `unexpected ';'`.
- building-an-app step 2: "`[here --> [?:Tag, name == self.tag]]`". It doesn't say how a bare name on the right side resolves when the field has the same name. I avoided it by renaming my local `account` to `wanted` in `person_of`, so I never learned which reading is right.

## 5. Hard to find
- **Whether `@schedule` needs an import.**
  - First place looked: apps/server "Scheduled functions", whose example shows no import and doesn't say why.
  - Found in: the page `neojac docs schedule` printed, line 6: "...of a function are built in: a program says them without importing them".
- **Answering a `confirm` dialog in `neojac browse`.**
  - First place looked: pages-and-components step 7's command list.
  - Found in: toolchain/browse "Tabs, frames and dialogs" (lines 180–197).

## 6. Partial reads
- **apps/server** (saved to a file):
  - Read: lines 93–562 (Endpoints through "The accounts plugin") and 905–1062 (Scheduled functions, Jobs, origins, limits, environment variables).
  - Seen only as a ~2 KB preview: lines 1–92.
  - Never read: lines 563–904 (GitHub/Google sign-in, mail, `@limit`, `@restspec`).
- **apps/ui-bindings:** read lines 1–205. Never read: a project's own ui plugin, bundlers, "What is rejected".
- **apps/components-forms:** saved to a file and never read at all.
- **testing-and-formatting skill** (`head -120`): seen up to the start of step 4 (the W3002 example). The rest of step 4, "correct result" and "mistakes" were not seen.
- **language/edges** (`head -150`): seen up to the beginning of "What is rejected".
- **language/root** (`head -80`): seen "What root is" and the start of "A native program: nothing persists".
- **designing-interfaces skill** (`head -90`): the output ended at "Report what you exercised…", so it may have been whole, but I can't confirm that.
- **reference/jac-toml:** only grep hits for `test]`, `directories` and `[fmt]`, with 3 lines of context, first 40 lines of output.
- **`neojac docs schedule`:** only lines matching `import` or `@schedule`.
- **toolchain/browse:** only lines matching `dialog` or `confirm`.
