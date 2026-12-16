# Focusdesk

A focus timer that runs as a desktop app in its own window. Pick a task, start a focus session
(25 minutes by default), then take a short break (5 minutes by default). Every finished session is
kept, and the History tab shows today's sessions and the focus time per task over the last 7 days.

Built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.

## Using it

- **Timer tab.** Add tasks on the left. Click ▶ on a task (or select it and press *Start focus*) to
  start a session. While it runs you can *Pause*, *Resume* or *Stop* it; during a break, *Skip break*.
  Rename a task with ✎ (Enter saves, Escape cancels) and remove it with ✕.
- **End of a session or a break.** A chime plays (if sound is on) and a banner shows at the top of the
  window. When a break is over, the banner offers *Start next session*. The window title shows the
  countdown too.
- **History tab.** Today's finished sessions, with start time, task and length, and a 7-day table of
  focus time per task and per day. A session that is stopped early is kept with the time actually
  focused, marked "stopped early", if it lasted at least a minute.
- **Settings tab.** Focus and break lengths, and whether to play a sound. New lengths apply from the
  next session.

## Your data

Everything is saved the moment it changes, to one JSON file:

| System | File |
|---|---|
| macOS | `~/Library/Application Support/Focusdesk/focusdesk.json` |
| Windows | `%APPDATA%\Focusdesk\focusdesk.json` |
| Linux | `$XDG_DATA_HOME/focusdesk/focusdesk.json` (`~/.local/share/...`) |

Set `FOCUSDESK_DATA_DIR` to keep it somewhere else. A running session is saved too: close the app
mid-session and it carries on when it opens again. A session that ended while the app was closed is
recorded as finished. A file that cannot be read is moved aside (`focusdesk.json.unreadable-<time>`)
and the app starts empty, so nothing is overwritten.

## Building

The neojac binary is kept at `.tools/neojac` (not committed). Get release v0.6.11 for your platform
from <https://github.com/jaseci-labs/neojac/releases/tag/v0.6.11>.

```sh
neojac check                  # type-check everything, quiet when it is right
neojac test                   # the timer and history rules
neojac run focusdesk          # open the app in its window, installing nothing
neojac build focusdesk        # dist/focusdesk-macos-aarch64.dmg: drag Focusdesk.app to Applications
```

`focusdesk serve [host:port]` (the built program with the argument `serve`) serves the same page to a
browser, at `127.0.0.1:9741` by default, for working on it without a window.

The installer's name, version, identifier and icon are set under `[apps.focusdesk]` in `jac.toml`;
the icon is `art/focusdesk.png`. Without signing credentials the app is signed ad hoc: it opens
on the Mac it was built on, and another Mac asks before it opens it the first time (right-click >
Open). See `neojac docs apps/installing` for signing and notarizing.

## Layout

| File | Holds |
|---|---|
| `focus.jac` | The rules: tasks, the timer's phases, sessions, as plain functions of the current time |
| `svc.jac` | The server the window calls: saving and loading, and the history |
| `main.jac` | The program: shows the window, or serves the page with `serve` |
| `pages/index.jac` | The window's page: tasks, timer, alerts, history, settings |
| `archwire.jac` | Which module runs where, and what each may use |
