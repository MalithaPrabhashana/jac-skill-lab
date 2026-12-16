# Shelfnote

Short notes on shelves, as a desktop app with its own windows and menus, built with neojac 0.6.15.

```sh
neojac run shelfnote              # the app, in its windows
neojac test                       # the tests; they open no window
neojac run shelfnote -- --serve   # only the server, to look at the pages in a browser
```

- The main window shows the shelves on the left and the chosen shelf's notes on the right.
  Double-click a shelf to rename it. The search box searches every note's title and text.
- A note opens in a window of its own. What is typed is saved as it is typed, and before the
  window closes. Every window opens where it was last closed.
- File: New Note (Cmd/Ctrl+N), New Shelf (Cmd/Ctrl+Shift+N), Open Recent (the last 5 notes
  opened), Close Window (Cmd/Ctrl+W). Edit: Find (Cmd/Ctrl+F) goes to the search box.
- Drop files on a note's window to attach them. They are copied into the app's data.

The data is one SQLite file and an `attachments` folder in the app's data directory:
`.jac/data/shelfnote` in the project, or wherever `JAC_SHELFNOTE_DATA` says.

| Module | Holds |
|---|---|
| `model` | The values the program and its pages pass: shelves, notes, attachments |
| `store` | Keeping them, in SQLite |
| `system` | Opening a kept file in the system's app for it |
| `menus` | The menus every window has |
| `windows` | Serving the pages, the windows, and what they are told |
| `api` | What the pages ask of the program |
| `pages/index`, `pages/note` | The main window, and a note's window |
