import from .stops { Stop }
import from .links { Link }

def connect(a: Stop, b: Stop, minutes: int) {
    a +>:Link(minutes=minutes):+> b;
}

walker Reach {
    has found: set[str] = set();
    has nodes: list[Stop] = [];

    can travel with Stop entry {
        if here.name in self.found {
            disengage;
        }
        self.found.add(here.name);
        self.nodes.append(here);
        visit [here ->:Link:->];
    }
}

def reachable(start: Stop) -> list[str] {
    result = start spawn Reach();
    names = [n.name for n in result.nodes if n.name != start.name];
    return sorted(names);
}

def max_zone(start: Stop) -> int {
    result = start spawn Reach();
    zones = [n.zone for n in result.nodes];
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
