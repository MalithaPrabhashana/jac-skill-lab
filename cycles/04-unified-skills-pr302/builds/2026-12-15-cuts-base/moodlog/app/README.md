# Moodlog

A small mood journal: each entry has a date, a mood from 1 to 5, tags, and a note in Markdown.
Built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.

## Run it

```sh
neojac install                                   # once: the page's npm packages, into eco/web
JAC_MOODLOG_LISTEN=127.0.0.1:8000 neojac run moodlog
```

Open http://127.0.0.1:8000/, sign up, and start writing. (In this checkout the binary is at
`.bin/neojac`, which git ignores.) Data is kept in `.jac/data/moodlog/` (`graph.db`,
`accounts.db`); set `JAC_MOODLOG_DATA` to keep it elsewhere.

## How it is put together

| Path | What it is |
|---|---|
| `journal.jac` | The server (`api` space): entries under each user's own root, every call `:prot` |
| `model.jac` | `EntryView`, the shape an entry crosses in |
| `pages/` | `/login`, `/` (chart and list), `/new`, `/entry/:id`, `/edit/:id`, and the layout |
| `ui/` | The entry form, date field, Markdown note, mood chart, mood and tag parts |
| `loaders.ts` | Loads `marked`, `chart.js` and `flatpickr` lazily, each in its own chunk |
| `moodchart.ts`, `datepicker.ts` | The chart.js line chart and the flatpickr field |
| `eco/web/` | Vite's config and the HTML shell |

## Behaviour worth knowing

- **Privacy:** every endpoint needs a signed-in caller and looks entries up only among that
  caller's own, so an id from someone else's journal finds nothing.
- **One entry per date.** A second entry for a taken date is refused with a message to edit the
  existing one. The date picker marks the days that already have one.
- **Notes:** rendered with `marked`; raw HTML in a note is shown as text, and `javascript:` /
  `data:` links are disarmed. The form shows a live preview.
- **Chart:** the last 30 days; hover a point for its tags, click it to open the entry. Days
  without an entry are bridged with a dashed line. A table of the same days is under the chart.
- **When a package fails to load:** Markdown notes fall back to plain text, the chart card
  says the chart is unavailable, and date fields fall back to the browser's own date input,
  each with a message saying which package failed. If the app's own code cannot load, the HTML
  shell shows "Moodlog could not start" instead of a blank page.
