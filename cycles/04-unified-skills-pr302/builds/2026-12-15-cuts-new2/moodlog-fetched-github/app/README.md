# Moodlog

A small mood journal: one entry a day with a date, a mood from 1 to 5, a few tags and a note in
Markdown. Entries are listed newest first (filterable by tag) and charted over the last 30 days.

Built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.

## Run it

```sh
neojac install                                   # once: the page's npm packages
JAC_WEB_LISTEN=127.0.0.1:8000 neojac run web     # build, then serve at http://127.0.0.1:8000/
```

`neojac build web` writes the app to `dist/web-<platform>/`. Data is kept in `.jac/data/web/`
(`graph.db` for entries, `accounts.db` for accounts), so it survives restarts;
`neojac run web --fresh` starts empty (the old data is moved aside, not deleted).

Checks: `neojac check web`, `neojac test journal.jac`, `neojac fmt --check .`.

## How it is put together

| Part | Where |
|---|---|
| Server: entries under each caller's own root, all endpoints `:prot` | `journal.jac`, `impl/journal.impl.jac` |
| Pages: list + chart, new, entry, edit, layout with sign-up/log-in/log-out | `pages/` |
| Parts: entry form, entry card, Markdown, mood chart, date field, mood colours | `ui/` |
| On-demand loaders for `marked`, `chart.js` and `flatpickr` | `eco/web/kit/libs.js` |
| HTML shell, with the message shown if the app or a page fails to load | `eco/web/index.html` |
| Spaces, layers and wires | `archwire.jac` |

- **Privacy.** Every endpoint is `:prot`: it runs only for a signed-in caller, on that caller's
  root, and looks entries up among the caller's own. Another person's entry id finds nothing.
- **Nothing is lost on reload.** Entries are saved on the server when you press Save. While you
  write, the form keeps an unsaved draft in the browser and offers it back after a reload.
- **One entry a day.** Choosing a date that already has an entry says so and links to it.
- **Libraries that fail to load.** `marked`, `chart.js` and `flatpickr` are each loaded on demand
  in a chunk of their own. If one fails, the page says which and falls back: the note as plain
  text, the 30 days as a table, the browser's own date field. If the app itself or a page fails
  to load, the HTML shell shows what failed and a Reload button.
