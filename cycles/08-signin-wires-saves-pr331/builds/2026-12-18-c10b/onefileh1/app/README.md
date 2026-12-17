# Shared limits and files in one SQLite file

Two neojac plugins that keep their state in one SQLite file, so that every instance of an app on one machine shares it:

- **`sqlite_limits`** fills neojac's `limits` abstraction. A rate limit's counts are rows of the file, so a user who hits one instance is counted by the others too.
- **`sqlite_files`** fills neojac's `files` abstraction. Each file's bytes are written into the file in pieces as they arrive. A file begun but not finished is never read or listed as whole.

Both use `shared_db`, a library that opens the file, makes its tables when they are missing, and sets the connection options for several processes at once. `shared_db` is not a plugin.

Everything is Jac. There are no Python packages.

## The repository

| Directory | What it is |
|---|---|
| `shared_db/` | Library: opens the shared file and makes its tables. Tests: `shared_db/__init__.test.jac` |
| `sqlite_limits/` | Plugin for `limits`. Tests: `sqlite_limits/limits.test.jac` |
| `sqlite_files/` | Plugin for `files`. Tests: `sqlite_files/files.test.jac` |
| `demo/` | A small HTTP app. It picks both plugins in its `jac.toml` and imports neither |
| `two_instance_check/` | A program that runs two copies of `demo` at once and checks the shared limit and the shared uploads |

Each directory with a `jac.toml` is a neojac project.

## Picking the plugins in an app

An app picks both plugins in its own `jac.toml`. It names each plugin's directory in `[packages]`, then names the plugin for each abstraction:

```toml
[project]
name = "demo"

[packages]
sqlite_limits = { path = "../sqlite_limits" }
sqlite_files = { path = "../sqlite_files" }

[limits]
plugin = "sqlite_limits"

[files]
plugin = "sqlite_files"
```

No module of the app imports either plugin. The app uses the abstractions only: `@limit(3, per=60.0)` on an endpoint, and `File` and `@accepts` on an endpoint that takes a file. The plugin is picked as the program starts, and `JAC_LIMITS` or `JAC_FILES` may name another plugin the app lists.

To use a plugin's settings, give them a table of their own, named for the plugin:

```toml
[limits.sqlite_limits]
path = "/var/lib/myapp/shared.db"

[files.sqlite_files]
path = "/var/lib/myapp/shared.db"
```

## Settings

| Plugin | Setting | Default | What it does |
|---|---|---|---|
| `sqlite_limits` | `path` | `shared.db` in the app's data directory | The SQLite file the limits are counted in. Empty means the default |
| `sqlite_files` | `path` | `shared.db` in the app's data directory | The SQLite file the files' bytes and listing are kept in |

- **To share one file, give both plugins the same path.** Both default to `shared.db` in the app's data directory, which is `.jac/data/<app>` unless `JAC_<APP>_DATA` says otherwise, so two instances of one app share it by default. Two apps share it only when they are given the same absolute `path`.
- **A setting can be overridden where the program runs:** `JAC_LIMITS_PATH` and `JAC_FILES_PATH`.
- **Piece size** is 4 MiB for `sqlite_files`. It is fixed in the plugin, because the runtime sends files in pieces of the size the plugin says.

A wrong key in either table is refused when the app is built (E1052), so a misspelled `path` does not pass silently.

## What each plugin keeps

`shared.db` has three tables:

| Table | Written by | Holds |
|---|---|---|
| `limit_uses` | `sqlite_limits` | One row for each counted use: its scope, its actor, when it was used and the window it counts over |
| `kept_files` | `sqlite_files` | One row per file: its id, type, size, when it was begun, and whether it is whole |
| `kept_pieces` | `sqlite_files` | The bytes of a file, one row per piece, at its position in the file |

Every write is one transaction that starts with `begin immediate`, so two processes never interleave a read and a write. A busy file waits up to 30 seconds.

### Limits

`consume(scope, actor, limit, seconds)` counts a use of `scope` by `actor`. It returns 0 while the actor is within `limit` uses in the last `seconds`. Otherwise it returns the number of seconds to wait. The rule is the same as neojac's standard `memory_limits`, only the count is in the shared file. Rows that have left their window are deleted as they are seen, and the whole table is swept every 1024 calls in each process.

### Files

A file is begun with `begin`, given its pieces with `append` at an offset, and made whole with `finish`. A piece sent twice is written once: an `append` at an offset the file has already passed returns the current size and writes nothing. `read` refuses a file that is not whole. `drop` removes a file's rows and its pieces.

## Running the tests

Each plugin and the library has its own tests, which `neojac test` runs in its directory:

```sh
cd shared_db       && neojac test
cd sqlite_limits   && neojac test
cd sqlite_files    && neojac test
```

Each prints its count of passed tests. Tests write only under their own private directory, which `neojac test` creates and removes.

## The two-instance check

`two_instance_check/` builds `demo` into a temporary directory and starts two copies of it on `127.0.0.1:10010` and `127.0.0.1:10011`, both on one fresh data directory. It then checks that:

- The greeting limit of 3 per 60 seconds is shared: three greetings across the two instances succeed, and the fourth, on either instance, is refused with 429.
- A file uploaded through instance A is read back, byte for byte, from instance B, both at `/__jac/files/<id>` and through the `download` endpoint.
- Both instances list the upload by its name.
- Both instances keep their counts and files in one `shared.db`.

It stops only the two copies it started, and exits with status 1 if any check fails.

```sh
cd two_instance_check
DEMO_DIR=../demo neojac run two_instances         # prints PASS or FAIL for each check
```

`DEMO_DIR` names the `demo` project. With no `DEMO_DIR`, the program looks for `../demo` beside the current directory.

## Limits of this design

- **One machine only.** SQLite's write-ahead log needs a local disk. Do not put `path` on a network file system, and do not share it between machines.
- **No quotas.** `sqlite_files` does not limit the total size of the file. The app's `@accepts` limits what each upload may be.
- **Begun, unfinished files are not cleaned here.** The runtime's `sweep()` drops them, after a day, as it does for any plugin.
- **Counts are by the actor the app names.** A signed-in caller is counted by their account. Anyone else is counted by the address they call from, and behind a gateway every caller shares the gateway's address. Name the header that gateway writes the client address into, as `[transport.http] client_header` in the app's `jac.toml`, so each caller is counted apart.
