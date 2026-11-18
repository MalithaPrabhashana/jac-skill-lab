Build a warehouse stock tracker in Jac using a graph, organised into several packages:
- `domain/nodes.jac`: `node Warehouse`, `node Shelf`, `node Product` (with a stock count and a
  minimum level).
- `domain/edges.jac`: `edge Holds` (warehouse to shelf) and `edge Stocks` (shelf to product, with a
  quantity).
- `data/seed.jac`: a function that builds a warehouse with a few shelves and products and returns the
  warehouse node.
- `walkers/audit.jac`: a walker that visits every shelf and product under a warehouse and collects
  products below their minimum level.
- `walkers/restock.jac`: a walker that raises every low product to its minimum level and counts how many
  it changed.
- `util/fmt.jac`: formatting helpers for printing a product line and a report.
- `main.jac`: seeds the warehouse, runs the audit, prints the low products, restocks, audits again,
  and prints that nothing is low any more.

`jac check .` must report no errors and `jac run main.jac` must run.
