node Place {
    has name: str;
}

edge Road: Place --> Place {
    has distance: float;
}

obj RouteResult {
    has path: list[Place];
    has total_distance: float;
}

def:protect add_place(name: str) -> Place | None {
    if not name.strip() { return None; }
    return root ++> Place(name=name.strip());
}

def:protect list_places -> list[Place] {
    return [root -->][?:Place];
}

def:protect add_road(from_id: str, to_id: str, distance: float) -> bool {
    places: list[Place] = [root -->][?:Place];
    from_place: Place | None = None;
    to_place: Place | None = None;

    for p in places {
        if jid(p) == from_id { from_place = p; }
        if jid(p) == to_id { to_place = p; }
    }

    if from_place is None or to_place is None { return False; }

    from_place +>:Road(distance=distance):+> to_place;
    return True;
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
    places: list[Place] = [root -->][?:Place];
    from_place: Place | None = None;
    to_place: Place | None = None;

    for p in places {
        if jid(p) == from_id { from_place = p; }
        if jid(p) == to_id { to_place = p; }
    }

    if from_place is None or to_place is None { return False; }

    roads: list[any] = [edge from_place ->:Road:-> to_place];
    if len(roads) > 0 {
        del roads[0];
        return True;
    }
    return False;
}

def dijkstra(start: Place, end: Place) -> RouteResult | None {
    all_places: list[Place] = [start];

    def discover(p: Place) {
        if p not in all_places {
            all_places.append(p);
            for neighbor in [p ->:Road:->] {
                discover(neighbor);
            }
        }
    }

    discover(start);

    distances: dict[str, float] = {};
    previous: dict[str, str] = {};
    unvisited: list[str] = [];

    for p in all_places {
        pid: str = jid(p);
        distances[pid] = 999999.0 if pid != jid(start) else 0.0;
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

        if current_id == "" { break; }
        unvisited.remove(current_id);

        if min_dist == 999999.0 { break; }

        current: Place | None = None;
        for p in all_places {
            if jid(p) == current_id {
                current = p;
                break;
            }
        }

        if current is None { continue; }

        for neighbor in [current ->:Road:->] {
            neighbor_id: str = jid(neighbor);
            if neighbor_id in unvisited {
                roads: list[any] = [edge current ->:Road:-> neighbor];
                if len(roads) > 0 {
                    edge_obj: any = roads[0];
                    new_dist: float = distances[current_id] + edge_obj.distance;
                    if new_dist < distances[neighbor_id] {
                        distances[neighbor_id] = new_dist;
                        previous[neighbor_id] = current_id;
                    }
                }
            }
        }
    }

    end_id: str = jid(end);
    if end_id not in distances or distances[end_id] == 999999.0 {
        return None;
    }

    path: list[Place] = [];
    current_id: str = end_id;
    while current_id in previous {
        for p in all_places {
            if jid(p) == current_id {
                path.insert(0, p);
                break;
            }
        }
        current_id = previous[current_id];
    }

    for p in all_places {
        if jid(p) == current_id {
            path.insert(0, p);
            break;
        }
    }

    return RouteResult(path=path, total_distance=distances[end_id]);
}

def:protect find_shortest_path(start_id: str, end_id: str) -> RouteResult | None {
    all_places: list[Place] = [root -->][?:Place];
    start: Place | None = None;
    end: Place | None = None;

    for p in all_places {
        if jid(p) == start_id { start = p; }
        if jid(p) == end_id { end = p; }
    }

    if start is None or end is None { return None; }
    if jid(start) == jid(end) {
        return RouteResult(path=[start], total_distance=0.0);
    }

    return dijkstra(start, end);
}
