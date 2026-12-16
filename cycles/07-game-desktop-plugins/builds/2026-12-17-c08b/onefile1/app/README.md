# sqlite_limits and sqlite_files

Two neojac plugins that keep an app's rate-limit counts and uploaded files in **one SQLite file
that every instance of the app on a machine opens**.

neojac's standard `memory_limits` counts uses in each process's memory, so when an app runs as
several processes behind a proxy, a caller can get past a limit by reaching another instance.
`local_files` keeps files in the app's data directory, so instances that do not share that
directory do not see each other's uploads. With these plugins every instance counts in the same
table and reads the same files, whatever its data directory.

Written for neojac 0.6.15 (`limits` interface 1, `files` interface 2).

| Directory | What it is |
|---|---|
| `shared_sqlite/` | A library both plugins declare: it opens the SQLite file, makes the tables each plugin needs, and runs every write as a transaction that waits its turn among processes. It is not a plugin. |
| `sqlite_limits/` | The `limits` plugin. |
| `sqlite_files/` | The `files` plugin. |
| `demo/` | A small HTTP app that picks both plugins in its `jac.toml`, and the check that two instances of it share a limit and their uploads. |

## Picking the plugins in an app

An app never imports either plugin; its modules use `@limit`, `consume_limit`, `File` and
`@accepts` as they always do. Everything is in the app's `jac.toml`.

1. Declare each plugin in `[packages]`, by the path from the app's `jac.toml`:

   ```toml
   [packages]
   sqlite_limits = { path = "../sqlite_limits" }
   sqlite_files = { path = "../sqlite_files" }
   ```

   `shared_sqlite` needs no line: each plugin declares it.

2. Name each as the plugin of its abstraction, and give its settings in its table (every
   setting has a default, so the table can be left out):

   ```toml
   [limits]
   plugin = "sqlite_limits"

   [limits.sqlite_limits]
   path = "/var/lib/myapp/shared.db"

   [files]
   plugin = "sqlite_files"

   [files.sqlite_files]
   path = "/var/lib/myapp/shared.db"
   piece_size = 1048576
   ```

The app takes no other change: no module and no line of `archwire.jac`.

**Picking where the program runs instead.** If you list a plugin with a table and don't name it
in `plugin`, it is built into the program beside the standard one. Then `JAC_LIMITS` and
`JAC_FILES` choose between them as the program starts:

```toml
[limits.sqlite_limits]     # listed: built in, but memory_limits stays the default

[files.sqlite_files]
```

```sh
JAC_LIMITS=sqlite_limits JAC_FILES=sqlite_files dist/api-macos-aarch64
```

A place (`neojac build --place <dir>`) can provide them the same way, with
`limits = "sqlite_limits"` and `files = "sqlite_files"` in its `[provides]` and the packages in
its `[packages]`.

## Settings

Every setting can be given in the app's `jac.toml`, under `[limits.sqlite_limits]` or
`[files.sqlite_files]`. Where the program runs, `JAC_LIMITS_<SETTING>` or `JAC_FILES_<SETTING>`
overrides it, for the plugin that is picked: for example `JAC_LIMITS_PATH=/srv/shared.db`.

### `sqlite_limits`

| Setting | Default | What it does |
|---|---|---|
| `path` | `""` | The SQLite file the counts are kept in. Empty, the default, means `shared.db` in the app's data directory. A relative path is taken from the app's data directory, an absolute one as written, and `~` is expanded. Every instance that should share a limit must name the same file. |
| `wait_ms` | `30000` | How long, in milliseconds, a process waits for another process's write to the file to end before it gives up with `database is locked`. |
| `sweep_every` | `1000` | Every this many uses counted by one process, that process deletes the uses of every scope and caller whose window has passed. `0` turns the sweep off; uses of a caller who comes back are still dropped as they are counted. |

### `sqlite_files`

| Setting | Default | What it does |
|---|---|---|
| `path` | `""` | The SQLite file the files are kept in: what is known of each (its type, size, when it was begun, whether it is whole) and its bytes. Resolved as `sqlite_limits`'s `path` is. Every instance that should see the same files must name the same file. |
| `wait_ms` | `30000` | As for `sqlite_limits`. |
| `piece_size` | `1048576` (1 MiB) | The size of a piece of a file, in bytes, which the app tells every sender. Each piece is one row. From 1 to 16777216 (16 MiB, the most the standard transport takes in one request); any other value stops the program as it opens the plugin. |

**One file for both, or two.** Give both plugins the same `path`, as the defaults do, and the
counts and the files share one SQLite file; their tables (`limit_uses`, `file_records`,
`file_pieces`) do not clash. Give them different paths to keep them apart.

**When instances have their own data directories** (`JAC_<APP>_DATA`), the default path is a
different file for each, so give `path` as an absolute path that all of them reach. The file
must be on a local disk of the one machine: SQLite's locking is not safe over a network file
system.

## How they behave

- **Opening.** When neojac opens a plugin, the plugin opens the file, putting it in WAL mode so
  reading never waits for a write. It creates its tables if they are missing, inside one
  `begin immediate` transaction, so instances that start at once do not race. A file that cannot
  be opened raises `DataError`, naming the path. neojac opens `sqlite_files` as the program
  starts, so a bad `path` or `piece_size` stops the program there. It opens `sqlite_limits` at
  the first counted call, so a bad `path` fails that call with 500 and logs the reason.
- **Writes take turns.** Every change is one `begin immediate` transaction. Processes queue on the
  file's lock for up to `wait_ms`, and threads of one process queue on a lock of the plugin's.
  A failed write is rolled back whole.
- **Busy is waited out.** SQLite sometimes answers "database is locked" at once instead of
  waiting, for example while processes that start together on a new file switch it to WAL. The
  plugins then retry opening the file, and any transaction refused that way, with a short
  backoff, until `wait_ms` runs out. A transaction refused this way has made no change, so
  running it again is safe.
- **Limits.** `consume(scope, actor, limit, seconds)` keeps one row for each use. It counts the
  actor's uses in the scope in the last `seconds`, across every process. If they are fewer than
  `limit`, it records the use and returns 0. Otherwise it returns the seconds until the oldest of
  them leaves the window. This is the same sliding window, with the same answers, as
  `memory_limits`.
- **Files.** `begin` records a file as not whole. `append` writes a piece only at the offset the
  file has reached, so a piece sent twice is written once and a piece out of order changes
  nothing. `finish` marks the file whole.
  - **A file that is begun but not finished is not whole.** `stat` and `every` list it with
    `whole = False`, and `read` refuses it (`LookupError`), so the app answers 404 for its bytes.
  - **Any instance can continue a file.** One instance may begin it, another add pieces, and a
    third finish it.
  - **Reads see one moment.** `read` gets the record and the pieces in one transaction, so a
    file dropped at the same time is never read half.
  - **Dropping.** `drop` deletes the record and every piece. Files are dropped when the app's
    `sweep()` decides, as with any `files` plugin.

## Testing

Each package has its own tests, which `neojac test` runs in its directory. Running `neojac test`
at the top of the repository runs all four together: the three packages' tests and the demo's
two-instance check (below).

```sh
cd shared_sqlite && neojac test    # paths, reopening, rollback, snapshots, threads and forked processes writing at once
cd sqlite_limits && neojac test    # windows, scopes, sweeping, two plugins and four processes sharing one count
cd sqlite_files  && neojac test    # pieces, ranges, unfinished files, drop, two plugins and four processes
```

The process tests fork the test itself. The parent opens no connection until its children are
done, because a SQLite connection must not be carried across a fork.

### The two-instance check

`demo/` is an app, `api`, with these endpoints:

| Endpoint | Does |
|---|---|
| `GET /ping` | `@limit(3, per=60.0)`: three calls a minute for each caller. Answers the process id |
| `GET /instance` | The process id, with no limit |
| `POST /__jac/call/api/service/upload` | Takes a `File`, whose bytes the client first sends in pieces through `/__jac/files?for=api/service/upload` |
| `GET /download?doc=<the File as JSON>` | The file's bytes, base64 in the JSON reply. The raw bytes are at `GET /__jac/files/<id>` |

Its `jac.toml` picks `sqlite_limits` and `sqlite_files`, with `piece_size = 65536` so an upload
takes several pieces. It also lists `memory_limits` and `local_files`, for comparison.

The check (`two_instances.jac`) builds the server and starts two copies of it on ports 9981
and 9982. Each copy has its own data directory, and only the plugins' `path` points both at one
file. It then checks the following:

- **Shared limit.** Across the two copies, three pings pass and every later one is refused (429)
  on both.
- **Shared uploads.** A 200 KB file sent in pieces to A is served whole by B, both by
  `/__jac/files` and by `/download`.
- **Unfinished files.** A file begun at A is not served by either copy while it is unfinished.
  Once B finishes it, A serves it whole.
- **Nothing in the data directories.** Neither copy's data directory gets a database file of the
  plugins'.

Finally it runs the same pair with `JAC_LIMITS=memory_limits JAC_FILES=local_files` on ports
9983 and 9984. Each copy then lets three pings through, and B has no file sent to A. This shows
the check really does tell sharing from not sharing.

```sh
cd demo
neojac test               # the check, as two tests
neojac run check          # the same, printing each step
```
