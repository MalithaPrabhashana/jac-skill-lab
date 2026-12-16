# Shared SQLite plugins for neojac

Two neojac plugins that store what an app's instances must share in one SQLite file. Every
process of the app on the machine opens that file:

| Package | Kind | Fills | What it keeps in the file |
|---|---|---|---|
| [`shared_limits`](shared_limits) | plugin | `limits` (`@limit`, `consume_limit`) | One row for each use of a limit within its window |
| [`shared_files`](shared_files) | plugin | `files` (`File`, `@accepts`) | Each file's record, and its bytes, one row per piece |
| [`shared_sqlite`](shared_sqlite) | library | nothing | Opens the file, creates the tables, runs transactions |
| [`demo`](demo) | app | | A test app that picks both plugins, and a check that runs two copies of it at once |

neojac's standard `memory_limits` keeps its counts in each process's memory. If an app runs as
several instances behind a proxy, a caller who is refused by one instance can call another.
`local_files` keeps bytes in the app's data directory, so instances that do not share that
directory do not see each other's uploads. Both plugins here store their data in one file
instead.

Written for neojac 0.6.15. The `limits` interface is version 1 and the `files` interface is
version 2.

## Picking the plugins in an app

An app declares each plugin by its path in `[packages]` and names it under its abstraction. No
module imports either plugin. `@limit`, `consume_limit` and `File` use whichever plugin
`jac.toml` picks.

```toml
[packages]
shared_limits = { path = "../shared_limits" }
shared_files = { path = "../shared_files" }

[limits]
plugin = "shared_limits"        # the plugin the program starts with

[limits.shared_limits]          # its settings; every one has a default
path = "shared.db"

[files]
plugin = "shared_files"

[files.shared_files]
path = "shared.db"
piece_bytes = 1048576
```

- The app does not need to declare `shared_sqlite`. Each plugin declares it in its own
  `jac.toml`.
- `[<abstraction>] plugin` sets the plugin the program starts with. A table such as
  `[limits.memory_limits]` adds another plugin to the program, and `JAC_LIMITS=memory_limits`
  picks it when the program starts. `demo/jac.toml` does this, so one built program can run on
  either plugin.
- A plugin's table needs only the settings you change. With no table, every setting takes its
  default.
- Where the program runs, `JAC_<ABSTRACTION>_<SETTING>` overrides a setting from `jac.toml`, for
  example `JAC_LIMITS_PATH=/var/lib/shop/shared.db` or `JAC_FILES_PIECE_BYTES=4194304`.
- A key in a plugin's table that is not one of its settings fails the build with E1052. A value
  of the wrong type fails with E1053.

## Settings

Both plugins default to the same file, so an app that sets nothing keeps its limits and its
files together in one `shared.db`.

### `shared_limits`

| Setting | Type | Default | What it does |
|---|---|---|---|
| `path` | str | `"shared.db"` | The SQLite file. A relative path is taken from the app's data directory (`.jac/data/<app>`, or `JAC_<APP>_DATA`). An absolute path is used as it is. Instances count together when they open the same file. |
| `busy_seconds` | float | `10.0` | The longest a use waits for another process to finish writing to the file. After that, the call fails. |
| `sweep_every` | int | `1000` | After this many uses in one process, the plugin deletes every row whose window has passed, for all scopes and callers. A caller's own expired rows are always deleted when that caller's next use is counted. |

A use is counted the way `memory_limits` counts one: it is allowed while the caller has fewer
than `limit` uses in this scope in the last `seconds`. When it is refused, the answer is how many
seconds remain until the oldest use leaves the window. A refused use is not counted. The count,
the check and the insert run in one `BEGIN IMMEDIATE` transaction, so processes counting at once
never let more than the limit through.

### `shared_files`

| Setting | Type | Default | What it does |
|---|---|---|---|
| `path` | str | `"shared.db"` | The SQLite file, resolved as for `shared_limits`. Instances see each other's files when they open the same file. |
| `busy_seconds` | float | `10.0` | As for `shared_limits`. |
| `piece_bytes` | int | `1048576` | The size of a piece, which the plugin reports as `piece()`. Senders split each file into pieces of this size, and each piece is stored as one row. It must be from 1 to 16777216 (16 MiB, the most the standard transport accepts in one request). Any other value stops the program as it starts. |

A file is written in pieces as they arrive. Each piece is written in the same transaction that
checks the piece starts at the file's current size, so a piece sent twice, or sent to another
instance, is written once. A file stays marked as not whole until `finish`. Until then, `every()`
lists it with `whole = False`, `read` refuses it, and `/__jac/files/<id>` answers 404. If a file
is never finished, neojac's `sweep()` deletes it after a day, as it does for every `files`
plugin. Each read runs in one read transaction, so it sees a single state of the file's record
and pieces while another process writes.

## How the file is shared

`shared_sqlite` (`shared_sqlite/db.jac`) owns the file:

- `open_shared(path, data_dir, busy_seconds)` resolves the path, creates its folder, turns on
  WAL journaling, and creates the tables in one transaction (`limit_uses`, `files`,
  `file_pieces`). Two processes can open a new file at the same moment safely.
- The file's layout version is stored in `PRAGMA user_version`. A file written by a newer layout
  stops the program as it starts, with a `DataError` that names the file.
- `with db { ... }` is a write transaction. It takes SQLite's write lock as it begins
  (`BEGIN IMMEDIATE`), commits when the block ends, and rolls back if the block raises. Nested
  blocks join the outer transaction. `with db.snapshot() { ... }` is a read transaction, and it
  refuses a write made inside it.
- If the file is busy, the library retries with sleeps of under 10 ms, up to `busy_seconds`,
  instead of using SQLite's own busy handler. That handler waits up to 100 ms between tries.
- A process's threads share one connection, taking turns under a lock. The server answers each
  call on its own thread.

The library imports only `common.contract` and the standard library. A library that plugins of
two abstractions share may not import either abstraction's contract.

SQLite's locking is safe between processes on one machine. Do not put the file on a network file
system, and do not share it between machines.

## Tests

Each package has its own tests, which `neojac test` runs in that package's directory:

```sh
(cd shared_sqlite && neojac test)   # 8 tests: paths, tables, rollback, threads and connections writing at once
(cd shared_limits && neojac test)   # 10 tests: defaults, windows, scopes, two plugins on one file, races
(cd shared_files && neojac test)    # 12 tests: pieces, ranges, unfinished files, refusals, two plugins on one file
```

`neojac check` in a package's directory checks its modules and what they may import.

## The test app and the two-instance check

`demo` is a small HTTP app (`demo/server.jac`):

| Endpoint | What it does |
|---|---|
| `ping() -> int` | `@limit(3, per=60.0)`. Returns the process id of the instance that answered |
| `upload(file: File, name: str) -> File` | `@accepts(most=4000000, kinds=["text/plain"])`. Keeps the file in a node under `root.shared` and returns it |
| `download(file: File) -> str` | Returns the file's text |

The second app, `check` (`demo/twice.jac`), runs two copies of the built server at once:

```sh
cd demo
neojac build demo                    # dist/demo-<platform>
neojac run check                     # or: neojac run check -- <server program> <port a> <port b>
```

The two copies listen on ports 9981 and 9982, and each has its own data directory. Both plugins
are set to one SQLite file with `JAC_LIMITS_PATH` and `JAC_FILES_PATH`. The check expects:

- three pings spread over both copies are allowed, and the fourth and fifth are refused with 429,
  whichever copy they reach;
- a file whose pieces are sent to both copies in turn is whole. One copy keeps it with `upload`.
  The other returns every byte from `download` and from `/__jac/files/<id>`;
- a file begun at one copy and not finished is not served by the other.

It then runs the same two copies on `memory_limits` and `local_files`
(`JAC_LIMITS=memory_limits JAC_FILES=local_files`). It expects each copy to allow three pings of
its own, and a file sent to one copy not to be found at the other. This shows the check can tell
shared storage from per-instance storage. The check prints `ok` or `FAIL` for each expectation,
stops both servers it started, and exits 1 if any expectation failed.
