import from .stops { Stop }
import from .links { Link }

def connect(a: Stop, b: Stop, minutes: int) {
    a +>:Link(minutes=minutes):+> b;
}

walker Reach {
    has visited: set[str] = set();
    has found: list[str] = [];
    has best_zone: int = -1;
    has first: bool = True;

    can step with Stop entry {
        if here.name in self.visited {
            disengage;
        }
        self.visited.add(here.name);
        if here.zone > self.best_zone {
            self.best_zone = here.zone;
        }
        if not self.first {
            self.found.append(here.name);
        }
        self.first = False;
        visit [->:Link:->];
    }
}

def reachable(start: Stop) -> list[str] {
    w = Reach() spawn start;
    return sorted(w.found);
}

def max_zone(start: Stop) -> int {
    w = Reach() spawn start;
    return w.best_zone;
}

def travel_time(path: list[Stop]) -> int {
    total = 0;
    for i in range(len(path) - 1) {
        a = path[i];
        b = path[i + 1];
        edges = [edge a ->:Link:-> b];
        if len(edges) == 0 {
            raise ValueError(f"no link from {a.name} to {b.name}");
        }
        total += edges[0].minutes;
    }
    return total;
}
