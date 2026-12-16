# Tidepool

A small arcade game in Jac, built with neojac 0.6.15. You are a small fish in a tide pool:
eat the falling food to grow, keep away from the jellyfish, and grow big enough for the tide
to bring in the next level. Get through level 5 to win.

## Controls

| Key | Does |
|---|---|
| Arrows or WASD | Swim. The fish speeds up while a key is held and slows when it is let go |
| Enter | Start; confirm a high-score name; back to the title from the end screen |
| P | Pause and resume |
| Letters, Backspace | Type the 3-letter name for a new high score |

## Run it

```sh
neojac run tidepool     # the desktop program, in a 960x640 window
neojac dev page         # the same game as a web page, at the address it prints
neojac test             # the rules' tests, with no window
neojac build            # both, into dist/
```

High scores (the best 5, with name and date) are kept in `~/.tidepool_scores` on a desktop,
or in the file `TIDEPOOL_SCORES` names, and in the browser's `localStorage` in the page.

## Layout

- `rules/`: what the game is. The fish (`fish`), food and jellyfish (`critters`), the five
  levels' tuning (`tune`), the high-score table (`scores`), and the game's state and phases
  (`game`). Nothing here imports raylib; the tests in `rules/test/` drive it with made-up key
  presses.
- `screen/`: drawing, in shapes only. The pool and what swims in it (`draw`), the HUD and the
  title, pause, name, game over and win screens (`hud`).
- `main.jac`: the window, the keys and the 60 fps loop. The desktop program and the page both
  run it.
- `front.jac`: the web page that hosts the game and keeps its scores in `localStorage`.
