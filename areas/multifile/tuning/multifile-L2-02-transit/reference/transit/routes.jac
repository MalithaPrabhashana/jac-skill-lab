import from transit.stops { Stop }
import from transit.links { Link }

def connect(a: Stop, b: Stop, minutes: int) {
    a +>:Link(minutes=minutes):+> b;
}

walker Reach {
    has seen: list[Stop] = [];

    can step with Stop entry {
        if here in self.seen {
            return;
        }
        self.seen.append(here);
        visit [here ->:Link:->];
    }
}

def _reached(start: Stop) -> list[Stop] {
    w = Reach();
    start spawn w;
    return [s for s in w.seen if s != start];
}

def reachable(start: Stop) -> list[str] {
    return sorted({s.name for s in _reached(start)});
}

def max_zone(start: Stop) -> int {
    best = start.zone;
    for s in _reached(start) {
        best = max(best, s.zone);
    }
    return best;
}

def travel_time(path: list[Stop]) -> int {
    total = 0;
    for i in range(len(path) - 1) {
        a = path[i];
        b = path[i + 1];
        links = [edge a ->:Link:-> b];
        if not links {
            raise ValueError(f"no link from {a.name} to {b.name}");
        }
        total += links[0].minutes;
    }
    return total;
}
