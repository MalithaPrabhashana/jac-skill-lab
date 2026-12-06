node Place {
    has name: str;
}

edge Road: Place --> Place {
    has distance: float;
}

obj PathResult {
    has places: list[str],
        total_distance: float;
}

def:protect add_place(name: str) -> Place | None {
    if not name.strip() { return None; }
    return root ++> Place(name=name.strip());
}

def:protect list_places -> list[Place] {
    return [root -->][?:Place];
}

def:protect add_road(from_id: str, to_id: str, distance: float) -> bool {
    if distance <= 0.0 { return False; }
    from_place: Place | None = None;
    to_place: Place | None = None;
    for p in [root -->][?:Place] {
        if jid(p) == from_id { from_place = p; }
        if jid(p) == to_id { to_place = p; }
    }
    if from_place is None or to_place is None { return False; }
    from_place +>:Road(distance=distance):+> to_place;
    return True;
}

def:protect get_place(place_id: str) -> Place | None {
    for p in [root -->][?:Place] {
        if jid(p) == place_id { return p; }
    }
    return None;
}

def:protect find_shortest_path(from_id: str, to_id: str) -> PathResult | None {
    all_places: list[Place] = [root -->][?:Place];
    if len(all_places) == 0 { return None; }

    from_place: Place | None = None;
    to_place: Place | None = None;
    for p in all_places {
        if jid(p) == from_id { from_place = p; }
        if jid(p) == to_id { to_place = p; }
    }

    if from_place is None or to_place is None { return None; }
    if from_id == to_id {
        return PathResult(places=[from_place.name], total_distance=0.0);
    }

    distances: dict[str, float] = {};
    previous: dict[str, str | None] = {};
    unvisited: dict[str, Place] = {};

    for p in all_places {
        pid: str = jid(p);
        distances[pid] = 999999.0;
        previous[pid] = None;
        unvisited[pid] = p;
    }

    distances[from_id] = 0.0;

    while len(unvisited) > 0 {
        min_dist: float = 999999.0;
        current_id: str | None = None;
        current_place: Place | None = None;

        for pid in unvisited.keys() {
            if distances[pid] < min_dist {
                min_dist = distances[pid];
                current_id = pid;
                current_place = unvisited[pid];
            }
        }

        if current_id is None or current_place is None { break; }

        if current_id == to_id { break; }

        del unvisited[current_id];

        for neighbor in [current_place ->:Road:->] {
            neighbor_id: str = jid(neighbor);
            if neighbor_id not in unvisited { continue; }
            edges: list[any] = [edge current_place ->:Road:-> neighbor];
            if len(edges) > 0 {
                new_dist: float = distances[current_id] + edges[0].distance;
                if new_dist < distances[neighbor_id] {
                    distances[neighbor_id] = new_dist;
                    previous[neighbor_id] = current_id;
                }
            }
        }
    }

    if distances[to_id] == 999999.0 { return None; }

    path_ids: list[str] = [];
    current_id: str | None = to_id;
    while current_id is not None {
        path_ids.insert(0, current_id);
        current_id = previous[current_id];
    }

    path_names: list[str] = [];
    for pid in path_ids {
        for p in all_places {
            if jid(p) == pid {
                path_names.append(p.name);
                break;
            }
        }
    }

    return PathResult(places=path_names, total_distance=distances[to_id]);
}
