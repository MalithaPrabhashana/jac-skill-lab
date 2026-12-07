node Place {
    has name: str;
}

node Road {
    has from_id: str,
        to_id: str,
        distance: float;
}

def:protect add_place(name: str) -> Place | None {
    if not name.strip() { return None; }
    return root ++> Place(name=name.strip());
}

def:protect list_places -> list[Place] {
    return [root -->][?:Place];
}

def:protect remove_place(place_id: str) -> bool {
    for p in [root -->][?:Place] {
        if jid(p) == place_id {
            del p;
            return True;
        }
    }
    return False;
}

def:protect add_road(from_id: str, to_id: str, distance: float) -> bool {
    places = [root -->][?:Place];
    from_found: bool = False;
    to_found: bool = False;
    for p in places {
        if jid(p) == from_id { from_found = True; }
        if jid(p) == to_id { to_found = True; }
    }
    if not from_found or not to_found or distance <= 0 { return False; }
    root ++> Road(from_id=from_id, to_id=to_id, distance=distance);
    root ++> Road(from_id=to_id, to_id=from_id, distance=distance);
    return True;
}

def:protect list_roads -> list[tuple[str, str, float]] {
    has roads: list[tuple[str, str, float]] = [];
    for r in [root -->][?:Road] {
        roads.append((r.from_id, r.to_id, r.distance));
    }
    return roads;
}

def:protect find_shortest_path(start_id: str, end_id: str) -> tuple[list[str], float] {
    places = [root -->][?:Place];
    roads = [root -->][?:Road];
    distances: dict[str, float] = {};
    previous: dict[str, str | None] = {};
    unvisited: set[str] = set();

    for p in places {
        pid = jid(p);
        distances[pid] = float('inf');
        previous[pid] = None;
        unvisited.add(pid);
    }

    if start_id not in distances or end_id not in distances { return ([], 0.0); }

    distances[start_id] = 0.0;

    while len(unvisited) > 0 {
        current: str | None = None;
        min_dist = float('inf');
        for uid in unvisited {
            if distances[uid] < min_dist {
                min_dist = distances[uid];
                current = uid;
            }
        }

        if current is None or distances[current] == float('inf') { break; }
        if current == end_id { break; }

        unvisited.remove(current);

        for r in roads {
            if r.from_id == current and r.to_id in unvisited {
                neighbor_id = r.to_id;
                alt = distances[current] + r.distance;
                if alt < distances[neighbor_id] {
                    distances[neighbor_id] = alt;
                    previous[neighbor_id] = current;
                }
            }
        }
    }

    path: list[str] = [];
    current_node: str | None = end_id;
    while current_node is not None {
        path.insert(0, current_node);
        current_node = previous[current_node];
    }

    if len(path) == 0 or path[0] != start_id { return ([], 0.0); }

    return (path, distances[end_id]);
}
