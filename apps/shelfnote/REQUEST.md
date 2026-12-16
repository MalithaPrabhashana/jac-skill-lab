# Shelfnote: the build request

Draft 1, 2026-12-16. Scouting app for desktop apps beyond one window and an installer (library/webwindow menus, drops, several windows, recent items, window position; apps/hosts desktop apps). Same layout as the other requests; only the two marked lines change.

| {FIRST_LINE} | {SETUP_LINE} |
|---|---|
| I want to build Shelfnote, a notes desktop app, using neojac. https://github.com/jaseci-labs/neojac | Download the neojac <version> binary (release v<version>, not a newer one) and build it here: <folder> |

## Text

```
{FIRST_LINE}

What it does:
Shelfnote keeps short notes on shelves (like folders). It is a desktop app with its own windows and menus, not a page in a browser. Files can be dropped onto a note to attach them.

Features:

1. Shelves and notes
   - Create, rename and delete shelves
   - Create, edit and delete notes; a note has a title, a text and the time it was last changed
   - Move a note to another shelf
   - Search notes by words in the title or text

2. Windows
   - The main window shows the shelves on the left and the notes of the chosen shelf on the right
   - Opening a note opens it in a window of its own, so several notes can be open side by side
   - Each window remembers its size and place between launches

3. Menus and keys
   - A File menu with New Note (Cmd/Ctrl+N), New Shelf (Cmd/Ctrl+Shift+N) and Close Window (Cmd/Ctrl+W)
   - An Edit menu with Find (Cmd/Ctrl+F), which jumps to the search box
   - An Open Recent menu with the last 5 notes opened

4. Attachments
   - Drop one or more files onto an open note to attach them; they are copied into the app's data, so deleting the original does not lose them
   - The note lists its attachments by name and size; one can be opened in the system's app for it, or removed

Rules:
- Save everything, so closing and opening the app never loses data
- The windows are usable at 800 by 600
- The project has tests that `neojac test` runs, and they do not open a window

Build it step by step, in this order, and make sure each step works before moving on:
1. Shelves and notes, with the tests for them
2. The main window
3. Note windows and remembered window places
4. Menus, keys and Open Recent
5. Attachments

{SETUP_LINE}

Do not use previously available data. Start with an empty context.
```
