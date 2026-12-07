node Place {
    has name: str;
}

node Road {
    has from_id: str;
    has to_id: str;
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
    from_place: Place | None = None;
    to_place: Place | None = None;

    for p in [root -->][?:Place] {
        if jid(p) == from_id { from_place = p; }
        if jid(p) == to_id { to_place = p; }
    }

    if from_place is None or to_place is None or distance <= 0 { return False; }

    for r in [root -->][?:Road] {
        if r.from_id == from_id and r.to_id == to_id { return False; }
    }

    root ++> Road(from_id=from_id, to_id=to_id, distance=distance);
    return True;
}

def:protect list_roads -> list[Road] {
    return [root -->][?:Road];
}

def:protect remove_road(from_id: str, to_id: str) -> bool {
    for r in [root -->][?:Road] {
        if r.from_id == from_id and r.to_id == to_id {
            del r;
            return True;
        }
    }
    return False;
}

obj PathResult {
    has path: list[str] = [];
    has distance: float = 0.0;
    has found: bool = False;
}

def:protect find_shortest_path(start_id: str, end_id: str) -> PathResult {
    result = PathResult();
    start: Place | None = None;
    end: Place | None = None;
    places: dict[str, Place] = {};
    edges_map: dict[str, list[any]] = {};

    for p in [root -->][?:Place] {
        pid = jid(p);
        places[pid] = p;
        edges_map[pid] = [];
        if pid == start_id { start = p; }
        if pid == end_id { end = p; }
    }

    if start is None or end is None { return result; }

    for road in [root -->][?:Road] {
        edges_map[road.from_id].append([road.to_id, road.distance]);
    }

    distances: dict[str, float] = {};
    previous: dict[str, str] = {};
    unvisited: set[str] = set();

    for pid in places.keys() {
        distances[pid] = 999999.0;
        unvisited.add(pid);
    }

    distances[start_id] = 0.0;

    while len(unvisited) > 0 {
        current_id: str | None = None;
        min_dist: float = 999999.0;

        for uid in unvisited {
            if distances[uid] < min_dist {
                min_dist = distances[uid];
                current_id = uid;
            }
        }

        if current_id is None or min_dist == 999999.0 { return result; }
        if current_id == end_id { break; }

        unvisited.remove(current_id);

        if current_id in edges_map {
            for neighbor in edges_map[current_id] {
                target_id = neighbor[0];
                edge_dist = neighbor[1];
                if target_id in unvisited {
                    new_dist = distances[current_id] + edge_dist;
                    if new_dist < distances[target_id] {
                        distances[target_id] = new_dist;
                        previous[target_id] = current_id;
                    }
                }
            }
        }
    }

    if end_id not in distances or distances[end_id] == 999999.0 { return result; }

    path_ids: list[str] = [];
    current_id: str = end_id;

    path_ids.insert(0, current_id);
    while current_id != start_id and current_id in previous {
        current_id = previous[current_id];
        path_ids.insert(0, current_id);
    }

    path: list[str] = [];
    for pid in path_ids {
        if pid in places {
            path.append(places[pid].name);
        }
    }

    result.path = path;
    result.distance = distances[end_id];
    result.found = True;
    return result;
}
