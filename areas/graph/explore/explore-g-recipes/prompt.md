Model recipes in Jac using nodes, edges and walkers.
- Recipes and ingredients are nodes. A recipe "needs" an ingredient through an edge that stores the quantity in grams.
- The pantry is a dict of ingredient name to grams available.
- A walker visits all recipes and reports which ones can be made from the pantry.
- A function lists the ingredients a recipe needs more than 100 g of, using an edge filter on the quantity.

Write everything in `main.jac` in the current directory. `jac run main.jac` must run without
errors and print a short demo showing each requirement working. Use the `jac` command on PATH.
You are done when `jac check main.jac` reports no errors and `jac run main.jac` works.
