node City {
    has name: str;
}

edge Road: City --> City {
    has distance: float;
}

# Names of cities directly reachable from `city` by a road shorter than `max_length` km.
def reachable_within(city: City, max_length: float) -> list[str] {
    edges = [edge city -->];
    targets = [city -->];
    result: list[str] = [];
    i = 0;
    while i < len(edges) {
        if edges[i].distance < max_length {
            result.append(targets[i].name);
        }
        i += 1;
    }
    return result;
}

walker ReachFinder {
    has budget: float;
    has reports: list[list[str]] = [];

    # Dijkstra-style relaxation done by the walker itself (not via visit),
    # so cycles are handled by the budget bound rather than by abilities state,
    # which would otherwise be shared across branching paths from one walker.
    can find with City entry {
        best: dict[str, float] = {here.name: 0.0};
        frontier: list[City] = [here];
        while len(frontier) > 0 {
            current = frontier.pop(0);
            current_dist = best[current.name];
            edges = [edge current -->];
            targets = [current -->];
            i = 0;
            while i < len(edges) {
                road = edges[i];
                target = targets[i];
                new_dist = current_dist + road.distance;
                if new_dist <= self.budget and (target.name not in best or new_dist < best[target.name]) {
                    best[target.name] = new_dist;
                    frontier.append(target);
                }
                i += 1;
            }
        }
        names = [n for n in best if n != here.name];
        report sorted(names);
    }
}

with entry:__main__ {
    a = City(name="A");
    b = City(name="B");
    c = City(name="C");
    d = City(name="D");
    e = City(name="E");

    root ++> a;
    root ++> b;
    root ++> c;
    root ++> d;
    root ++> e;

    a +>:Road(distance=4.0):+> b;
    b +>:Road(distance=3.0):+> c;
    c +>:Road(distance=2.0):+> a;   # closes a cycle: A -> B -> C -> A
    c +>:Road(distance=2.0):+> d;
    d +>:Road(distance=1.0):+> e;
    e +>:Road(distance=5.0):+> c;   # closes another cycle: C -> D -> E -> C
    b +>:Road(distance=9.0):+> e;

    print("=== Reachability within a distance budget (handles cycles) ===");
    budget = 10.0;
    result = a spawn ReachFinder(budget=budget);
    reached = result.reports[0] if result.reports else [];
    print(f"Cities reachable from A within {budget} km: {reached}");

    print();
    print("=== Cities directly reachable by a short road ===");
    print(f"From C, roads shorter than 3 km lead to: {reachable_within(c, 3.0)}");
    print(f"From B, roads shorter than 5 km lead to: {reachable_within(b, 5.0)}");
    print(f"From E, roads shorter than 4 km lead to: {reachable_within(e, 4.0)}");
}
