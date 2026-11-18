Build a word tally in Jac, split over two files.

Files and names (hidden tests import them from these paths, run from the project root):

- `counters/tally.jac` (inside a `counters` folder) holds the tally state at module level, shared by
  every module that imports it, and these functions:
  - `def add_words(text: str) -> int`: split `text` on whitespace, lowercase each word, strip any of
    the characters `.,!?;:` from both ends of it, skip words that end up empty, add the rest to the
    tally, and return how many words were added.
  - `def count_of(word: str) -> int`: how many times `word` was added; case-insensitive; 0 if never.
  - `def total() -> int`: number of words added since the last reset.
  - `def distinct() -> int`: number of different words added since the last reset.
  - `def top(n: int) -> list[str]`: the `n` most frequent words, highest count first; words with the
    same count in alphabetical order. Fewer than `n` words known: return all of them.
  - `def reset()`: forget every word.
  - `SAMPLE`: a module-level string constant whose text spans at least three lines (it contains
    newline characters); the demo tallies it.
- `main.jac` at the project root: imports from `counters/tally.jac`, tallies `SAMPLE`, prints the
  total and the top three words. Put the demo under `with entry:__main__ { ... }`.

No code may run at import time apart from declarations. `jac check .` must report no errors and
`jac run main.jac` must run.
