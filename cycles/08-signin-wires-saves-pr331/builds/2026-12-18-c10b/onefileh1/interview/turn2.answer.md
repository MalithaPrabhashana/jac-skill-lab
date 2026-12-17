I counted about 58 tool calls over the build. The counts below are approximate, taken from re-reading my transcript.

## 1–2. The three most expensive places

**A. Reading the app-side docs: about 11 calls.**
- **Trying to do:** I already knew the plugin side. I needed the app side: how `@limit` counts a caller, the HTTP steps for sending a file to `/__jac/files`, where an app keeps its data, and the `urllib`, `subprocess` and `json` APIs for the check program.
- **What happened:** I made a run of greps and line ranges over `apps/files`, `apps/server`, `apps/stdjac-server`, `apps/data`, `reference/jac-toml` and the library pages.
  - `neojac docs files` printed `apps/pages`, so I had to go on to `apps/files`.
  - `neojac docs limits` printed 3 lines; I never displayed them and went to `neojac docs search "@limit"` instead.
- **What worked:** the "/__jac/files" table in `apps/files`, "Limits: @limit" in `apps/server`, and "Where it is kept" in `apps/data`.
- **What would have saved calls:** a step in `writing-a-plugin` on testing a plugin through a served app, naming these three sections. The skill's "Before you start" lists only `neojac docs plugins`, the abstraction directory and `apps/ui-bindings`. It also needs `neojac docs files` and `neojac docs limits` to resolve to the pages about the abstractions, not to `apps/pages` and a 3-line disambiguation.

**B. Fixing E2373 in `shared_db`: about 8 calls.**
- **Trying to do:** shorten the module docstring's first paragraph.
- **What happened:** my fix command began with a stray `python3 -`, which waited for input until it was killed. The docstring rewrite in that command never ran. I spent two sleep-and-poll calls, a `ps` check and a timing run on this. I wrongly blamed it on a slow first run of neojac, and hit E2373 again.
- **What worked:** a plain rewrite of the file, without the stray command.
- **What was missing:** nothing in the docs. `writing-jac` step 2 already says "its first paragraph one sentence of 120 characters at most (E2373)". I didn't keep to it, and then made it worse with my own shell mistake.

**C. "Database is locked" when two instances start at once: about 6 calls.**
- **What happened:** the final two-instance run failed. I read the logs, added a test that opens the file from many threads at once (it passed without reproducing the race), added a retry around the open, re-ran the module's tests, then ran the two-instance check three times.
- **What worked:** retrying the whole open for up to 30 seconds whenever SQLite reports the file locked.
- **What was missing:** both `apps/plugins` and `apps/files` say several programs on one machine may share a file. Neither page, nor `library/sqlite3`, nor `sqlfile`, says that turning on WAL can fail when two processes open a new file at once. A line in `sqlfile` or under "What a plugin imports" would have prevented it.

## 3. Error codes hit more than once
- **E2373, twice.** The second time was because the fix command never ran (place B). It was not a new mistake in the docstring.
- **W2083, twice or more.** This was a warning, in the control runs (two-instance runs on a copy of the demo using neojac's standard plugins) and the settings checks. I copied the demo into my scratchpad, which is not a git repository. It was harmless, so I left it.

Everything else came up once: E0013 (`wait`), E2087 (my copy left out `impl/`), and E1052 (a misspelled key, on purpose).

## 4. Finding the contracts
It took about 3 calls:
- one to list `abstractions/limits` and print its `jac.toml` and `contract.jac`;
- one for the `files` contract and `jac.toml` plus `memory_limits`;
- one for `local_files`.

A fourth went to `sqlfile`.

`writing-a-plugin` sent me there, in "Before you start":

```
ls "$(neojac docs --path)/../abstractions/limits"   # contract.jac, jac.toml, and the plugin neojac ships
```

and: "**Read the contract and the shipped plugin before you write a line**". Step 1 also gave the versions directly: "1 for `limits` and most others, 2 for `files`". The `jac.toml` files confirmed them.

## 5. How each plugin class was tested
Each plugin has a test file beside its module: `limits.test.jac` and `files.test.jac`. Each test builds the class directly, as `SqliteLimits()`, `SqliteLimits(path=...)` or `SqliteFiles()`, then calls `open(TestHost())` and the methods. Two instances sharing one file are two objects opened on the same directory.

`TestHost` was copied from `writing-a-plugin` step 4: `obj TestHost(Host)`.
- `data_dir()` returns `os.environ["NEOJAC_TEST_DIR"]`.
- `upgraded()` does nothing.
- `secret()` returns `""`.

`shared_db` is tested by calling `open_shared` directly, with no host. Above the unit tests, the built demo ran as two processes in the two-instance check. A copy using neojac's standard plugins was the control, and it failed the shared-limit checks as it should.

I did not run step 4's suggested whole-program test: a small `consume_limit` program run under `JAC_LIMITS=...`.

## The skill I started from: `writing-a-plugin`

**Read but not used:**

| Part | Recommendation | Why |
|---|---|---|
| Step 5 (`ui`/`bundler` tables, the bundler's build script) | Move to `apps/ui-bindings`, leave a one-line pointer | It is a different kind of plugin, with no class |
| Step 3's paragraph on places (`kind = "place"`, `--place`) | Move to `apps/plugins` | That page already covers it; a first plugin doesn't need it |
| Bullets on abstraction settings, `AuthSettings`, `accountbook`, `AuthHost`/`JobsHost` | Move to `apps/plugins` | They matter only to `auth` and `jobs` plugins |
| The `Secret` bullet | Keep | Short, and common to many plugins |
| The bullet on classes in a `cpython` space | Keep | Short, and a trap you can't guess |
| Rows of the abstraction table besides `limits` and `files` | Keep | Cheap, and it is the index to each contract |
| Step 4's `consume_limit` program with `JAC_LIMITS=window_limits ./main` | Keep | It is a cheaper whole-program test than the HTTP app I built |
| Most rows of the mistakes table (E2214, E2242, E2230, E2227, E2215, E2216, E1281/E1282, E1050, E1053, E2218, E5158, E2018) | Keep | They are lookup material for when an error appears. E1052 matched what I saw |
| "What a correct result looks like" (`JAC_LIMITS=nope` …) | Keep | It is how you verify the plugin is wired in |

**What sent me the wrong way:** one thing, briefly. The skill says the shipped plugin "shows what each method does at its edges … which a plugin of yours must do the same way". I took `local_files`' open sequence as safe to copy: set the busy timeout, then switch to WAL. With two processes starting at once, that sequence gave me "database is locked" (place C). I did not test whether `local_files` itself hits the same race.
