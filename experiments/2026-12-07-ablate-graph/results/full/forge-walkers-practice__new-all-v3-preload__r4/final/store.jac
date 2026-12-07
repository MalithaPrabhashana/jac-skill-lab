node Place {
    has name: str,
        description: str = "";
}

edge Road: Place --> Place {
    has distance: float;
}

def:protect add_place(name: str, description: str = "") -> Place | None {
    if not name.strip() { return None; }
    n = name.strip();
    for p in [root -->][?:Place] {
        if p.name == n { return None; }
    }
    return root ++> Place(name=n, description=description);
}

def:protect list_places -> list[Place] {
    return [root -->][?:Place];
}

def:protect add_road(from_id: str, to_id: str, distance: float) -> bool {
    from_p: Place | None = None;
    to_p: Place | None = None;
    for p in [root -->][?:Place] {
        if jid(p) == from_id { from_p = p; }
        if jid(p) == to_id { to_p = p; }
    }
    if from_p is None or to_p is None or distance <= 0.0 { return False; }
    for target in [from_p ->:Road:->] {
        if jid(target) == to_id { return False; }
    }
    from_p +>:Road(distance=distance):+> to_p;
    return True;
}

def:protect list_roads -> list[tuple[str, str, float]] {
    roads: list[tuple[str, str, float]] = [];
    for p in [root -->][?:Place] {
        for target in [p ->:Road:->] {
            dist: float = 0.0;
            for e in [edge p ->:Road:-> target] {
                dist = e.distance;
                break;
            }
            roads.append((p.name, target.name, dist));
        }
    }
    return roads;
}

def:protect remove_place(place_id: str) -> bool {
    for p in [root -->][?:Place] {
        if jid(p) == place_id {
            del [edge p ->:Road:->];
            del [edge p <-:Road:<-];
            del p;
            return True;
        }
    }
    return False;
}

def:protect remove_road(from_id: str, to_id: str) -> bool {
    from_p: Place | None = None;
    to_p: Place | None = None;
    for p in [root -->][?:Place] {
        if jid(p) == from_id { from_p = p; }
        if jid(p) == to_id { to_p = p; }
    }
    if from_p is None or to_p is None { return False; }
    del [edge from_p ->:Road:-> to_p];
    return True;
}

def dijkstra(start_id: str, end_id: str) -> tuple[list[str], float] | None {
    distances: dict[str, float] = {};
    previous: dict[str, str] = {};
    visited: list[str] = [];

    for p in [root -->][?:Place] {
        distances[jid(p)] = 999999.0;
        previous[jid(p)] = "";
    }
    distances[start_id] = 0.0;

    for _ in range(1000) {
        unvisited: dict[str, float] = {};
        for id in distances {
            if id not in visited {
                unvisited[id] = distances[id];
            }
        }
        if len(unvisited) == 0 { break; }

        min_id: str = "";
        min_dist: float = 999999.0;
        for id in unvisited {
            if unvisited[id] < min_dist {
                min_dist = unvisited[id];
                min_id = id;
            }
        }

        visited.append(min_id);

        current: Place | None = None;
        for p in [root -->][?:Place] {
            if jid(p) == min_id {
                current = p;
                break;
            }
        }

        if current is None { continue; }

        for neighbor in [current ->:Road:->] {
            neighbor_id: str = jid(neighbor);
            dist_from_edge: float = 0.0;
            for e in [edge current ->:Road:-> neighbor] {
                dist_from_edge = e.distance;
            }
            new_dist: float = distances[min_id] + dist_from_edge;
            if new_dist < distances[neighbor_id] {
                distances[neighbor_id] = new_dist;
                previous[neighbor_id] = min_id;
            }
        }
    }

    if distances[end_id] >= 999999.0 { return None; }

    path: list[str] = [];
    current_id: str = end_id;
    path.append(current_id);
    while previous[current_id] != "" {
        current_id = previous[current_id];
        path.insert(0, current_id);
    }

    result_names: list[str] = [];
    for place_id in path {
        for p in [root -->][?:Place] {
            if jid(p) == place_id {
                result_names.append(p.name);
                break;
            }
        }
    }

    return (result_names, distances[end_id]);
}

def:protect find_route(from_id: str, to_id: str) -> tuple[list[str], float] | None {
    return dijkstra(from_id, to_id);
}
