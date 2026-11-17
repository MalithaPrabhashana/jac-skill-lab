Build a small exam-grading program in Jac, split into a `main.jac` at the project root and one helper module in a `scoring/` folder.

Contract (exact paths and names, because hidden tests import them):

File `scoring/letters.jac` (tests use `import from scoring.letters { Grade, Student, letter_for, honor_roll }`):
- `enum Grade` with exactly the members `A`, `B`, `C`, `D`, `F`.
- `obj Student` with fields `name: str` and `points: int`.
- `def letter_for(points: int) -> Grade`: 90 to 100 is `A`, 80 to 89 is `B`, 70 to 79 is `C`,
  60 to 69 is `D`, 0 to 59 is `F`. Raise `ValueError` if `points` is below 0 or above 100.
- `def honor_roll(students: list[Student]) -> list[str]`: the names of the students whose grade is `A`,
  sorted alphabetically. An empty list gives `[]`.

File `main.jac` (tests use `import from main { tally }`):
- Import what it needs from `scoring/letters.jac`; do not declare its own `Grade` or `Student`.
- `def tally(students: list[Student]) -> dict[Grade, int]`: how many students got each grade. The keys
  are the `Grade` members from `scoring/letters.jac`, and only grades that at least one student got
  appear. An empty list gives `{}`. A student with points out of range makes it raise `ValueError`.
- A short demo under `with entry:__main__ { ... }`. No top-level code may run when another file imports
  `main.jac` or `scoring/letters.jac`.

`jac check .` must report no errors and `jac run main.jac` must run.
