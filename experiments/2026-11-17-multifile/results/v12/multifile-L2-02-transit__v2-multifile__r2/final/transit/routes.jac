import from .stops { Stop }
import from .links { Link }

def connect(a: Stop, b: Stop, minutes: int) {
    a +>:Link(minutes=minutes):+> b;
}

walker Reach {
    has visited: set[Stop] = set();
    has stops: list[Stop] = [];

    can traverse with Stop entry {
        if here in self.visited {
            disengage;
        }
        self.visited.add(here);
        if len(self.visited) > 1 {
            self.stops.append(here);
        }
        visit [->:Link:->];
    }
}

def reachable(start: Stop) -> list[str] {
    w = start spawn Reach();
    return sorted([s.name for s in w.stops]);
}

def max_zone(start: Stop) -> int {
    w = start spawn Reach();
    best = start.zone;
    for s in w.stops {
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
        links = [edge a ->:Link:-> b];
        if len(links) == 0 {
            raise ValueError(f"No link from {a.name} to {b.name}");
        }
        total += links[0].minutes;
    }
    return total;
}
