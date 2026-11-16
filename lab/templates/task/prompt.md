<One sentence: what to build, in Jac.>

Contract (exact names, because hidden tests import them from `main.jac`):
- `<declaration 1>`
- `def <function>(<args>) -> <type>`: <exact behaviour, including edge cases the tests will check>

Write everything in `main.jac`. Keep it free of top-level code that runs on import (use
`with entry:__main__ { ... }` for any demo). `jac check main.jac` must report no errors and
`jac run main.jac` must run. Hidden tests will import these names and check their behaviour.
