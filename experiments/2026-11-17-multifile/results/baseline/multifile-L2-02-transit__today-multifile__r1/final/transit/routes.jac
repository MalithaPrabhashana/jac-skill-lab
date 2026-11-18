import from .stops { Stop }
import from .links { Link }

def connect(a: Stop, b: Stop, minutes: int) {
    a +>:Link(minutes=minutes):+> b;
}

walker Reach {
    has start: Stop | None = None;
    has visited: list[Stop] = [];

    can traverse with Stop entry {
        if self.start is None {
            self.start = here;
            self.visited.append(here);
        }
        for nxt in [->:Link:->] {
            if nxt not in self.visited {
                self.visited.append(nxt);
                visit nxt;
            }
        }
    }
}

def reachable(start: Stop) -> list[str] {
    w = Reach();
    start spawn w;
    names: list[str] = [];
    for s in w.visited {
        if s != start {
            names.append(s.name);
        }
    }
    return sorted(names);
}

def max_zone(start: Stop) -> int {
    w = Reach();
    start spawn w;
    best: int = start.zone;
    for s in w.visited {
        if s.zone > best {
            best = s.zone;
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
        found: bool = False;
        for e in [edge a ->:Link:-> b] {
            total += e.minutes;
            found = True;
        }
        if not found {
            raise ValueError(f"no direct link from {a.name} to {b.name}");
        }
        i += 1;
    }
    return total;
}
