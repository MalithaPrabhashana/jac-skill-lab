import from .stops { Stop }
import from .links { Link }

def connect(a: Stop, b: Stop, minutes: int) {
    a +>:Link(minutes=minutes):+> b;
}

walker Reach {
    has visited: set[str] = set();
    has stops: list[Stop] = [];

    can traverse with Stop entry {
        for stop in [here ->:Link:->] {
            if stop.name not in self.visited {
                self.visited.add(stop.name);
                self.stops.append(stop);
                visit stop;
            }
        }
    }
}

def reachable(start: Stop) -> list[str] {
    walker_obj = Reach(visited={start.name}) spawn start;
    return sorted([stop.name for stop in walker_obj.stops]);
}

def max_zone(start: Stop) -> int {
    walker_obj = Reach(visited={start.name}) spawn start;
    best = start.zone;
    for stop in walker_obj.stops {
        if stop.zone > best {
            best = stop.zone;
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
            raise ValueError(f"no direct Link from {a.name} to {b.name}");
        }
        total += links[0].minutes;
    }
    return total;
}
