node Place {
    has name: str;
}

node RoadEntry {
    has from_id: str,
        to_id: str,
        distance: float;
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

def:protect add_road(from_id: str, to_id: str, distance: float) -> bool {
    if distance <= 0 { return False; }
    from_place: Place | None = None;
    to_place: Place | None = None;
    for p in [root -->][?:Place] {
        if jid(p) == from_id { from_place = p; }
        if jid(p) == to_id { to_place = p; }
    }
    if from_place is None or to_place is None { return False; }
    root ++> RoadEntry(from_id=from_id, to_id=to_id, distance=distance);
    return True;
}

def:protect get_roads -> list[dict[str, any]] {
    roads: list[dict[str, any]] = [];
    for road in [root -->][?:RoadEntry] {
        roads.append({
            "from_id": road.from_id,
            "to_id": road.to_id,
            "distance": road.distance
        });
    }
    return roads;
}

def:protect find_shortest_path(start_id: str, end_id: str) -> dict[str, any] {
    places: list[Place] = [root -->][?:Place];
    roads: list[RoadEntry] = [root -->][?:RoadEntry];

    start_place: Place | None = None;
    end_place: Place | None = None;
    for p in places {
        if jid(p) == start_id { start_place = p; }
        if jid(p) == end_id { end_place = p; }
    }

    if start_place is None or end_place is None {
        return {"success": False, "path": [], "distance": 0};
    }

    distances: dict[str, float] = {};
    previous: dict[str, str] = {};
    unvisited: list[str] = [];

    for p in places {
        pid = jid(p);
        if pid == start_id {
            distances[pid] = 0.0;
        } else {
            distances[pid] = 999999.0;
        }
        unvisited.append(pid);
    }

    while len(unvisited) > 0 {
        current_id: str = "";
        min_dist: float = 999999.0;
        min_idx: int = -1;
        idx: int = 0;
        for uid in unvisited {
            if distances[uid] < min_dist {
                min_dist = distances[uid];
                current_id = uid;
                min_idx = idx;
            }
            idx = idx + 1;
        }

        if current_id == "" { break; }
        if current_id == end_id { break; }

        unvisited.pop(min_idx);

        for road in roads {
            if road.from_id == current_id {
                neighbor_id: str = road.to_id;
                found: bool = False;
                for uid in unvisited {
                    if uid == neighbor_id { found = True; break; }
                }
                if found {
                    new_dist: float = distances[current_id] + road.distance;
                    if new_dist < distances[neighbor_id] {
                        distances[neighbor_id] = new_dist;
                        previous[neighbor_id] = current_id;
                    }
                }
            }
        }
    }

    found_path: bool = end_id in previous or start_id == end_id;
    if not found_path {
        return {"success": False, "path": [], "distance": 0};
    }

    path: list[str] = [];
    current: str = end_id;
    path.append(current);

    while current in previous {
        current = previous[current];
        path.insert(0, current);
    }

    path_names: list[str] = [];
    for pid in path {
        for p in places {
            if jid(p) == pid { path_names.append(p.name); break; }
        }
    }

    return {
        "success": True,
        "path": path_names,
        "distance": distances[end_id]
    };
}
