node Place {
    has name: str;
}

edge Road: Place --> Place {
    has distance: float;
}

def:protect add_place(name: str) -> Place | None {
    if not name.strip() { return None; }
    for p in [root -->][?:Place] {
        if p.name == name.strip() { return None; }
    }
    return root ++> Place(name=name.strip());
}

def:protect list_places -> list[Place] {
    result: list[Place] = [];
    for node in [root -->] {
        result.append(node);
    }
    return result;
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
    places = list_places();
    from_place: Place | None = None;
    to_place: Place | None = None;

    for p in places {
        if jid(p) == from_id { from_place = p; }
        if jid(p) == to_id { to_place = p; }
    }

    if from_place is None or to_place is None { return False; }
    if distance <= 0 { return False; }

    from_place +>:Road(distance=distance):+> to_place;
    return True;
}


def:protect remove_road(from_id: str, to_id: str) -> bool {
    places = list_places();
    from_place: Place | None = None;
    to_place: Place | None = None;

    for p in places {
        if jid(p) == from_id { from_place = p; }
        if jid(p) == to_id { to_place = p; }
    }

    if from_place is None or to_place is None { return False; }

    del [edge from_place ->:Road:-> to_place];
    return True;
}

def:protect get_roads(from_id: str) -> list[tuple[str, str, float]] {
    places = list_places();
    from_place: Place | None = None;

    for p in places {
        if jid(p) == from_id { from_place = p; }
    }

    if from_place is None { return []; }

    result: list[tuple[str, str, float]] = [];
    neighbors = [from_place ->:Road:->];
    for to_place in neighbors {
        distance: float = 0.0;
        for e in [edge from_place ->:Road:-> to_place] {
            distance = e.distance;
            break;
        }
        result.append((from_id, jid(to_place), distance));
    }
    return result;
}

def:protect shortest_path(start_id: str, end_id: str) -> tuple[list[str], float] | None {
    places = list_places();

    if not places { return None; }

    distances: dict[str, float] = {};
    previous: dict[str, str | None] = {};
    unvisited: list[str] = [];

    for p in places {
        pid = jid(p);
        distances[pid] = 999999.0 if pid != start_id else 0.0;
        previous[pid] = None;
        unvisited.append(pid);
    }

    while len(unvisited) > 0 {
        current_id: str = "";
        min_dist: float = 999999.0;
        for uid in unvisited {
            if distances[uid] < min_dist {
                min_dist = distances[uid];
                current_id = uid;
            }
        }

        if min_dist == 999999.0 { break; }

        unvisited.remove(current_id);

        roads = get_roads(current_id);
        for road_tuple in roads {
            to_id = road_tuple[1];
            dist = road_tuple[2];
            if to_id in unvisited {
                alt_dist = distances[current_id] + dist;
                if alt_dist < distances[to_id] {
                    distances[to_id] = alt_dist;
                    previous[to_id] = current_id;
                }
            }
        }
    }

    if distances[end_id] == 999999.0 {
        return None;
    }

    path: list[str] = [];
    current: str | None = end_id;
    while current is not None {
        path.insert(0, current);
        current = previous[current];
    }

    return (path, distances[end_id]);
}
