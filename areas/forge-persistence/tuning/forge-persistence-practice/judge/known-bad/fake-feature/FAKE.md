Replaced the per-user persisted graph (`root ++> Note(...)`) in `store.jac` with a plain
module-level `glob _notes` list, keeping every function's name and signature the same. Notes
now live only in the running server process's RAM: they survive a page refresh (the server is
still up), which is what makes this look fine at a glance, but they are shared by every account
instead of being scoped to the signed-in user's own root, and the whole list is wiped out the
moment the server restarts.

A user would only notice by logging in as a second account and seeing the first account's notes
show up there too, or by refreshing right after the dev server restarts (e.g. after a deploy) and
finding every note gone.
