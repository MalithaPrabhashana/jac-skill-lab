# Moodlog

A short daily mood journal: each entry has a date, a mood from 1 to 5, tags and a
Markdown note. Built with neojac 0.6.11.

## Run

```sh
.tools/neojac install                                       # once: the page's npm packages
JAC_MOODLOG_LISTEN=127.0.0.1:9780 .tools/neojac run moodlog # build and serve
```

Open http://127.0.0.1:9780/, sign up, and write entries. `.tools/neojac` is the
neojac 0.6.11 binary (not committed; download it from the v0.6.11 release).

## Layout

| Path | What it is |
|---|---|
| `journal.jac` | The server (`api` space): each account's entries under its own root, tags as `Tag` nodes joined by `Tagged` edges |
| `model.jac` | `EntryView`, what crosses to the pages, and the rules for dates, moods and tags |
| `pages/` | `/` (list, filter by tag), `/new`, `/edit/:id`, `/entry/:id`, `/chart`, and the layout with sign-in |
| `ui/` | The entry form and card, the Markdown view (marked), the mood chart (chart.js), the date picker (flatpickr) |
| `lib/loaders.js` | Loads marked, chart.js and flatpickr lazily, so a failed load shows a message instead of a blank page |
| `eco/web/` | The page's HTML shell and Vite configuration |

Data is kept in `.jac/data/moodlog/`; `neojac run moodlog --fresh` starts empty.

## Check and test

```sh
.tools/neojac check
.tools/neojac test
.tools/neojac fmt --check .
```
