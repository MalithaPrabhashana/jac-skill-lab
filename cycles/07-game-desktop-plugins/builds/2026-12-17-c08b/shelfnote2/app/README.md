# Shelfnote

Short notes kept on shelves, in a desktop app of its own windows and menus. Built with neojac 0.6.15.

```sh
neojac run shelfnote        # run it from the project
neojac build shelfnote      # dist/shelfnote-<platform>.dmg (macOS), .deb (Linux) or -setup.exe (Windows)
neojac test                 # the store's tests; they open no window
```

- **Main window:** shelves on the left, the chosen shelf's notes on the right, a search box over all notes.
- **Note windows:** each note opens in a window of its own, saved as it is typed. Each window opens where
  and as large as it was last closed.
- **Menus:** File (New Note ⌘N, New Shelf ⇧⌘N, Show Shelves ⌘1, Close Window ⌘W, Quit), Edit (with Find
  ⌘F), Open Recent (the last five notes opened), View and Window. Ctrl takes the place of ⌘ on Linux and
  Windows.
- **Attachments:** drop files on a note's window to attach copies of them; open or remove them from the
  note.

## Where the data is

One SQLite file, `shelfnote.db`, and the copied attachments under `attachments/`, in:

| Platform | Directory |
|---|---|
| macOS | `~/Library/Application Support/Shelfnote` |
| Linux | `$XDG_DATA_HOME/shelfnote`, else `~/.local/share/shelfnote` |
| Windows | `%APPDATA%\Shelfnote` |

`JAC_SHELFNOTE_DATA` names another directory.

## Layout

| Module | Owns |
|---|---|
| `model.jac` | The types the server and the pages share |
| `store.jac` | Shelves, notes, recent notes and attachments in SQLite (tests: `store.test.jac`) |
| `shell.jac` | The windows, the menus and dropped files; serves the pages on a thread of its own |
| `api.jac` | The calls the pages make |
| `web.jac`, `pages/` | The pages, under the `dom` UI plugin: `/` is the main window, `/note/<id>` a note |
| `main.jac` | The entry |

The pages' calls carry a secret the program makes at launch and gives only in its windows' URLs, so no
page in a browser can call the app's loopback server. `shelfnote --serve 127.0.0.1:<port>` serves the
pages with no window and prints the address with the secret, for looking at them in a browser.
