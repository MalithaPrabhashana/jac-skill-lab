Build a small request-counter module in Jac.
- `stats.jac` keeps a module-level count of how many requests were recorded and a dictionary of counts
  per path. It has `record(path: str)`, `total() -> int`, `count_for(path: str) -> int` and `reset()`.
- `main.jac` imports `stats.jac`, records a few paths, prints the totals, resets, and prints them again
  to show the reset worked. A second helper file, `report.jac`, also imports `stats.jac` and has a
  function that returns a one-line summary of the current counts; `main.jac` prints that summary too.
  The summary must see the same counts that `main.jac` recorded.

`jac check .` must report no errors and `jac run main.jac` must run.
