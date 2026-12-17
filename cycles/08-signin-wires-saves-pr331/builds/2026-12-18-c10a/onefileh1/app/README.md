# neojac plugins on one SQLite file

Two neojac plugins, `sqlite_limits` (the `limits` abstraction) and `sqlite_files` (the `files`
abstraction), keep their data in one SQLite file. Every process on one machine that opens the file
shares it: one rate-limit count per scope and caller, and one set of uploaded files. Written in Jac,
with no Python packages, for neojac 0.6.15.

The shared helper `libs/sqlshare` is a library, not a plugin: both plugins declare it in their own
`[packages]`, and no module imports it by a plugin's name.

```text
libs/sqlshare/          the shared helper: opens the file, makes its tables, takes writes whole
plugins/sqlite_limits/  the limits plugin, with its tests
plugins/sqlite_files/   the files plugin, with its tests
testapp/                a small HTTP app that picks both plugins, and the two-instance check
```

## Using the plugins in an app

An app picks a plugin in its `jac.toml`. It declares each plugin by its path, names it under the
abstraction, and gives it its settings under its own name:

```toml
[packages]
sqlite_limits = { path = "../plugins/sqlite_limits" }
sqlite_files = { path = "../plugins/sqlite_files" }

[limits]
plugin = "sqlite_limits"

[limits.sqlite_limits]
path = "/var/lib/myapp/shared.db"
longest_wait = 3600

[files]
plugin = "sqlite_files"

[files.sqlite_files]
path = "/var/lib/myapp/shared.db"
```

The app's modules do not change. They keep using `@limit`, `consume_limit`, `File` and `@accepts`,
and never name a plugin. `testapp/jac.toml` is a complete example.

To share a count or a file between instances, every instance must open the same file, so give both
plugins the same `path` on every instance. Each instance keeps its own graph in its own data
directory (`JAC_<APP>_DATA`), so the instances do not need to share anything else.

### Settings

| Plugin | Setting | Default | Means |
|---|---|---|---|
| `sqlite_limits` | `path` | `""`: `shared.db` in the app's data directory | The SQLite file the counts are kept in. A relative path is relative to the directory the program runs in. |
| `sqlite_limits` | `longest_wait` | `3600` | The most seconds a caller is told to wait, however long the window is. |
| `sqlite_files` | `path` | `""`: `shared.db` in the app's data directory | The SQLite file the file bytes and their records are kept in. |

Where the program runs, each setting may be overridden with `JAC_<ABSTRACTION>_<FIELD>`:
`JAC_LIMITS_PATH`, `JAC_LIMITS_LONGEST_WAIT`, `JAC_FILES_PATH`. The plugin's piece size is fixed at
4 MiB and is not a setting.

Both plugins may use one file. Each creates only its own tables (`limit_uses`; `files_kept` and
`files_parts`) with `create table if not exists`, so the file is laid out by whichever plugin opens
it first.

## How it works

- **One file, many processes.** The helper opens the file in WAL mode with a 30-second busy timeout.
  Each write (one counted use, one appended piece, one finished file) runs as `begin immediate`
  through a lock of its own, so two instances never both take the last use, and no reader sees half
  of a write.
- **Limits** are fixed windows, as neojac's standard `memory_limits` counts them. A scope and actor
  start a window at their first counted use. Once `seconds` have passed, the next use starts a new
  window. A call past the limit returns the seconds to wait, capped at `longest_wait`.
- **Files** are rows of 4 MiB pieces keyed by offset. A piece must start at a multiple of 4 MiB, and
  a piece sent again is not written again. A file is whole only after `finish`. Until then it is
  listed with `whole` false and cannot be read, so a file begun and never finished is not served.
  `drop` removes a file's pieces with its record.

## Tests

Each package has its own tests, which `neojac test` runs in the package's directory:

```sh
cd libs/sqlshare && neojac test              # 2 tests: the helper's open and failed-table cases
cd plugins/sqlite_limits && neojac test      # 5 tests: windows, actors and scopes, two instances on one file
cd plugins/sqlite_files && neojac test       # 6 tests: whole only once finished, pieces across 4 MiB, drop
```

## The two-instance check

`testapp/check_two_instances.sh` builds the test app and runs two instances at once, on ports 10000
and 10001, with the same limit and files file. It checks that:

- the three-pings-a-minute limit is shared: the fourth ping is refused on either instance;
- a file uploaded to one instance is read back by the other, through the download endpoint and the
  `/__jac/files/<id>` route;
- a file begun on one instance and not finished is not served by the other.

It stops the two processes it started, by process id, and exits 0 only if every check holds.

```sh
cd testapp
neojac build demo
NEOJAC=neojac ./check_two_instances.sh
```

## Limits and what to know

- **One machine.** SQLite's locking holds for processes on one machine using a local disk. Do not
  point the `path` settings at a network file system.
- **Counts are not pruned.** A row stays for each scope and actor, so the file grows with the number
  of callers. The window check is correct either way.
- **Space is reused, not returned.** Deleted pieces free pages inside the file, which SQLite reuses
  but does not give back to the system. Run `vacuum` on the file by hand if it must shrink.
- **An unfinished file stays listed** (with `whole` false) until neojac's `sweep()` drops it, which
  it does after a day. `sweep()` needs the unfinished file listed, so `every` lists it.
