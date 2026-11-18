Build a small metro map in Jac, using nodes, edges and a walker, split over files:
- `graph/stations.jac`: `node Station` with a name and a zone number.
- `graph/lines.jac`: `edge Track` with a travel time in minutes.
- `walkers/explore.jac`: a walker that starts at a station and collects every station reachable by
  `Track` edges (the map has loops), with the total number of stations it found.
- `main.jac`: builds a map of at least six stations with a loop, spawns the walker from one station,
  and prints the stations it reached.

`jac check .` must report no errors and `jac run main.jac` must run.
