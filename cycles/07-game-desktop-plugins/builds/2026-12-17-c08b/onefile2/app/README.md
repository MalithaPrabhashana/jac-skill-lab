# Shared SQLite plugins for neojac: `shared_limits` and `shared_files`

When an app runs as several processes on one machine (several instances behind a proxy),
neojac's standard `memory_limits` counts each caller's uses in each process's memory, so a caller
gets around a rate limit by reaching another instance. The standard `local_files` keeps bytes in
a folder, which instances that don't share a folder don't see. These two plugins keep both in
**one SQLite file that every instance on the machine opens**.

Written for neojac 0.6.15 (`limits` interface 1, `files` interface 2), all in Jac.

| Directory | What it is |
|---|---|
| `sqlshare/` | A library, not a plugin: opens the shared SQLite file, makes each plugin's tables, and runs transactions that are safe across processes and threads |
| `shared_limits/` | A `limits` plugin: uses counted in the shared file |
| `shared_files/` | A `files` plugin: each file's bytes in the shared file, a piece per row as it arrives |
| `demo/` | A small HTTP app that picks both plugins, and `two_instances`, the check that two instances share them |

## Picking the plugins in an app

An app declares each plugin in its `jac.toml`'s `[packages]` and names it under its abstraction.
Its modules import neither: they say `@limit`, `consume_limit`, `File` and `@accepts`, as for
any plugin.

```toml
[packages]
shared_limits = { path = "../shared_limits" }   # or { git = "<repo>", rev = "<tag>" }
shared_files = { path = "../shared_files" }

[limits]
plugin = "shared_limits"

[files]
plugin = "shared_files"
```

`plugin = ...` makes it the one the program starts with. Omit it and list the plugin with a
table only (`[limits.shared_limits]`) to build it in beside the standard one, then pick it where
the program runs with `JAC_LIMITS=shared_limits` / `JAC_FILES=shared_files`. A place's
`jac.toml` can provide them as well (`[provides]` `limits = "shared_limits"`), for
`neojac build --place`. The plugins declare `sqlshare` themselves: the app doesn't declare it.

## Settings

Each setting goes in the plugin's table of the app's `jac.toml`, and `JAC_<ABSTRACTION>_<SETTING>`
overrides it where the program runs (`JAC_LIMITS_PATH`, `JAC_FILES_PIECE_BYTES`). Each has a
default, so the tables may be left out.

### `[limits.shared_limits]`

| Setting | Type | Default | What it does |
|---|---|---|---|
| `path` | `str` | `""`: `sqlshare.db` in the app's data directory | The SQLite file the counts are kept in. Every instance that should share counts must open the same file |
| `busy_ms` | `int` | `30000` | How long a count waits for another process or thread that holds the file before it raises `sqlite3.OperationalError` |
| `sweep_every` | `int` | `1024` | Every so many counts in a process, uses whose window has passed are deleted for every scope and caller, not only the one counted. At least 1 |

### `[files.shared_files]`

| Setting | Type | Default | What it does |
|---|---|---|---|
| `path` | `str` | `""`: `sqlshare.db` in the app's data directory | The SQLite file the files are kept in. The same default as `shared_limits`, so both share one file unless set apart |
| `busy_ms` | `int` | `30000` | As for `shared_limits` |
| `piece_bytes` | `int` | `1048576` (1 MiB) | The plugin's `piece()`: how many bytes each piece of an upload is, and so each row of the file's bytes. From 1 to 16 MiB (the transport's limit) |

A value that is not of the setting's type stops the program as it starts. A value out of range
raises a `ValueError` that names it when the plugin is opened. neojac opens an app's `files`
plugin as the program starts, so the program stops there
(`ValueError: shared_files: piece_bytes is from 1 to 16777216, not 0`). It opens `limits` at the
first limited call, so each such call fails, and the server prints the reason
(`request /__jac/call/api/svc/hello failed: shared_limits: busy_ms is at least 0 and sweep_every at least 1`).

### Pointing several instances at one file

Instances of one build share the app's data directory unless `JAC_<APP>_DATA` sets each its own,
so by default they already open the same `sqlshare.db`. Where instances have data directories of
their own, give both plugins the same absolute `path`, in `jac.toml` or where the program runs:

```sh
JAC_API_DATA=/srv/api/a JAC_LIMITS_PATH=/srv/shared/sqlshare.db JAC_FILES_PATH=/srv/shared/sqlshare.db ./api
```

The file is for the processes of **one machine**: SQLite's locking is not reliable on a network
file system, so don't put it on one to share between machines.

## How it works

**`sqlshare`.** Each plugin is a *part* of the file: tables of its own, and a layout version
recorded in a `sqlshare_parts` table. The first opener makes a part's tables, in a transaction,
so instances starting together make them once. A part written by another layout is refused with
`DataError` as the program starts. neojac's `sqlfile` marks a whole file with one version, which
cannot describe two plugins in one file, so it isn't used. The file is in WAL mode: readers never
wait for a writer.

- `write(work)` runs `work(db)` in `BEGIN IMMEDIATE`, so a read-then-write (count, then insert)
  is atomic across processes. `read(work)` runs it in a read transaction.
- **SQLite's own busy timeout is 0, and `sqlshare` does the waiting.** A neojac thread keeps the
  runtime's lock inside a foreign call (`neojac docs library/threading`, "How threads take
  turns"), so a thread
  waiting in SQLite's busy handler would stop every thread of the program, the one that holds the
  file among them, for the whole timeout. In a server whose limits and files plugins hold two
  connections to one file, that means a 30-second stall. A busy transaction is instead rolled
  back and run again after a `time.sleep` (which gives the lock up), with backoff, until
  `busy_ms` passes.
- Within a process, each plugin's connection is used under a lock of its own. Statements go
  through `rows_of`, `first_of` and `run`, which read every row and close the statement.

**`shared_limits`** counts as `memory_limits` does: a sliding window of use times per scope and
caller (`sl_uses`). One transaction deletes the caller's uses older than the window, counts the
rest, and either records the use (returns 0) or returns the wait,
`int(seconds - (now - oldest use)) + 1`. Three calls with a limit of 2 in 60 seconds give
`[0, 0, 60]`, as under `memory_limits`.

**`shared_files`** keeps a row per file in `sf_files` (type, size, when begun, whether whole)
and its bytes in `sf_pieces`, a row per piece keyed by `(id, offset)`, written in one transaction
with the new size as each piece arrives, so no file is held whole. `read` takes the pieces that
overlap the range asked for. At the edges it does what `local_files` does: `begin` of a kept id
is `ValueError`; `append` to an unknown or finished file is `LookupError`; a piece at any offset
but the file's size, or an empty one, writes nothing and answers the size, so a piece sent twice
is written once. **A file begun and not finished** is listed by `every()` with `whole = False`,
`stat` says so, and `read` refuses it (`LookupError`), so the app's `GET /__jac/files/<id>` answers
404 for it. `drop` deletes a file's row and its pieces, and neojac's own `sweep()` calls it for
files nothing holds.

## Tests

Each package has its own tests, which `neojac test` runs in its directory:

```sh
cd sqlshare && neojac test        # 14 tests
cd shared_limits && neojac test   # 14 tests
cd shared_files && neojac test    # 18 tests
```

Besides each method's behaviour and settings, each package tests sharing: two plugin objects on
one file, threads with connections of their own, and **separate processes**. A process test
starts several new processes of its own test runner, each running one "worker" test that does
nothing unless an environment variable gives it a file; for example five processes counting at
once are allowed exactly the limit, 23 uses in all. One `sqlshare` test holds the write lock in
one thread for 0.3 s and requires another thread's write to get through just after (it waits the
whole `busy_ms` if SQLite's busy handler does the waiting).

## The demo app and the two-instance check

`demo/svc.jac` is the app `api`: `hello`, limited by `@limit(3, per=60.0)`; `upload(doc: File)`;
and `download(doc: File)`, which reads the file's bytes. `GET /__jac/files/<id>` serves them too.
Its `jac.toml` picks `shared_limits` and `shared_files` and gives every setting (a 64 KiB piece,
so uploads arrive in several). It imports neither plugin.

```sh
cd demo
neojac run two_instances
```

`two_instances` builds `api` (or takes the executable as its argument) and starts it twice, on
ports 10001 and 10002, **each with a data directory of its own**, and gives both one
`sqlshare.db` by `JAC_LIMITS_PATH` and `JAC_FILES_PATH`. Over HTTP it checks that:

- `hello`, called on A, B, A, B, A, answers 200, 200, 200, 429, 429: the instances count together;
- a file begun on A, whose 64 KiB pieces go to A and B by turns and which is finished on B, is
  taken by A's `upload` and served whole by both, and B's `download` reads it;
- a file begun on B and not finished is served by neither (404), and A's `download` refuses it;
- neither instance kept files in its own data directory.

It stops both instances by their process ids and exits 0 when every check holds:

```text
hello, called on A B A B A -> [200, 200, 200, 429, 429]
...
every check passed: the two instances share their limits and their files
```

The app lists neojac's standard plugins beside the shared ones (`[limits.memory_limits]`,
`[files.local_files]`), so the same check shows what goes wrong without them:

```sh
JAC_LIMITS=memory_limits JAC_FILES=local_files neojac run two_instances
```

```text
hello, called on A B A B A -> [200, 200, 200, 200, 200]
FAIL  the 4th and 5th calls are refused by whichever instance gets them: [200, 200, 200, 200, 200]
FAIL  the check ran to its end: RuntimeError: done: 404 b'{"ok": false, "kind": "failed", "detail": "no such file"}'
```
