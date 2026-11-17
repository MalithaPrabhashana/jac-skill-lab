import from stops { Stop }
import from links { Link }

def connect(a: Stop, b: Stop, minutes: int) {
    a +>:Link:minutes=minutes:+> b;
}

walker Reach {
    has seen: list[Stop] = [];

    can start with Stop entry {
        if here not in self.seen {
            self.seen.append(here);
            visit [->:Link:->];
        }
    }
}

def reachable(start: Stop) -> list[str] {
    reach = Reach();
    start spawn reach;

    names: list[str] = [];
    for s in reach.seen {
        if s != start and s.name not in names {
            names.append(s.name);
        }
    }
    names.sort();
    return names;
}

def max_zone(start: Stop) -> int {
    reach = Reach();
    start spawn reach;

    best = start.zone;
    for s in reach.seen {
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
        links = [edge a ->:Link:-> b];
        if not links {
            raise ValueError(f"no direct link from {a.name} to {b.name}");
        }
        total += links[0].minutes;
        i += 1;
    }
    return total;
}
