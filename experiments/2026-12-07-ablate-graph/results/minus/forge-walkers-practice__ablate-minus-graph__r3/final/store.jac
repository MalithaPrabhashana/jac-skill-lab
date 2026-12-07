node Place {
    has name: str;
}

node Connection {
    has from_place: Place;
    has to_place: Place;
    has distance: float;
}

def:protect add_place(name: str) -> Place | None {
    if not name.strip() { return None; }
    for p in [root -->][?:Place] {
        if p.name.lower() == name.strip().lower() { return None; }
    }
    return root ++> Place(name=name.strip());
}

def:protect list_places -> list[Place] {
    return [root -->][?:Place];
}

def:protect add_road(from_id: str, to_id: str, distance: float) -> bool {
    if distance <= 0 { return False; }
    from_place: Place | None = None;
    to_place: Place | None = None;

    for p in [root -->][?:Place] {
        if jid(p) == from_id { from_place = p; }
        if jid(p) == to_id { to_place = p; }
    }

    if from_place is None or to_place is None { return False; }

    for c in [root -->][?:Connection] {
        if jid(c.from_place) == from_id and jid(c.to_place) == to_id { return False; }
    }

    root ++> Connection(from_place=from_place, to_place=to_place, distance=distance);
    return True;
}

def:protect list_roads -> list[tuple[str, str, float]] {
    roads: list[tuple[str, str, float]] = [];
    for c in [root -->][?:Connection] {
        roads.append((jid(c.from_place), jid(c.to_place), c.distance));
    }
    return roads;
}

def:protect get_place(place_id: str) -> Place | None {
    for p in [root -->][?:Place] {
        if jid(p) == place_id { return p; }
    }
    return None;
}

def:protect get_connections_from(place_id: str) -> list[tuple[str, float]] {
    result: list[tuple[str, float]] = [];
    for c in [root -->][?:Connection] {
        if jid(c.from_place) == place_id {
            result.append((jid(c.to_place), c.distance));
        }
    }
    return result;
}

def:protect find_shortest_path(start_id: str, end_id: str) -> list[str] | None {
    start: Place | None = None;
    end: Place | None = None;

    for p in [root -->][?:Place] {
        if jid(p) == start_id { start = p; }
        if jid(p) == end_id { end = p; }
    }

    if start is None or end is None { return None; }
    if start_id == end_id { return [start_id]; }

    places: list[Place] = [root -->][?:Place];
    distances: dict[str, float] = {};
    previous: dict[str, str] = {};
    unvisited: set[str] = set();

    for p in places {
        pid: str = jid(p);
        distances[pid] = float('inf');
        unvisited.add(pid);
    }
    distances[start_id] = 0.0;

    while len(unvisited) > 0 {
        current_id: str | None = None;
        min_dist: float = float('inf');

        for uid in unvisited {
            if distances[uid] < min_dist {
                min_dist = distances[uid];
                current_id = uid;
            }
        }

        if current_id is None or min_dist == float('inf') { return None; }
        if current_id == end_id { break; }

        connections = get_connections_from(current_id);
        for i in range(len(connections)) {
            neighbor_id: str = connections[i][0];
            dist: float = connections[i][1];
            if neighbor_id not in unvisited { continue; }

            alt: float = distances[current_id] + dist;
            if alt < distances[neighbor_id] {
                distances[neighbor_id] = alt;
                previous[neighbor_id] = current_id;
            }
        }

        unvisited.remove(current_id);
    }

    path: list[str] = [];
    current_id: str = end_id;

    while current_id in previous {
        path.insert(0, current_id);
        current_id = previous[current_id];
    }
    path.insert(0, start_id);

    return path;
}

def:protect get_path_distance(path: list[str]) -> float {
    total: float = 0.0;
    for i in range(len(path) - 1) {
        from_id: str = path[i];
        to_id: str = path[i + 1];

        connections = get_connections_from(from_id);
        for j in range(len(connections)) {
            if connections[j][0] == to_id {
                total = total + connections[j][1];
                break;
            }
        }
    }
    return total;
}

def:protect remove_place(place_id: str) -> bool {
    for p in [root -->][?:Place] {
        if jid(p) == place_id {
            for c in [root -->][?:Connection] {
                if jid(c.from_place) == place_id or jid(c.to_place) == place_id {
                    del c;
                }
            }
            del p;
            return True;
        }
    }
    return False;
}

def:protect remove_road(from_id: str, to_id: str) -> bool {
    for c in [root -->][?:Connection] {
        if jid(c.from_place) == from_id and jid(c.to_place) == to_id {
            del c;
            return True;
        }
    }
    return False;
}
