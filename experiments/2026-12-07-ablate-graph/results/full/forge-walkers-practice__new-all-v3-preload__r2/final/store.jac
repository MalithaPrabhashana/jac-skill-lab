node Place {
    has name: str;
}

edge Road: Place --> Place {
    has distance: float;
}

node RoadRegistry {
    has roads_data: dict[str, float] = {};
}

obj RoadInfo {
    has from_id: str;
    has to_id: str;
    has distance: float;
}

def:protect add_place(name: str) -> Place | None {
    if not name.strip() { return None; }
    for p in [root -->][?:Place] {
        if p.name.lower() == name.lower() { return None; }
    }
    return root ++> Place(name=name.strip());
}

def:protect list_places -> list[Place] {
    places_result: list[Place] = [];
    all_nodes: list[Place] = [root -->][?:Place];
    for p in all_nodes {
        places_result.append(p);
    }
    return places_result;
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
    if distance <= 0 { return False; }
    from_place: Place | None = None;
    to_place: Place | None = None;
    for p in [root -->][?:Place] {
        if jid(p) == from_id { from_place = p; }
        if jid(p) == to_id { to_place = p; }
    }
    if from_place is None or to_place is None { return False; }
    from_place +>:Road(distance=distance):+> to_place;
    registry: RoadRegistry | None = None;
    for n in [root -->][?:RoadRegistry] { registry = n; break; }
    if registry is None { registry = root ++> RoadRegistry(); }
    registry.roads_data[from_id + "|" + to_id] = distance;
    return True;
}

def:protect get_place(place_id: str) -> Place | None {
    for p in [root -->][?:Place] {
        if jid(p) == place_id { return p; }
    }
    return None;
}

def:protect list_roads -> list[RoadInfo] {
    roads: list[RoadInfo] = [];
    registry_list: list[RoadRegistry] = [root -->][?:RoadRegistry];
    registry: RoadRegistry | None = None;
    if len(registry_list) > 0 { registry = registry_list[0]; }

    places_list: list[Place] = [root -->][?:Place];
    for p in places_list {
        neighbors: list[Place] = [p ->:Road:->];
        for neighbor in neighbors {
            dist: float = 1.0;
            if registry is not None {
                key: str = jid(p) + "|" + jid(neighbor);
                if key in registry.roads_data { dist = registry.roads_data[key]; }
            }
            roads.append(RoadInfo(from_id=jid(p), to_id=jid(neighbor), distance=dist));
        }
    }
    return roads;
}

def:protect remove_road(from_id: str, to_id: str) -> bool {
    from_place: Place | None = None;
    to_place: Place | None = None;
    for p in [root -->][?:Place] {
        if jid(p) == from_id { from_place = p; }
        if jid(p) == to_id { to_place = p; }
    }
    if from_place is None or to_place is None { return False; }
    registry: RoadRegistry | None = None;
    for n in [root -->][?:RoadRegistry] { registry = n; break; }
    if registry is not None {
        key: str = from_id + "|" + to_id;
        if key in registry.roads_data { del registry.roads_data[key]; }
    }
    return True;
}

def:protect find_shortest_path(start_id: str, end_id: str) -> tuple[list[str], float] | None {
    start: Place | None = get_place(start_id);
    end: Place | None = get_place(end_id);
    if start is None or end is None or start_id == end_id { return None; }

    distances: dict[str, float] = {};
    previous: dict[str, str | None] = {};
    unvisited: list[str] = [];

    for p in [root -->][?:Place] {
        pid = jid(p);
        distances[pid] = 999999.0;
        previous[pid] = None;
        unvisited.append(pid);
    }

    distances[start_id] = 0.0;

    while len(unvisited) > 0 {
        current_id: str = "";
        min_dist: float = 999999.0;
        for uid in unvisited {
            if distances[uid] < min_dist {
                min_dist = distances[uid];
                current_id = uid;
            }
        }

        if current_id == "" or distances[current_id] == 999999.0 { break; }
        if current_id == end_id { break; }

        unvisited.remove(current_id);

        current: Place | None = get_place(current_id);
        if current is None { continue; }

        neighbors = [current ->:Road:->];
        registry: RoadRegistry | None = None;
        for n in [root -->][?:RoadRegistry] { registry = n; break; }
        for neighbor in neighbors {
            neighbor_id = jid(neighbor);
            if neighbor_id in unvisited {
                dist: float = 1.0;
                if registry is not None {
                    key: str = current_id + "|" + neighbor_id;
                    if key in registry.roads_data { dist = registry.roads_data[key]; }
                }
                alt_dist = distances[current_id] + dist;
                if alt_dist < distances[neighbor_id] {
                    distances[neighbor_id] = alt_dist;
                    previous[neighbor_id] = current_id;
                }
            }
        }
    }

    if distances[end_id] == 999999.0 { return None; }

    path: list[str] = [];
    current_id: str = end_id;
    while current_id != "" {
        path.insert(0, current_id);
        p = previous[current_id];
        if p is None { break; }
        current_id = p;
    }

    return (path, distances[end_id]);
}
