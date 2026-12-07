node Place {
    has name: str;
}

node Road {
    has distance: float;
}

def:protect add_place(name: str) -> Place | None {
    if not name.strip() { return None; }
    return root ++> Place(name=name.strip());
}

def:protect add_road(from_id: str, to_id: str, distance: float) -> bool {
    if distance <= 0 { return False; }
    from_node: Place | None = None;
    to_node: Place | None = None;
    for p in [root -->][?:Place] {
        if jid(p) == from_id { from_node = p; }
        if jid(p) == to_id { to_node = p; }
    }
    if from_node is None or to_node is None { return False; }
    road = root ++> Road(distance=distance);
    from_node ++> road;
    road ++> to_node;
    return True;
}

def:protect get_places -> list[Place] {
    return [root -->][?:Place];
}

def:protect get_roads -> list[tuple[str, str, float]] {
    roads: list[tuple[str, str, float]] = [];
    for road in [root -->][?:Road] {
        source_id = None;
        target_id = None;
        roads_to_this = [road <--][?:Place];
        roads_from_this = [road -->][?:Place];
        if len(roads_to_this) > 0 and len(roads_from_this) > 0 {
            source_id = jid(roads_to_this[0]);
            target_id = jid(roads_from_this[0]);
            roads.append((source_id, target_id, road.distance));
        }
    }
    return roads;
}

def:protect find_route(start_id: str, end_id: str) -> list[tuple[str, float]] | None {
    places = get_places();
    place_map: dict[str, Place] = {};
    for p in places {
        place_map[jid(p)] = p;
    }

    if start_id not in place_map or end_id not in place_map {
        return None;
    }

    distances: dict[str, float] = {};
    previous: dict[str, str | None] = {};
    unvisited: set[str] = set();

    for p in places {
        pid = jid(p);
        distances[pid] = 999999.0 if pid != start_id else 0.0;
        previous[pid] = None;
        unvisited.add(pid);
    }

    while len(unvisited) > 0 {
        current: str | None = None;
        min_dist = 999999.0;
        for uid in unvisited {
            if distances[uid] < min_dist {
                min_dist = distances[uid];
                current = uid;
            }
        }

        if current is None or current == end_id {
            break;
        }

        unvisited.remove(current);
        current_node = place_map[current];

        roads = [current_node -->][?:Road];
        for road in roads {
            targets = [road -->][?:Place];
            if len(targets) > 0 {
                target_node = targets[0];
                target_id = jid(target_node);

                if target_id in unvisited {
                    new_dist = distances[current] + road.distance;
                    if new_dist < distances[target_id] {
                        distances[target_id] = new_dist;
                        previous[target_id] = current;
                    }
                }
            }
        }
    }

    if distances[end_id] == 999999.0 {
        return None;
    }

    path: list[str] = [];
    current = end_id;
    while current is not None {
        path.append(current);
        current = previous[current];
    }
    path.reverse();

    result: list[tuple[str, float]] = [];
    for i in range(len(path)) {
        pid = path[i];
        result.append((place_map[pid].name, distances[pid]));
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

def:protect remove_road(from_id: str, to_id: str) -> bool {
    for road in [root -->][?:Road] {
        sources = [road <--][?:Place];
        targets = [road -->][?:Place];
        if len(sources) > 0 and len(targets) > 0 {
            if jid(sources[0]) == from_id and jid(targets[0]) == to_id {
                del road;
                return True;
            }
        }
    }
    return False;
}
