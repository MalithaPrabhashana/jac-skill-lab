import from .stops { Stop }
import from .links { Link }

def connect(a: Stop, b: Stop, minutes: int) {
    a +>:Link(minutes=minutes):+> b;
}

walker Reach {
    has start_node: Stop | None = None;
    has visited: list[Stop] = [];

    can start with Stop entry {
        if self.start_node is None {
            self.start_node = here;
        }
        if here in self.visited {
            skip;
        }
        self.visited.append(here);
        visit [here ->:Link:->];
    }
}

def reachable(start: Stop) -> list[str] {
    w = Reach() spawn start;
    names: list[str] = [];
    for n in w.visited {
        if n != start and n.name not in names {
            names.append(n.name);
        }
    }
    names.sort();
    return names;
}

def max_zone(start: Stop) -> int {
    w = Reach() spawn start;
    best: int = start.zone;
    for n in w.visited {
        if n.zone > best {
            best = n.zone;
        }
    }
    return best;
}

def travel_time(path: list[Stop]) -> int {
    total: int = 0;
    i: int = 0;
    while i < len(path) - 1 {
        a = path[i];
        b = path[i + 1];
        edges = [edge a ->:Link:-> b];
        if len(edges) == 0 {
            raise ValueError(f"no direct Link from {a.name} to {b.name}");
        }
        total += edges[0].minutes;
        i += 1;
    }
    return total;
}
