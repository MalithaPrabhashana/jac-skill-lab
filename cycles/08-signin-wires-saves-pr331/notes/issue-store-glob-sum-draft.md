An incremental build sometimes stops on source that built before, and only an empty store gets past it:

```text
  File "compiler/backends/impl/gen.impl.jac", line 9199, in inert_elsewhere
  File "compiler/base/impl/model.reads.impl.jac", line 353, in glob_sum
RuntimeError: what is known of people.__jac_endpoint_save_profile is read where it is not held
```

We saw it in 5 agent builds on 0.6.7 to 0.6.15 (12-13 to 12-18), always after edits to a module with `:prot` or `:pub` functions, on `neojac build <app>` or `neojac run <app>`. In the latest one the agent spent about 23 tool calls on it: a clean clone of an older commit failed the same way with the warm store, and `NEOJAC_STORE_DIR` pointed at an empty directory built every commit. Several builds were running on the same machine at the time, each with the default store.

I could not reproduce it from the build's commits alone: building each commit in order into a fresh store worked every time, so it seems to need an in-between state of the edits. The transcripts and the store that failed are kept if that helps. Not tested: whether it needs builds running at once.

## 2026-12-18 round B: a second app hit it

tripsplith2 (Haiku, c10b) hit `RuntimeError: what is known of trips.__jac_endpoint_my_trips is read where it is not held` at `neojac run` after adding a reminders module; check and test passed. It went away after merging the reminder endpoints into `trips.jac`. A fresh project whose page calls endpoints from two native modules builds and runs clean (scratchpad twomods), so module layout alone is not the cause; this fits the store-state reading above. Still no repro from a clean store.

## 2026-12-18 05:xx: a repro of sorts, from tripsplith3

tripsplith3 (Haiku, c10b) hit `RuntimeError: what is known of ledger.__jac_kept_Person is read where it is not held` and spent most of its 216 calls bisecting it in copies. One copy (expJ, made with tar excluding .jac and dist) is kept at scratchpad storerepro. On that one tree:

```
$ neojac build                                   # default store
RuntimeError: what is known of ledger.__jac_kept_Person is read where it is not held   exit 1
$ rm -rf .jac dist; NEOJAC_STORE_DIR=<empty dir> neojac build
.../dist/tripsplit-macos-aarch64                                                       exit 0
```

So the source is fine and a stale entry in the shared default store breaks the build. Three apps hit it on 12-18 (people.save_profile, trips.my_trips, ledger.__jac_kept_Person). Still not known: which earlier build left the entry, and whether builds running at once matter (6 ran at once).
