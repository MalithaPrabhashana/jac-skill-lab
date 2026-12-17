### Summary

- AI agents building a web app with sign-in, a game, and a pair of plugins kept losing tool calls on a few lines in the skills that were missing, unclear or wrong.
- This PR fixes those lines: how a page signs in with an action, how a game page keeps what the program wrote, when to write a wire and what each check error prints, how to edit a module after `fmt --fix`, and two examples that check rejects.
- To test it, AI agents built three apps 15 times on 0.6.15, with Opus and with Haiku, first on the old pages and then on this branch. Each builder was interviewed about its own log and the code was scored without knowing which was which.
- On this branch no build tried to sign in by an action's name, the game kept its scores with no timer, and early wires (E1146) dropped from 4 to 7 check runs a build to 1 to 5. Docstring summaries over 120 characters (E2373) and the E2017 slip did not get better.

### Details

A tool call is one action the agent takes: a command it runs, or a file it reads or edits. On the old pages, Tripsplit builders (a shared trip-expense app) passed the action's name to `sign_in_with` and got `/__jac/auth/undefined`, wired names before the code used them, and rewrote a whole module after `fmt --fix` had moved its bodies to the annex, which leaves every body there twice (E2017). The game builder kept its scores with a `setInterval` timer and spent about 45 tool calls on it, because nothing said `host.files` holds what the program last wrote.

![15 builds, 14 interviews, 11 docs files changed, scored blind. Check runs with E1146 per Tripsplit build: 4, 4, 5, 7 on the old docs, 2, 3, 5, 4 with the first fixes, 1, 1 with all of them. Sign-in by an action name: 1 and 2 check runs in two old builds, 0 in every new one. Tool calls to keep a game's scores over a reload: about 45 with a timer, about 12 with pagehide, 4 on the first try. Blind code-quality score about level for Opus, varied for Haiku. Not better: E2373 every round, E2017 about once per Haiku build.](https://raw.githubusercontent.com/MalithaPrabhashana/neojac/screenshots/screenshots/331-results.png)

This PR:

- `apps/pages`: `sign_in_with` takes one of `sign_in_asks()`'s actions itself, not its name, with the line that picks it
- `apps/hosts`: the game page example keeps `best.txt` in `localStorage` through `pagehide`, says why no timer is needed, and shows the `jac.toml` lines its `mount` needs
- `starting-a-project`: write the code first, then the wire; E2346 prints the wire, E2018 for a type named only in a signature does not, and a call across spaces is the one wire written ahead (E1182)
- `writing-jac`: a module docstring's first paragraph is at most 120 characters (E2373), and after `fmt --fix` a body is changed in its annex; `building-a-game` says the same in one line
- `pages-and-components`: a dom component returns one expression at its end (E1222)
- from an earlier round: two examples that check rejected (apps/files, apps/pages), a `for` variable is one local of its function (writing-jac, coming-from-python), the `fmt --fix` step in apps/index, `reasoning_effort` with tools in language/llm, and a quoted module path in modules-wiring

I tested it with 15 app builds on 0.6.15: 6 on the old pages, 6 with the first fixes and 3 with all of them, each checked, formatted and tested clean, with an interview of each builder and blind scoring. Every changed example and error claim was re-run on 0.6.15, and `neojac docs --check` gives the same 97 problems as main (main describes features newer than 0.6.15).

Two or three builds a side is small, so the numbers are what was seen, not a rate. The earlier round's lines were in every build here, so this test does not compare them; each was checked on 0.6.15 when written. The last commit (check a page by its space) has not been through a build.

<details><summary>Every measure, per build</summary>

Each cell gives one number per build. "Check runs" counts the check or build outputs that showed the error, so one mistake seen twice counts twice.

| What was measured | Old docs | First fixes | All fixes |
| --- | --- | --- | --- |
| Tripsplit: check runs with E1146 (Opus, then Haiku) | 4, 4, 5, 7 | 2, 3, 5, 4 | 1, 1 |
| Tripsplit: check runs with a sign-in by an action's name | 1, 0, 2, 0 | 0, 0, 0, 0 | 0, 0 |
| Game: how it keeps scores over a reload | timer | `pagehide` | `pagehide` |
| Game: tool calls spent on keeping scores (builder's own count, not counting a time-zone detour) | about 45 | about 12 | 4 |
| All apps: check runs with E2373 | 0 to 3 | 0 to 4 | 0 to 3 |
| All apps: builds that hit E2017 | 4 of 6 | 3 of 6 | 2 of 3 |

In every E2017 on this branch the builder had read the new line and rewrote a module whole anyway; in the three I read closely it named the cause in its next message. The line helps it recover but does not stop the slip. E2373 comes back because models do not count characters while writing; the check names the file and the length, so each costs one call.

Three builds on the first fixes hit the 90-minute limit while downloading the release binary from GitHub at about 85 KB/s. Two had finished every step first and are counted; the third wrote no code and was rebuilt with a request that said the binary was installed.

One Haiku Tripsplit build hit `what is known of ledger.__jac_kept_Person is read where it is not held` at build time and spent most of its 216 tool calls bisecting it, which added 13 E1146 runs in its copies (not counted above). The same tree builds into an empty `NEOJAC_STORE_DIR`, so it is a store bug, not a docs one.

The code-quality score is the percent of the rubric's checks that apply (6 to 18 a build) that the build passes, a partial pass counted as half. Four agents scored all 15 builds without knowing which docs each used.

| App | Old docs | First fixes | All fixes |
| --- | --- | --- | --- |
| Tripsplit, Opus | 94, 97 | 89, 94 | 92 |
| Tripsplit, Haiku | 83, 81 | 89, 78 | 69 |
| Game, Haiku | 81 | 81 | 62 |
| Plugins, Haiku | 92 | 95 | |

The two low scores in the last column both come from an archwire with no layers, and the Tripsplit one also keeps the payer as a string. No changed line is about either.

</details>

<details><summary>Left for later, not changed here</summary>

- `neojac check front.jac` reports E1145 on `mount` while `neojac check` passes, because a file check does not read the space's UI plugin. That is a checker bug; the hosts page now says to check by space.
- `building-an-app` steps 5 and 6 (a command-line client of the server) went unused in all Tripsplit builds; builders asked for them to move to `apps/crossings`.
- Nothing says that a page's clock in a wasm program is UTC.
- Data shared by some users (a trip's members) has no example; every builder used `root.shared` with a membership check of its own.

</details>
