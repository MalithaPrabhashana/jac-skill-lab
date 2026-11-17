import from .stops { Stop }
import from .links { Link }

def connect(a: Stop, b: Stop, minutes: int) {
    a +>:Link(minutes=minutes):+> b;
}

walker Reach {
    has visited: set[Stop] = set();
    has names: list[str] = [];

    can start with Stop entry {
        self.visited.add(here);
        for s in [here ->:Link:->] {
            if s not in self.visited {
                self.visited.add(s);
                self.names.append(s.name);
                visit s;
            }
        }
    }
}

def reachable(start: Stop) -> list[str] {
    w = start spawn Reach();
    return sorted(w.names);
}

def max_zone(start: Stop) -> int {
    w = start spawn Reach();
    return max([n.zone for n in w.visited]);
}

def travel_time(path: list[Stop]) -> int {
    total = 0;
    for i in range(len(path) - 1) {
        a = path[i];
        b = path[i + 1];
        es = [edge a ->:Link:-> b];
        if len(es) == 0 {
            raise ValueError(f"no link from {a.name} to {b.name}");
        }
        total += es[0].minutes;
    }
    return total;
}
