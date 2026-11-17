import from .stops { Stop }
import from .links { Link }

def connect(a: Stop, b: Stop, minutes: int) {
    a +>:Link(minutes=minutes):+> b;
}

walker Reach {
    has visited: set[str] = set();
    has found: list[Stop] = [];

    can travel with Stop entry {
        self.visited.add(here.name);
        for s in [->:Link:->] {
            if s.name not in self.visited {
                self.visited.add(s.name);
                self.found.append(s);
                visit s;
            }
        }
    }
}

def reachable(start: Stop) -> list[str] {
    reach = start spawn Reach();
    return sorted([s.name for s in reach.found]);
}

def max_zone(start: Stop) -> int {
    reach = start spawn Reach();
    best = start.zone;
    for s in reach.found {
        if s.zone > best {
            best = s.zone;
        }
    }
    return best;
}

def travel_time(path: list[Stop]) -> int {
    total = 0;
    i = 0;
    while i < len(path) - 1 {
        a = path[i];
        b = path[i + 1];
        edges = [edge a ->:Link:-> b];
        if len(edges) == 0 {
            raise ValueError(f"No direct Link from {a.name} to {b.name}");
        }
        total += edges[0].minutes;
        i += 1;
    }
    return total;
}
