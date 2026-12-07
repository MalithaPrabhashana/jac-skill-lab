node Place {
    has name: str;
}

edge Road: Place --> Place {
    has distance: float;
}

def:protect add_place(name: str) -> Place | None {
    if not name.strip() { return None; }
    return root ++> Place(name=name.strip());
}

def:protect list_places -> list[Place] {
    return [root -->][?:Place];
}

def:protect add_road(from_id: str, to_id: str, distance: float) -> bool {
    places = [root -->][?:Place];
    from_place: Place | None = None;
    to_place: Place | None = None;

    for p in places {
        if jid(p) == from_id { from_place = p; }
        if jid(p) == to_id { to_place = p; }
    }

    if from_place is None or to_place is None or distance <= 0 {
        return False;
    }

    from_place +>:Road(distance=distance):+> to_place;
    return True;
}

def:protect get_route(start_id: str, end_id: str) -> list[str] | None {
    places = [root -->][?:Place];
    start: Place | None = None;
    end: Place | None = None;
    place_map: dict[str, Place] = {};

    for p in places {
        pid = jid(p);
        place_map[pid] = p;
        if pid == start_id { start = p; }
        if pid == end_id { end = p; }
    }

    if start is None or end is None { return None; }
    if start_id == end_id { return [start_id]; }

    distances: dict[str, float] = {};
    previous: dict[str, str] = {};
    unvisited: list[str] = [];

    for p in places {
        pid = jid(p);
        distances[pid] = 999999.0;
        unvisited.append(pid);
    }

    distances[start_id] = 0.0;

    while len(unvisited) > 0 {
        min_dist = 999999.0;
        current_idx: int = 0;
        current_id: str = unvisited[0];
        found_min: bool = False;

        for idx in range(0, len(unvisited)) {
            uid = unvisited[idx];
            if uid in distances and distances[uid] < min_dist {
                min_dist = distances[uid];
                current_id = uid;
                current_idx = idx;
                found_min = True;
            }
        }

        if not found_min or min_dist == 999999.0 { break; }
        if current_id == end_id { break; }

        unvisited.pop(current_idx);
        current = place_map[current_id];

        for neighbor in [current -->][?:Place] {
            neighbor_id = jid(neighbor);
            dist = 0.0;

            for road_edge in [edge current ->:Road:-> neighbor] {
                dist = road_edge.distance;
                break;
            }

            if neighbor_id in unvisited {
                alt = distances[current_id] + dist;
                if alt < distances[neighbor_id] {
                    distances[neighbor_id] = alt;
                    previous[neighbor_id] = current_id;
                }
            }
        }
    }

    if end_id not in previous and start_id != end_id {
        return None;
    }

    path: list[str] = [];
    current_id = end_id;

    while current_id != start_id {
        path.insert(0, current_id);
        if current_id not in previous { return None; }
        current_id = previous[current_id];
    }

    path.insert(0, start_id);
    return path;
}

async def:protect get_route_info(start_id: str, end_id: str) -> dict[str, any] | None {
    path = await get_route(start_id, end_id);
    if path is None { return None; }

    places = [root -->][?:Place];
    place_map: dict[str, Place] = {};
    total_distance = 0.0;

    for p in places {
        place_map[jid(p)] = p;
    }

    for i in range(0, len(path) - 1) {
        from_p = place_map[path[i]];
        to_p = place_map[path[i + 1]];

        for road_edge in [edge from_p ->:Road:-> to_p] {
            total_distance += road_edge.distance;
            break;
        }
    }

    place_names: list[str] = [];
    for pid in path {
        place_names.append(place_map[pid].name);
    }

    return {
        "stops": place_names,
        "total_distance": total_distance,
        "num_stops": len(path)
    };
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
