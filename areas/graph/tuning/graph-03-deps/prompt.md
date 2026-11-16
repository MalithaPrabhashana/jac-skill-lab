Model project tasks and their dependencies in Jac, using nodes, edges and a walker.

Contract (exact names):
- `node Task` with `name: str` and `done: bool` (default False).
- `edge DependsOn` from a task to a task it needs first, with a field `hard: bool` (default True).
- `def add_dep(a: Task, b: Task, hard: bool = True) -> None`: record that `a` depends on `b`.
- `def hard_deps(t: Task) -> list[str]`: names of the tasks `t` directly depends on through hard
  dependencies only, sorted.
- `def dependents(t: Task) -> list[str]`: names of the tasks that directly depend on `t`
  (hard or soft), sorted.
- `def ready(tasks: list[Task]) -> list[str]`: names of tasks in the list that are not done and whose
  direct dependencies (hard and soft) are all done, sorted.
- `def all_prereqs(t: Task) -> int`: how many distinct tasks `t` depends on, directly or indirectly.
  Must use a walker. Dependencies can contain cycles; never count `t` itself.
- `def drop_soft(t: Task) -> int`: remove `t`'s outgoing soft (non-hard) dependencies and return how many
  were removed. Hard ones stay; dependencies of other tasks are untouched.

Write everything in `main.jac`. `jac check main.jac` must report no errors and `jac run main.jac` must run.
Hidden tests will import these names from `main.jac` and check their behaviour.
