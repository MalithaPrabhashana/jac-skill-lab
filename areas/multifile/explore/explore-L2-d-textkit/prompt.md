Build a small text toolkit package in Jac:
- `textkit/clean.jac`: functions to lowercase text, strip punctuation, and collapse repeated spaces.
- `textkit/count.jac`: functions for word counts (a dictionary of word to count) and the top N words.
- `textkit/__init__.jac`: makes the useful functions available directly from the package, so a caller
  can write an import from `textkit` without naming the inner files.
- `main.jac`: imports only from `textkit` (not from its inner files), cleans a paragraph of text, and
  prints the top five words with their counts.

`jac check .` must report no errors and `jac run main.jac` must run.
