node Place {
    has name: str;
}

edge Road: Place --> Place {
    has distance: float;
}

obj RouteResult {
    has places: list[str];
    has total_distance: float;
}

def:protect add_place(name: str) -> Place | None {
    if not name.strip() { return None; }
    for p in [root -->][?:Place] {
        if p.name == name.strip() { return None; }
    }
    return root ++> Place(name=name.strip());
}

def:protect get_places -> list[Place] {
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
    if from_place is None or to_place is None or distance <= 0.0 { return False; }
    from_place +>:Road(distance=distance):+> to_place;
    return True;
}

def:protect get_roads -> list[dict[str, str | float]] {
    roads: list[dict[str, str | float]] = [];
    for p in [root -->][?:Place] {
        for road_edge in [edge p ->:Road:->] {
            to_place: Place = [p ->:Road:->][0];
            for edge_obj in [edge p ->:Road:-> to_place] {
                roads.append({
                    "from": p.name,
                    "from_id": jid(p),
                    "to": to_place.name,
                    "to_id": jid(to_place),
                    "distance": edge_obj.distance
                });
            }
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
    for neighbor in [from_place ->:Road:->] {
        if jid(neighbor) == to_id {
            del [edge from_place ->:Road:-> neighbor];
            return True;
        }
    }
    return False;
}

def:protect find_shortest_path(from_id: str, to_id: str) -> RouteResult | None {
    from_place: Place | None = None;
    to_place: Place | None = None;
    for p in [root -->][?:Place] {
        if jid(p) == from_id { from_place = p; }
        if jid(p) == to_id { to_place = p; }
    }
    if from_place is None or to_place is None { return None; }

    distances: dict[str, float] = {};
    previous: dict[str, str | None] = {};
    unvisited: dict[str, bool] = {};

    for p in [root -->][?:Place] {
        pid: str = jid(p);
        distances[pid] = 999999.0;
        previous[pid] = None;
        unvisited[pid] = True;
    }
    distances[from_id] = 0.0;

    for _ in [root -->][?:Place] {
        current_id: str | None = None;
        min_dist: float = 999999.0;
        for p in [root -->][?:Place] {
            pid: str = jid(p);
            if unvisited[pid] and distances[pid] < min_dist {
                current_id = pid;
                min_dist = distances[pid];
            }
        }
        if current_id is None or current_id == to_id { break; }

        current_place: Place | None = None;
        for p in [root -->][?:Place] {
            if jid(p) == current_id { current_place = p; }
        }
        if current_place is None { break; }

        unvisited[current_id] = False;

        for neighbor in [current_place ->:Road:->] {
            neighbor_id: str = jid(neighbor);
            if unvisited[neighbor_id] {
                for edge_obj in [edge current_place ->:Road:-> neighbor] {
                    new_dist: float = distances[current_id] + edge_obj.distance;
                    if new_dist < distances[neighbor_id] {
                        distances[neighbor_id] = new_dist;
                        previous[neighbor_id] = current_id;
                    }
                }
            }
        }
    }

    if distances[to_id] == 999999.0 { return None; }

    path: list[str] = [];
    current: str | None = to_id;
    while current is not None {
        for p in [root -->][?:Place] {
            if jid(p) == current { path.insert(0, p.name); }
        }
        current = previous[current];
    }

    return RouteResult(places=path, total_distance=distances[to_id]);
}
