# Focusdesk: the build request

Draft 1, 2026-12-15. Tests the desktop installer details cut from building-an-app: the app must be an installable desktop app.

| {FIRST_LINE} | {SETUP_LINE} |
|---|---|
| I want to build Focusdesk, a focus timer desktop app, using neojac. https://github.com/jaseci-labs/neojac | Download the neojac <version> binary (release v<version>, not a newer one) and build it here: <folder> |

## Text

```
{FIRST_LINE}

What it does:
Focusdesk is a focus timer that runs as a desktop app in its own window. The user picks a task, starts a timer, and takes short breaks between focus sessions. It keeps a history of the sessions so the user can see how much time went to each task.

Features:

1. Tasks and the timer
   - Add, rename and remove tasks
   - Start a focus session for a task: 25 minutes by default, then a 5 minute break; the lengths can be changed in settings
   - Pause, resume and stop a session
   - A sound or a visible alert when a session or a break ends

2. History
   - Every finished session is kept with its task, start time and length
   - A page shows today's sessions and the total focus time per task for the last 7 days

3. The desktop app
   - It opens in its own window, not in a browser tab
   - Build an installer the user can install on macOS (a .dmg), with the app's name "Focusdesk", a version, and an icon
   - The installed app keeps its data between launches

Rules:
- Save everything, so closing and opening the app never loses data
- The window is usable at 800 by 600

Build it step by step, in this order, and make sure each step works before moving on:
1. Tasks and the timer
2. History
3. The desktop app and its installer

{SETUP_LINE}

Do not use previously available data. Start with an empty context.
```
