Model a road network in Jac using nodes, edges and walkers.
- Cities are nodes; roads are edges with a distance in km. Roads are one-way.
- A walker starting at a city finds every city reachable within a given total distance budget.
  The network can contain cycles.
- A function returns the names of cities directly reachable from a city by roads shorter than a given length.

Write everything in `main.jac` in the current directory. `jac run main.jac` must run without
errors and print a short demo showing each requirement working. Use the `jac` command on PATH.
You are done when `jac check main.jac` reports no errors and `jac run main.jac` works.
