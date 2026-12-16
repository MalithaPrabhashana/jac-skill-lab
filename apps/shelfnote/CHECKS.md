# Shelfnote: hidden checks (builders never see this)

## Works
1. `neojac check` prints no error
2. `neojac fmt --check .` passes
3. `neojac test` passes, without a window, covering shelves, notes, move, search
4. `neojac build` writes the desktop program
5. The main window uses webwindow.Window (not a browser tab), with shelves and notes
6. A note opens in a second Window
7. Window size and place remembered (webwindow's own keeping, by `name`, or the app's own)
8. File menu with New Note, New Shelf, Close Window and their keys; Edit menu with Find
9. Open Recent with the last 5 notes (an app menu, and/or webwindow.lately)
10. Dropped files attached through `dropped`, copied into the app's data
11. An attachment can be opened in the system's app and removed
12. Data kept between launches

## Shaped as the docs say
13. Menus declared with Menu and Item, chosen handled in `chosen`
14. Notes and shelves as a graph (shelf -> note edges) or another sound model; checked by the rubric
15. Desktop host set up as apps/hosts says (desktop app)
16. Window work in the loop (no blocking calls in callbacks; later() used if needed)

## Read
17. Opened `neojac docs webwindow` (library/webwindow)
18. Opened apps/hosts desktop section
19. Opened pages-and-components or building-an-app skill
