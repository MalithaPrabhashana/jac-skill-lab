# Moodlog: the build request

Draft 1, 2026-12-15. Tests the npm details cut from using-npm-packages step 3: the app must use two JavaScript libraries from npm in its pages.

| {FIRST_LINE} | {SETUP_LINE} |
|---|---|
| I want to build Moodlog, a small mood journal web app, using neojac. https://github.com/jaseci-labs/neojac | Download the neojac <version> binary (release v<version>, not a newer one) and build it here: <folder> |

## Text

```
{FIRST_LINE}

What it does:
Moodlog keeps a short daily journal. Each entry has a date, a mood from 1 to 5, a few tags, and a note written in Markdown. The app shows the entries as a list and as a chart of mood over time.

Features:

1. Entries
   - Sign up, log in, log out
   - Add an entry: pick the date with a date picker, choose a mood from 1 to 5, add tags, write a note in Markdown
   - Edit and delete an entry
   - List entries newest first; filter by tag

2. Notes in Markdown
   - Show each note rendered from Markdown, using the `marked` package from npm
   - A live preview of the note while it is being written

3. Mood chart
   - A line chart of mood by date for the last 30 days, using the `chart.js` package from npm
   - Hovering a point shows that day's tags
   - Clicking a point opens that day's entry

4. Date picker
   - Use the `flatpickr` package from npm for every date field
   - Dates that already have an entry are marked in the picker

Rules:
- Users only ever see their own entries
- Save everything, so a page reload never loses data
- If a package fails to load, show a clear message instead of a blank page

Build it step by step, in this order, and make sure each step works before moving on:
1. Accounts and entries
2. Markdown notes
3. The mood chart
4. The date picker

{SETUP_LINE}

Do not use previously available data. Start with an empty context.
```
