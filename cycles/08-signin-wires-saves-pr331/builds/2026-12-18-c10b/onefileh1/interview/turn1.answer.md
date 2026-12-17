Answers come only from what happened in this session. Two corrections to my earlier reports come first, because they change how two events read.

**Corrections**
- **The stall was my mistake.** I said the stall when checking `shared_db` was a slow first run of `neojac`. It wasn't. That command started with a stray `python3 - 2>/dev/null`, which sat waiting for input until it was killed. That is also why the docstring rewrite in the same command never landed. Nothing in neojac or its docs was involved.
- **The blank "exit" lines were my script.** In the final runs I read the exit status with bash's `PIPESTATUS`, which zsh doesn't have. The tests themselves printed "N passed".

**1. Wrong (copied, then failed)**
- **How the shared file is opened.** I copied the open sequence from the shipped `local_files` plugin's `open` (`abstractions/files/local_files/impl/files.impl.jac`): `pragma busy_timeout = 30000`, then `pragma journal_mode = wal`. The two-instance run then failed. Two processes opened a new file at the same moment, and one stopped with `OperationalError: database is locked`, raised at `pragma journal_mode = wal` in `shared_db/impl/__init__.impl.jac`. Log: `instance-10010.log`. I did not test whether `local_files` has the same race itself.

**2. Missing (needed, not in anything opened)**
- **Switching to WAL can fail when two processes start at once.** Neither `library/sqlite3` nor `apps/plugins` says this. Both say several programs on one machine can share the file. Instead, I wrapped the whole open in a loop that retries on "locked" for up to 30 seconds.
- **`tempfile.mkdtemp`.** `neojac docs library/tempfile` returned nothing my grep matched. Going by the docs index, `tempfile` is covered on `library/files`, which I never opened. I used `mkdtemp` from what I already knew of Python, and it worked.

**3. Examples each pattern was based on**
- **Plugin class, `jac.toml`, settings field, test host:**
  - `writing-a-plugin` steps 1, 2 and 4: the `WindowLimits` example and its `TestHost`.
  - The shipped plugins `abstractions/limits/memory_limits/` and `abstractions/files/local_files/`, for method behaviour: the `known()` helper, a piece at the wrong offset returning the current size, `read` refusing a file that isn't whole, and `every` reading under the lock and then yielding.
- **Storage in the shared helper:** `libraries/sqlfile/impl/__init__.impl.jac` (`open_db`): `connect(..., check_same_thread=False)`, `begin immediate` around creating the tables, and making the folder.
- **Data in the app:** `node Upload { has name: str, doc: File; }` hung off `root.shared`. Based on:
  - `apps/files`, the `node Photo` / `add_photo` example.
  - `building-an-app` step 5, `count_notes`, for using `root.shared` in an endpoint a caller doesn't sign in for.
- **Endpoints:**
  - `@limit(3, per=60.0)`: `apps/server`, "Limits: @limit", the example `@limit(5, per=900.0) def:pub post`.
  - `@accepts(...)`: `apps/files`, "What an endpoint accepts".
  - Calling endpoints with curl: `building-an-app` step 4.
  - The upload requests: the table in `apps/files`, "The app's /__jac/files".
- **Archwire:**
  - Plugins' `graph layers { limits; }`: `writing-a-plugin` step 1 and `memory_limits/archwire.jac`.
  - Demo app: `building-an-app` step 1.
  - Check program's `space checker: native { entry two_instances; }`: `starting-a-project` step 4.
- **HTTP client in the check:** `library/urllib`, the example with `Request`, `urlopen` and `except urllib.error.HTTPError`.
- **Pages and state:** none.
- **AI calls:** none.

**4. Unclear**
- **"May keep together."** `apps/plugins`' table of standard plugins says `sqlite` is "a SQLite file, which the programs of one machine may keep together". `apps/files`, "Where files are kept", says "Several programs on one machine may share it." I read these as saying the shipped open sequence is also safe when programs start at the same moment. The other reading is "safe once open", and the race in item 1 shows that is the only one I can stand behind.
- **Which plugins a built program holds.** In `apps/plugins`, "Binding a plugin" and "Picking a plugin where the program runs" say a program holds the plugins its project lists plus the one its place provides. I couldn't tell whether a project with `[limits] plugin = "sqlite_limits"` still holds `memory_limits` for `JAC_LIMITS` to pick. I didn't test it, and I took that claim out of the README.

**5. Hard to find**
- **How `@limit` counts callers.** First place looked: `neojac docs limits`, which printed 3 lines that I never displayed. Found through `neojac docs search "@limit"`, in `apps/server` ("Limits: @limit") and `apps/stdjac-server`.
- **What a `File` is to an app.** First place looked: `neojac docs files`, which printed `apps/pages`. Found in `neojac docs apps/files`, which the note at the top of that output names.

**6. Partial reads**
- **`writing-a-plugin` skill:** shown in three pieces: a 2 KB preview, then lines 40–250 and 250–420 of the saved copy. The rows of the table of abstractions between the end of the preview and line 40 (store, auth, transport) were not seen.
- **`apps/plugins` (701 lines):** lines 1–560 seen. Not seen: lines 561–701, including "A plugin picked as a space is built" and "A project's own abstraction".
- **`neojac docs files` (`apps/pages`, 623 lines):** the first 170 non-blank lines only.
- **`neojac docs limits`:** counted, never printed.
- **`apps/files` (322 lines):** about the first 260 non-blank lines, through "What goes wrong". Probably the whole page, but not confirmed.
- **`building-an-app` skill:** first 220 non-blank lines. The output stopped at the heading "Where to look things up"; its table was not seen.
- **`library/sqlite3`:** first 80 non-blank lines, ending inside "What is not there yet".
- **`apps/stdjac-server`:** only lines matching "limit", with 2 lines before and 12 after, first 120 lines of that output.
- **`apps/server`:** a list of lines containing "limit", then lines 637–700 (Limits) and 1020–1040 (what the server reads).
- **`apps/data`:** "Where it is kept" (lines 224–260), plus lines matching `JAC_.*_DATA`, "data directory" and `--fresh`.
- **`reference/jac-toml`:** only lines matching limit, files, `[apps` or data.
- **`toolchain/packages`:** only lines matching path or library.
- **`library/urllib`:** lines matching `urlopen` and `Request`, lines 120–150, and lines matching `HTTPError` or import.
- **`library/subprocess`:** lines matching `Popen` or `run`, and kill or finally.
- **`library/json`:** 5 lines matching `dumps` or `loads`.
- **`library/tempfile`:** nothing seen.
- **`neojac docs search` output for `consume_limit` and `@limit`:** first 40 lines.

These were read whole: `writing-jac`, `starting-a-project`, `testing-and-formatting`, and every abstraction, plugin and `sqlfile` source file listed in item 3.
