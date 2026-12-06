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

    if from_place and to_place {
        from_place +>:Road(distance=distance):+> to_place;
        return True;
    }
    return False;
}

def:protect remove_road(from_id: str, to_id: str) -> bool {
    from_place: Place | None = None;
    to_place: Place | None = None;

    for p in [root -->][?:Place] {
        if jid(p) == from_id { from_place = p; }
        if jid(p) == to_id { to_place = p; }
    }

    if from_place and to_place {
        edges_to_delete: list[any] = [];
        for e in [edge from_place ->:Road:->] {
            targets: list[Place] = [e -->];
            if len(targets) > 0 and jid(targets[0]) == jid(to_place) {
                edges_to_delete.append(e);
            }
        }
        for e in edges_to_delete {
            del e;
        }
        return True;
    }
    return False;
}

walker:protect ListPlaces {
    has reports: list[Place] = [];
    can start with Root entry { visit [-->][?:Place]; }
    can each with Place entry { report here; }
}

walker:protect ListRoads {
    has reports: list[dict[str, any]] = [];
    can start with Root entry { visit [-->][?:Place]; }
    can each with Place entry {
        for neighbour in [here ->:Road:->] {
            dist: float = 0.0;
            for e in [edge here ->:Road:->] {
                if [e -->][0] == neighbour {
                    dist = e.distance;
                    break;
                }
            }
            self.reports.append({
                "from": jid(here),
                "from_name": here.name,
                "to": jid(neighbour),
                "to_name": neighbour.name,
                "distance": dist
            });
        }
    }
}

def:protect find_shortest_path(start_id: str, end_id: str) -> dict[str, any] | None {
    places: dict[str, Place] = {};
    for p in [root -->][?:Place] {
        places[jid(p)] = p;
    }

    if start_id not in places or end_id not in places {
        return None;
    }

    # Dijkstra's algorithm
    distances: dict[str, float] = {};
    previous: dict[str, str] = {};
    unvisited: set[str] = set();

    for pid in places.keys() {
        distances[pid] = 999999.0;
        unvisited.add(pid);
    }
    distances[start_id] = 0.0;

    # Main loop
    while len(unvisited) > 0 {
        # Find unvisited node with min distance
        current_id: str = "";
        min_dist: float = 999999.0;
        for pid in unvisited {
            if distances[pid] < min_dist {
                min_dist = distances[pid];
                current_id = pid;
            }
        }

        if current_id == "" or current_id == end_id {
            break;
        }

        unvisited.remove(current_id);
        current = places[current_id];

        # Check neighbors
        for neighbour in [current ->:Road:->] {
            neighbour_id: str = jid(neighbour);
            if neighbour_id in unvisited {
                # Find edge distance
                edge_dist: float = 0.0;
                for e in [edge current ->:Road:->] {
                    targets: list[Place] = [e -->];
                    if len(targets) > 0 and jid(targets[0]) == neighbour_id {
                        edge_dist = e.distance;
                        break;
                    }
                }

                new_dist: float = distances[current_id] + edge_dist;
                if new_dist < distances[neighbour_id] {
                    distances[neighbour_id] = new_dist;
                    previous[neighbour_id] = current_id;
                }
            }
        }
    }

    if distances[end_id] >= 999999.0 {
        return None;
    }

    # Reconstruct path
    path_ids: list[str] = [];
    current_id = end_id;
    while current_id != "" {
        path_ids.insert(0, current_id);
        current_id = previous.get(current_id, "");
    }

    # Convert to names
    path_names: list[str] = [];
    for pid in path_ids {
        if pid in places {
            path_names.append(places[pid].name);
        }
    }

    return {
        "path": path_names,
        "distance": distances[end_id]
    };
}
