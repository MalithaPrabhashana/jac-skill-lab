# Shared SQLite plugins for neojac

When an app runs as several processes on one machine, such as several instances behind a proxy, neojac's
standard `limits` plugin (`memory_limits`) counts in each process's memory. A caller can then get past
a rate limit by reaching another instance. The standard `files` plugin (`local_files`) keeps bytes
in each instance's data directory, so instances that don't share a folder can't read each other's
uploads.

This repository has two plugins that keep both in **one SQLite file** that every instance on the
machine opens:

| Package | Kind | What it is |
|---|---|---|
| `shared_db/` | library | Opens the shared SQLite file and creates the tables its users need. It is safe when several processes use the file at once. Both plugins use it. |
| `sqlite_limits/` | plugin, fills `limits` | Uses are counted in the shared file, so all instances share one count for each scope and caller. |
| `sqlite_files/` | plugin, fills `files` | Each file's bytes are kept in the shared file, one row per piece, written as the piece arrives. |
| `demo/` | project | A small HTTP app that picks both plugins, plus `twoinstances`, a check that runs two instances at once. |

Everything is Jac, built with neojac 0.6.15. No Python packages are used.

## Picking the plugins in an app

A module never imports a plugin. The app's `jac.toml` declares each plugin by its path, names it as
the plugin for its abstraction, and gives its settings:

```toml
[packages]
sqlite_limits = { path = "../sqlite_limits" }
sqlite_files = { path = "../sqlite_files" }

[limits]
plugin = "sqlite_limits"

[limits.sqlite_limits]
path = "shared.db"

[files]
plugin = "sqlite_files"

[files.sqlite_files]
path = "shared.db"
piece_bytes = 65536
```

- `[limits] plugin` and `[files] plugin` make these the plugins the program starts with, wherever
  it is built. Code that says `@limit(...)`, `consume_limit(...)`, `File` or `@accepts` uses them and
  doesn't change.
- `shared_db` is not declared by the app. The plugins declare it in their own `jac.toml`.
- A plugin table with no settings still lists that plugin and builds it into the program. `demo/`
  lists `[limits.memory_limits]` and `[files.local_files]` too, so one built program can run under
  either pair:

  ```sh
  dist/demo-macos-aarch64                                              # sqlite_limits, sqlite_files
  JAC_LIMITS=memory_limits JAC_FILES=local_files dist/demo-macos-aarch64  # the standard ones
  ```

- Where the program runs, `JAC_LIMITS_<SETTING>` and `JAC_FILES_<SETTING>` override a setting, for
  example `JAC_LIMITS_PATH=/var/lib/myapp/shared.db`.

## Settings

Every setting has a default, so a table with no keys (or no table at all, when the plugin is named
in `plugin`) works.

### `sqlite_limits`, under `[limits.sqlite_limits]`

| Setting | Default | What it does |
|---|---|---|
| `path` | `"shared.db"` | The SQLite file the uses are counted in. A relative path is taken from the app's data directory (`JAC_<APP>_DATA`). An absolute path is used as written. Every instance that should share one count must open the same file. |
| `busy_ms` | `10000` | How long, in milliseconds, to wait for another process that holds the file's lock before giving up. |
| `sweep_every` | `1024` | After this many uses counted by one process, it deletes the uses of every caller whose time has passed. `0` turns the sweep off. A caller's own expired uses are deleted each time that caller is counted anyway. |

A use is admitted the way `memory_limits` admits one. Each admitted use counts for `seconds` after it
was made, and a use is admitted while fewer than `limit` of that scope and caller's uses still
count. A refused use isn't counted. When a call is refused, the wait it reports is
`int(seconds - (now - oldest)) + 1`. Each call is counted in one write that holds the file's write
lock, so two instances counting the same caller at the same moment are counted one after the other.

### `sqlite_files`, under `[files.sqlite_files]`

| Setting | Default | What it does |
|---|---|---|
| `path` | `"shared.db"` | The SQLite file that holds the files. It resolves as the limits plugin's `path` does. It may be the same file as the limits plugin's, because each plugin keeps its own tables. |
| `busy_ms` | `10000` | As for `sqlite_limits`. |
| `piece_bytes` | `1048576` (1 MiB) | The size of a piece, which neojac's runtime makes every sender use. Each piece is one row. It must be from 1 to 16777216 (the standard transport's largest request), or the plugin refuses to open. |

A file is a row of `file_meta` plus a row of `file_pieces` for each piece. A piece is stored in the
same write that moves the file's size forward. A piece sent twice is written once, and a piece at
the wrong offset is ignored, even when two instances send it at once. A file stays `whole = false`
until `finish`. Until then `stat` and `every` report it as not whole, `read` refuses it, and
`GET /__jac/files/<id>` on any instance answers 404. These are the same rules as `local_files`.

### `shared_db` (library)

`open_shared(path, schema, busy_ms)` opens the file in WAL mode, with a busy timeout, and runs the
`schema` statements (`CREATE TABLE IF NOT EXISTS ...`) in one transaction. `with db.writing() as c
{ ... }` runs a read-then-write as one `BEGIN IMMEDIATE` transaction. It rolls back if the block
raises. `db.rows(sql, params)` reads. A busy, locked or `SQLITE_PROTOCOL` answer is retried until
`busy_ms` runs out. The protocol case happens when several processes open a new file at once. A
file that is not a SQLite database raises `DataError`, naming the file, so the app reports it when
it starts. `shared_path(path, data_dir)` resolves a setting's path.

## Tests

Each package's tests run with `neojac test` in its directory:

```sh
(cd shared_db && neojac test)       # 7 tests
(cd sqlite_limits && neojac test)   # 8 tests
(cd sqlite_files && neojac test)    # 9 tests
```

Some tests start the test program again as separate processes, which then use the file at the same
time: 4 to 8 processes adding to one counter, counting one caller, sending the same pieces, or
opening a new file at once. They don't use `fork()`. On macOS, SQLite used in a forked child of a
neojac program sometimes crashes the child (SIGSEGV) whatever the code does. App instances are
separate processes anyway.

## The two-instance check

```sh
cd demo
neojac build                         # dist/demo-<platform> and dist/twoinstances-<platform>
dist/twoinstances-macos-aarch64 dist/demo-macos-aarch64 /tmp/twoinstances
```

It starts two instances of the server at once, on `127.0.0.1:10001` and `:10002`. Each has its own
data directory, so they share no folder. Both are pointed at one shared file with
`JAC_LIMITS_PATH` and `JAC_FILES_PATH`. It then checks:

- `ping`, limited to 3 a minute, called on A, B, A, B, A, answers 200, 200, 200, 429, 429.
- A file of 200,000 bytes uploaded to A in pieces of 65,536 reads back byte for byte from B: from
  `GET /__jac/files/<id>`, and from B's `download` endpoint.
- A file begun on A with one piece sent is 404 on B. After B sends the remaining pieces and
  finishes it, A reads it whole.
- The shared file exists at the given path, and neither data directory has a `shared.db`.

It then runs the two instances again under `memory_limits` and `local_files` as a control. There,
A, B, A, B are all admitted, and B can't read A's upload. That shows the check would catch a
plugin that doesn't share. It prints each step, stops both servers, and exits 1 if any step failed.

The server (`demo/service.jac`) names no plugin. It has `ping` with `@limit(3, per=60.0)`, an
`upload(data: File, name: str) -> File`, and a `download(data: File) -> Download` that returns the
bytes as base64.
