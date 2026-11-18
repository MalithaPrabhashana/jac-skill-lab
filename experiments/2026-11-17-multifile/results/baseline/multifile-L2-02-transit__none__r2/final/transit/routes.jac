import from transit.stops { Stop }
import from transit.links { Link }

def connect(a: Stop, b: Stop, minutes: int) {
    a +>:Link(minutes=minutes):+> b;
}

walker Reach {
    has visited: list[Stop] = [];
    has found: list[Stop] = [];

    can travel with Stop entry {
        for nxt in [->:Link:->] {
            if nxt not in self.visited {
                self.visited.append(nxt);
                self.found.append(nxt);
                visit nxt;
            }
        }
    }
}

def reachable(start: Stop) -> list[str] {
    r = Reach();
    r.visited = [start];
    start spawn r;
    names = [];
    for s in r.found {
        names.append(s.name);
    }
    return sorted(names);
}

def max_zone(start: Stop) -> int {
    r = Reach();
    r.visited = [start];
    start spawn r;
    best = start.zone;
    for s in r.found {
        if s.zone > best {
            best = s.zone;
        }
    }
    return best;
}

def travel_time(path: list[Stop]) -> int {
    total = 0;
    for i in range(len(path) - 1) {
        a = path[i];
        b = path[i + 1];
        edges = [edge a ->:Link:-> b];
        if len(edges) == 0 {
            raise ValueError(f"no direct Link from {a.name} to {b.name}");
        }
        total += edges[0].minutes;
    }
    return total;
}
