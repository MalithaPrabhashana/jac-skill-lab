node Place {
    has name: str;
}

edge Road: Place --> Place {
    has distance: float;
}

obj PathResult {
    has found: bool;
    has stops: list[str];
    has total_distance: float;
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

def:protect add_road(from_name: str, to_name: str, distance: float) -> bool {
    if distance <= 0 { return False; }
    from_place: Place | None = None;
    to_place: Place | None = None;
    for p in [root -->][?:Place] {
        if p.name == from_name { from_place = p; }
        if p.name == to_name { to_place = p; }
    }
    if from_place is None or to_place is None { return False; }
    from_place +>:Road(distance=distance):+> to_place;
    return True;
}

def:protect list_roads -> list[tuple[str, str, float]] {
    roads: list[tuple[str, str, float]] = [];
    for p in [root -->][?:Place] {
        for road_edge in [edge p ->:Road:->] {
            to_place = [road_edge][0];
            if isinstance(to_place, Place) {
                roads.append((p.name, to_place.name, road_edge.distance));
            }
        }
    }
    return roads;
}

def:protect remove_place(name: str) -> bool {
    for p in [root -->][?:Place] {
        if p.name == name {
            del p;
            return True;
        }
    }
    return False;
}

def:protect remove_road(from_name: str, to_name: str) -> bool {
    from_place: Place | None = None;
    to_place: Place | None = None;
    for p in [root -->][?:Place] {
        if p.name == from_name { from_place = p; }
        if p.name == to_name { to_place = p; }
    }
    if from_place is None or to_place is None { return False; }
    for road_edge in [edge from_place ->:Road:->] {
        to = [road_edge][0];
        if to == to_place {
            del road_edge;
            return True;
        }
    }
    return False;
}

def find_place_by_id(place_id: str) -> Place | None {
    for p in [root -->][?:Place] {
        if jid(p) == place_id { return p; }
    }
    return None;
}

def dijkstra(start_id: str, end_id: str) -> PathResult {
    if start_id == end_id {
        start = find_place_by_id(start_id);
        if start is not None { return PathResult(found=True, stops=[start.name], total_distance=0.0); }
        return PathResult(found=False, stops=[], total_distance=0.0);
    }

    all_places: dict[str, Place] = {};
    for p in [root -->][?:Place] {
        all_places[jid(p)] = p;
    }

    if start_id not in all_places or end_id not in all_places {
        return PathResult(found=False, stops=[], total_distance=0.0);
    }

    distances: dict[str, float] = {};
    previous: dict[str, str | None] = {};
    unvisited: list[str] = [];

    for pid in all_places.keys() {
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
        unvisited.remove(current_id);

        current = all_places[current_id];

        if current_id == end_id {
            path: list[str] = [];
            node_id: str | None = end_id;
            while node_id is not None {
                path.insert(0, all_places[node_id].name);
                node_id = previous[node_id];
            }
            return PathResult(found=True, stops=path, total_distance=distances[end_id]);
        }

        for neighbor in [current ->:Road:->] {
            neighbor_id: str = jid(neighbor);
            for road_edge in [edge current ->:Road:->] {
                target = [road_edge][0];
                if isinstance(target, Place) and jid(target) == neighbor_id {
                    new_dist: float = distances[current_id] + road_edge.distance;
                    if new_dist < distances[neighbor_id] {
                        distances[neighbor_id] = new_dist;
                        previous[neighbor_id] = current_id;
                    }
                    break;
                }
            }
        }
    }

    return PathResult(found=False, stops=[], total_distance=0.0);
}

def:protect find_shortest_path(from_name: str, to_name: str) -> PathResult {
    from_place: Place | None = None;
    to_place: Place | None = None;
    for p in [root -->][?:Place] {
        if p.name == from_name { from_place = p; }
        if p.name == to_name { to_place = p; }
    }
    if from_place is None or to_place is None {
        return PathResult(found=False, stops=[], total_distance=0.0);
    }
    return dijkstra(jid(from_place), jid(to_place));
}
