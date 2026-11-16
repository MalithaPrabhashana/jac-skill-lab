Model a company org chart in Jac using nodes, edges and walkers.
- Employees are nodes; a "manages" edge goes from a manager to each direct report.
- A walker computes the total team size under any employee (all levels below, not counting them).
- A function returns the chain of command from an employee up to the CEO, by following edges backwards.
- Moving an employee to a new manager replaces their old "manages" edge.

Write everything in `main.jac` in the current directory. `jac run main.jac` must run without
errors and print a short demo showing each requirement working. Use the `jac` command on PATH.
You are done when `jac check main.jac` reports no errors and `jac run main.jac` works.
