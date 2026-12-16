# Focusdesk

A focus timer for the desktop, built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.
Pick a task, start a focus session (25 minutes by default), then take a short break (5 minutes).
Focusdesk keeps every session so you can see where your time went.

- **Timer**: add, rename (hover a task → Rename) and remove tasks; start, pause, resume and stop a
  session. When a session or a break ends, a banner appears, the window title changes and a chime
  plays (the chime can be turned off in Settings).
- **History**: today's sessions with start time and length, and the focus time per task and per
  day over the last 7 days. A session stopped early is kept if it ran for at least a minute.
- **Settings**: focus and break lengths, and the chime.

Everything is saved as it happens, the running timer included, so quitting and reopening loses
nothing.

## Layout

| Path | What it is |
|---|---|
| `archwire.jac` | The spaces and apps: `api` (native server), `site` (pages), apps `web` and `focusdesk` |
| `model.jac` | The types the server and the pages exchange |
| `svc.jac`, `impl/svc.impl.jac` | The server: tasks, settings, the timer and the session log, kept in the graph |
| `svc.test.jac` | Tests of the timer and the history |
| `pages/index.jac`, `ui/*.jac` | The window: task list, timer, history and settings views |
| `styles/app.css` | The style sheet |
| `art/focusdesk.png` | The app icon (1024 px) |

## Commands

The neojac 0.6.11 binary is kept (git-ignored) in `.tools/neojac`.

```sh
.tools/neojac test                     # run the tests
.tools/neojac run focusdesk            # run the desktop app in its window, without installing (same data as the installed app)
JAC_WEB_LISTEN=127.0.0.1:9760 .tools/neojac run web   # the same pages in a browser tab, for development
.tools/neojac build focusdesk          # build the installer: dist/focusdesk-macos-aarch64.dmg
```

## Installing on macOS

Open `dist/focusdesk-macos-aarch64.dmg` and drag **Focusdesk** onto **Applications**. The build is
signed ad hoc, so on a Mac other than the one it was built on, macOS asks before opening it
(right-click → Open the first time).

The installed app keeps its data in `~/Library/Application Support/Focusdesk/`. To keep it
somewhere else, start the app with `JAC_FOCUSDESK_DATA` set to a folder.
