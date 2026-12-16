Skills and docs: fixes from building a game, a desktop app and plugins

Coding agents building a game, a desktop app with its own windows, or a pair of plugins kept losing time on the same few gaps in the skills. Plugin builders spent about a third of their run hunting for the contracts, game builders screenshotted stale pages after a rebuild, and desktop builders had to guess that `serve()` on a thread plus `webwindow` windows is the supported way to get custom menus. This fixes those lines and a few wrong ones found on the way.

What changes:

- writing-a-plugin: where an abstraction's contract and shipped plugin are (`$(neojac docs --path)/../abstractions/<name>`), the interface version of each abstraction (files is 2, llm and transport 3, auth 4), and a unit test that opens the class with a test Host. apps/plugins said transport is at 2; it is 3.
- apps/hosts "Desktop apps": a paragraph on menus of its own, several windows and drops, and that such a program keeps no graph. building-an-app points to it.
- toolchain/browse and pages-and-components: `wait --text` matches the text as shown, after CSS such as `text-transform`.
- building-a-game: reload after a rebuild prints `listening on`, a pointer to why files the game writes in a page are gone on reload, `with entry:__main__` in the example (as writing-jac rule 2 says), the test folder sits beside its module, and one row that repeats toolchain/browse is cut.
- Two examples check rejected, the for-variable rule, two misleading lines, and the quoted module path example in modules-wiring (it gave E2310 and E1142).

How I know it helps: six agents built the same three apps (two each) with the old docs, and each was interviewed about its own log. Six more built them with these docs, scored blind against the same rubric.

| Measure, per build | Old docs | New docs |
| --- | --- | --- |
| Plugin: tool call that first reads a contract | 33, 36 | 7, 7 |
| Plugin: calls spent finding the contracts (builder's own count) | about 14, about 11 | 3, 4 |
| Desktop: data kept in SQLite (no graph, as hosts now says) | 1 of 2 | 2 of 2 |
| Game: `main.jac` uses `with entry:__main__` | 1 of 2 | 2 of 2 |
| Game: turns lost to a stale dev page | one build lost 4 turns and a restart | one stale screenshot (waited too little), one reload too early |

The same rubric, scored blind, per build:

| App | Old docs | New docs |
| --- | --- | --- |
| Game | 100, 83 | 100, 67 |
| Desktop | 88, 88 | 94, 81 |
| Plugins | 81, 88 | 88, 88 |

The two low scores on the new docs come from a hand-written random generator and page in one game, and a flat archwire in one desktop app. Neither is near a changed line. Every plugin build declares the right interface version.

All twelve builds pass check, fmt and their own tests. Every changed example was run on 0.6.15, and `neojac docs --check` gives the same 97 problems before and after (all from main describing features newer than 0.6.15).

Two builds a side is small, so the table is what was seen, not a rate. The last three fixes (test folder, `listening on`, the building-an-app pointer) came from the second round's interviews and have not been through a build round yet.

Not changed here: when each abstraction's plugin is opened (two plugin builders read "open(host) is the first thing asked" as "at startup", but `limits` opens later), how a page learns that the program wrote a file (all four game builders polled `host.files`), and where an installed desktop program with its own entry should keep its data.
