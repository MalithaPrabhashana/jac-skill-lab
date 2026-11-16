Model project tasks with dependencies in Jac using nodes, edges and walkers.
- Tasks are nodes; a "depends on" edge goes from a task to each task it needs first.
- A function returns an order in which all tasks can be done (every dependency before the task).
- A walker detects whether the dependencies contain a cycle and reports the tasks on it.
- Marking a task done is a field on the node; a function lists tasks that are ready (all dependencies done).

Write everything in `main.jac` in the current directory. `jac run main.jac` must run without
errors and print a short demo showing each requirement working. Use the `jac` command on PATH.
You are done when `jac check main.jac` reports no errors and `jac run main.jac` works.
