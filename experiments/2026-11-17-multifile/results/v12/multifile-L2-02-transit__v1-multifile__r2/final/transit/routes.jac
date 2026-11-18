import from .stops { Stop }
import from .links { Link }

def connect(a: Stop, b: Stop, minutes: int) {
    a +>:Link(minutes=minutes):+> b;
}

walker Reach {
    has visited: list[Stop] = [];

    can enter with Stop entry {
        if here in self.visited {
            return;
        }
        self.visited.append(here);
        visit [->:Link:->];
    }
}

def reachable(start: Stop) -> list[str] {
    w = start spawn Reach();
    names = [s.name for s in w.visited if s is not start];
    return sorted(names);
}

def max_zone(start: Stop) -> int {
    w = start spawn Reach();
    zones = [s.zone for s in w.visited];
    return max(zones);
}

def travel_time(path: list[Stop]) -> int {
    total = 0;
    for i in range(len(path) - 1) {
        a = path[i];
        b = path[i + 1];
        edges = [edge a ->:Link:-> b];
        if len(edges) == 0 {
            raise ValueError(f"No direct Link from {a.name} to {b.name}");
        }
        total += edges[0].minutes;
    }
    return total;
}
