Build a tiny dice game in Jac with this layout:
- `game/dice.jac`: an `enum Face` for the six faces of a die and a function that turns a list of
  integers (1 to 6) into a list of `Face` values, plus a function that scores a roll: three of a kind
  scores 100 times the face number, otherwise the sum of the faces.
- `main.jac`: imports from `game/dice.jac`, scores a few fixed rolls (no randomness), and prints them.

`jac check .` must report no errors and `jac run main.jac` must run and print the scores.
