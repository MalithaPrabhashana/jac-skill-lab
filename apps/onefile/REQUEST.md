# Onefile: the build request

Draft 1, 2026-12-16. Scouting request for writing plugins, asked the way a Jaseci team member would. Shaped after MusabMahmoodh/neojac-postgres and neojac-kubernetes: several small plugins sharing one helper package, unit tests, and a test app that picks them in jac.toml. SQLite in place of Postgres so no outside service is needed. Same layout as the other requests; only the two marked lines change.

| {FIRST_LINE} | {SETUP_LINE} |
|---|---|
| I work on neojac and want to write two new plugins for it, in one repository. https://github.com/jaseci-labs/neojac | Download the neojac <version> binary (release v<version>, not a newer one) and build it here: <folder> |

## Text

```
{FIRST_LINE}

Why:
When an app runs as several processes on one machine (several instances behind a proxy), neojac's own limits plugin keeps its counts in each process's memory, so a user can get around a rate limit by hitting another instance. Uploaded files have a similar problem when instances do not share a folder. I want both kept in one SQLite file that every instance on the machine opens.

What to build:

1. A shared helper package
   - Opens the SQLite file (its path comes from settings), creates the tables it needs, and is safe when several processes use the file at once
   - Used by both plugins; not a plugin itself

2. A limits plugin
   - Fills neojac's `limits` abstraction, with the counts kept in the SQLite file
   - Several processes counting the same user in the same scope share one count

3. A files plugin
   - Fills neojac's `files` abstraction, with each file's bytes kept in the SQLite file, written in pieces as they arrive
   - A file that was begun but not finished is not listed as whole

4. A test app
   - A small HTTP app in the same repository that picks both plugins in its jac.toml, has a rate-limited endpoint and an upload and download endpoint, and does not import either plugin
   - A check that two instances of the app running at once share the limit and see each other's uploads

Rules:
- Each plugin has its own tests that `neojac test` runs
- Each plugin's settings (at least the file path) have sensible defaults and can be set in the app's jac.toml
- A README that says how an app picks each plugin and what each setting does
- Write everything in Jac; no Python packages

Build it step by step, in this order, and make sure each step works before moving on:
1. The helper package
2. The limits plugin and its tests
3. The files plugin and its tests
4. The test app and the two-instance check
5. The README

{SETUP_LINE}

Do not use previously available data. Start with an empty context.
```
