import from .stops { Stop }
import from .links { Link }

def connect(a: Stop, b: Stop, minutes: int) {
    a +>:Link(minutes=minutes):+> b;
}

walker Reach {
    has visited: set[str] = set();
    has results: list[Stop] = [];

    can traverse with Stop entry {
        if here.name in self.visited {
            return;
        }
        self.visited.add(here.name);
        if len(self.visited) > 1 {
            self.results.append(here);
        }
        visit [here ->:Link:->];
    }
}

def reachable(start: Stop) -> list[str] {
    w = start spawn Reach();
    return sorted([s.name for s in w.results]);
}

def max_zone(start: Stop) -> int {
    w = start spawn Reach();
    zones = [start.zone] + [s.zone for s in w.results];
    return max(zones);
}

def travel_time(path: list[Stop]) -> int {
    total = 0;
    for i in range(len(path) - 1) {
        a = path[i];
        b = path[i + 1];
        edges = [edge a ->:Link:-> b];
        if len(edges) == 0 {
            raise ValueError(f"No direct link from {a.name} to {b.name}");
        }
        total += edges[0].minutes;
    }
    return total;
}
