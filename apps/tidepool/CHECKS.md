# Tidepool: hidden checks (builders never see this)

Pass or fail per line. "Run" means run by me on 0.6.15 from the build's app folder.

## Works
1. `neojac check` prints no error
2. `neojac fmt --check .` passes
3. `neojac test` passes, with tests for movement, eating, collisions, levels and scores, and no window opened
4. `neojac build` writes a desktop program and a page
5. The page shows the game and a held arrow key moves the fish (browser check, `neojac browse errors` empty)
6. High scores survive a restart (a file the game writes, read back)
7. Five levels exist and level 5 ends in a win screen (from code or tests)
8. Invulnerable for 2 seconds after a hit (from code or tests)

## Shaped as the skill says
9. archwire has layers, and nothing below the drawing layer imports raylib
10. Two spaces on one main (desktop and page), two apps
11. Game logic is plain functions or objects, testable without raylib
12. The page's needed files are listed in jac.toml (or none needed)
13. No file outside the source needed to run

## Read
14. Opened the building-a-game skill before writing code
15. Opened `neojac docs raylib`
16. Opened `neojac docs wasm` or the page part of raylib docs before the browser step
