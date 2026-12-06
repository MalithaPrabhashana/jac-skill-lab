node Place {
    has name: str,
        lat: float = 0.0,
        lon: float = 0.0;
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

    for neighbor in [from_place ->:Road:->] {
        if neighbor == to_place { return False; }
    }

    from_place +>:Road(distance=distance):+> to_place;
    return True;
}

def:protect list_roads -> list[tuple[str, str, float, str]] {
    roads: list[tuple[str, str, float, str]] = [];
    seen: list[tuple[Place, Place]] = [];

    for place in [root -->][?:Place] {
        for to_place in [place ->:Road:->] {
            pair: tuple[Place, Place] = (place, to_place);
            if pair not in seen {
                for edge_obj in [edge place ->:Road:->] {
                    roads.append((jid(place), jid(to_place), edge_obj.distance, f"{place.name} → {to_place.name}"));
                    seen.append(pair);
                    break;
                }
            }
        }
    }

    return roads;
}

def:protect get_place(place_id: str) -> Place | None {
    for p in [root -->][?:Place] {
        if jid(p) == place_id { return p; }
    }
    return None;
}

walker Dijkstra {
    has start_place: Place,
        end_place: Place,
        distances: dict[str, float] = {},
        previous: dict[str, str] = {},
        unvisited: list[Place] = [],
        visited: list[Place] = [],
        initialized: bool = False;

    can init_walker with Root entry {
        for p in [root -->][?:Place] {
            self.unvisited.append(p);
            if p == self.start_place {
                self.distances[jid(p)] = 0.0;
            } else {
                self.distances[jid(p)] = 999999.0;
            }
        }
        self.initialized = True;
    }
}

def:protect find_shortest_path(from_id: str, to_id: str) -> tuple[list[str], float] | None {
    from_place: Place | None = None;
    to_place: Place | None = None;

    for p in [root -->][?:Place] {
        if jid(p) == from_id { from_place = p; }
        if jid(p) == to_id { to_place = p; }
    }

    if from_place is None or to_place is None { return None; }

    distances: dict[str, float] = {};
    previous: dict[str, str] = {};
    unvisited: list[Place] = [];
    all_places: list[Place] = [root -->][?:Place];

    for p in all_places {
        unvisited.append(p);
        if p == from_place {
            distances[jid(p)] = 0.0;
        } else {
            distances[jid(p)] = 999999.0;
        }
    }

    while len(unvisited) > 0 {
        current: Place | None = None;
        min_dist: float = 999999.0;
        min_idx: int = -1;

        for idx in range(len(unvisited)) {
            p = unvisited[idx];
            pid = jid(p);
            if pid in distances {
                if distances[pid] < min_dist {
                    min_dist = distances[pid];
                    current = p;
                    min_idx = idx;
                }
            }
        }

        if current is None or min_dist == 999999.0 { break; }

        unvisited.pop(min_idx);

        if current == to_place { break; }

        for neighbor in [current ->:Road:->] {
            nid = jid(neighbor);
            if neighbor in unvisited {
                for edge_obj in [edge current ->:Road:->] {
                    cur_id = jid(current);
                    new_dist = distances[cur_id] + edge_obj.distance;
                    if nid in distances {
                        if new_dist < distances[nid] {
                            distances[nid] = new_dist;
                            previous[nid] = cur_id;
                        }
                    }
                }
            }
        }
    }

    end_id = jid(to_place);
    if end_id not in distances { return None; }

    if distances[end_id] == 999999.0 { return None; }

    path: list[str] = [];
    current_id: str | None = end_id;

    while current_id is not None {
        for p in all_places {
            if jid(p) == current_id {
                path.insert(0, p.name);
                break;
            }
        }

        if current_id in previous {
            current_id = previous[current_id];
        } else {
            break;
        }
    }

    return (path, distances[end_id]);
}
