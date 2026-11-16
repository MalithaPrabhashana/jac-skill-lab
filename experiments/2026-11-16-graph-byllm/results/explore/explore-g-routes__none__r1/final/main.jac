node City {
    has name: str;
}

edge Road: City --> City {
    has km: float;
}

def roads_shorter_than(city: City, max_km: float) -> list[str] {
    return [c.name for c in [city ->:Road:km < max_km:->]];
}

walker RangeFinder {
    has budget: float;
    has best: dict[str, float] = {};

    can start with City entry {
        self.best[here.name] = 0.0;
        self.expand(here, 0.0);
    }

    def expand(city: City, cost_so_far: float) {
        targets = [city ->:Road:->];
        edges = [edge city ->:Road:->];
        i = 0;
        for tgt in targets {
            e = edges[i];
            i += 1;
            new_cost = cost_so_far + e.km;
            if new_cost <= self.budget and (tgt.name not in self.best or new_cost < self.best[tgt.name]) {
                self.best[tgt.name] = new_cost;
                self.expand(tgt, new_cost);
            }
        }
    }
}

with entry {
    cities: dict[str, City] = {};
    for name in ["A", "B", "C", "D", "E"] {
        cities[name] = City(name=name);
    }

    roads = [
        ("A", "B", 5.0),
        ("A", "C", 12.0),
        ("B", "C", 4.0),
        ("B", "D", 9.0),
        ("C", "D", 3.0),
        ("D", "A", 20.0),   # closes a cycle: A -> B -> D -> A
        ("D", "E", 2.0),
        ("E", "B", 1.0),    # another cycle: B -> D -> E -> B
    ];
    for (src, dst, km) in roads {
        cities[src] +>:Road(km=km):+> cities[dst];
    }

    print("=== Roads directly reachable from A shorter than 10km ===");
    print(roads_shorter_than(cities["A"], 10.0));

    print("=== Roads directly reachable from B shorter than 6km ===");
    print(roads_shorter_than(cities["B"], 6.0));

    print("=== Cities reachable from A within a 15km budget (graph has cycles) ===");
    result = cities["A"] spawn RangeFinder(budget=15.0);
    for name in sorted(result.best.keys()) {
        print(f"  {name}: {result.best[name]} km");
    }
}
