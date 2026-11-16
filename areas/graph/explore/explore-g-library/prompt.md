Build a small library system in Jac using its graph features (nodes, edges, walkers).
- Books and members are nodes. A member borrowing a book is an edge that stores the day it was borrowed.
- A walker lists every book a given member currently has.
- A walker finds all overdue loans across the library, given today's day number and a 14-day limit.
- Returning a book removes the borrow edge.

Write everything in `main.jac` in the current directory. `jac run main.jac` must run without
errors and print a short demo showing each requirement working. Use the `jac` command on PATH.
You are done when `jac check main.jac` reports no errors and `jac run main.jac` works.
