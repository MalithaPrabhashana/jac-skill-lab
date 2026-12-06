node Place {
    has name: str;
}

node PathStep {
    has place: Place,
        distance: float;
}

edge Road: Place --> Place {
    has distance: float;
}

obj RouteResult {
    has found: bool;
    has stops: list[str] = [];
    has total_distance: float = 0.0;
}

def get_road_distance(from_place: Place, to_place: Place) -> float {
    roads: list[Road] = [edge from_place ->:Road:->];
    for road in roads {
        for neighbor in [from_place ->:Road:->] {
            if jid(neighbor) == jid(to_place) {
                return road.distance;
            }
        }
    }
    return 999999999.0;
}

walker ShortestPath {
    has start_id: str,
        end_id: str,
        reports: list[RouteResult] = [];

    can start with Root entry {
        places: list[Place] = [root -->][?:Place];
        start: Place | None = None;
        end: Place | None = None;

        for p in places {
            if jid(p) == self.start_id { start = p; }
            if jid(p) == self.end_id { end = p; }
        }

        if start is None or end is None {
            report RouteResult(found=False);
            return;
        }

        distances: dict[str, float] = {};
        previous: dict[str, str] = {};
        unvisited: list[str] = [];

        for p in places {
            pid = jid(p);
            distances[pid] = 999999999.0;
            unvisited.append(pid);
        }
        distances[self.start_id] = 0.0;

        while len(unvisited) > 0 {
            current_id: str = "";
            min_dist: float = 999999999.0;

            for uid in unvisited {
                if uid in distances and distances[uid] < min_dist {
                    min_dist = distances[uid];
                    current_id = uid;
                }
            }

            if current_id == "" {
                break;
            }

            unvisited.remove(current_id);

            if current_id == self.end_id {
                break;
            }

            current_place: Place | None = None;
            for p in places {
                if jid(p) == current_id {
                    current_place = p;
                    break;
                }
            }

            if current_place is None {
                continue;
            }

            neighbors: list[Place] = [current_place ->:Road:->];
            for neighbor in neighbors {
                neighbor_id = jid(neighbor);
                if neighbor_id not in unvisited {
                    continue;
                }

                edge_dist = get_road_distance(current_place, neighbor);
                new_dist = distances[current_id] + edge_dist;

                if new_dist < distances[neighbor_id] {
                    distances[neighbor_id] = new_dist;
                    previous[neighbor_id] = current_id;
                }
            }
        }

        if distances[self.end_id] == 999999999.0 {
            report RouteResult(found=False);
            return;
        }

        path: list[str] = [];
        current_id = self.end_id;
        while True {
            path.insert(0, current_id);
            if current_id == self.start_id {
                break;
            }
            if current_id not in previous {
                break;
            }
            current_id = previous[current_id];
        }

        stops: list[str] = [];
        for pid in path {
            for p in places {
                if jid(p) == pid {
                    stops.append(p.name);
                    break;
                }
            }
        }

        report RouteResult(
            found=True,
            stops=stops,
            total_distance=distances[self.end_id]
        );
    }
}

def:protect add_place(name: str) -> Place | None {
    if not name.strip() { return None; }
    return root ++> Place(name=name.strip());
}

def:protect list_places -> list[Place] {
    return [root -->][?:Place];
}

def:protect add_road(from_id: str, to_id: str, distance: float) -> bool {
    if distance <= 0.0 { return False; }

    from_place: Place | None = None;
    to_place: Place | None = None;

    for p in [root -->][?:Place] {
        if jid(p) == from_id { from_place = p; }
        if jid(p) == to_id { to_place = p; }
    }

    if from_place is None or to_place is None { return False; }

    neighbors: list[Place] = [from_place ->:Road:->];
    for n in neighbors {
        if jid(n) == to_id {
            return False;
        }
    }

    from_place +>:Road(distance=distance):+> to_place;
    return True;
}

def:protect get_shortest_path(start_id: str, end_id: str) -> RouteResult {
    w = ShortestPath(start_id=start_id, end_id=end_id);
    root spawn w;
    if len(w.reports) > 0 {
        return w.reports[0];
    }
    return RouteResult(found=False);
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

def:protect remove_road(from_id: str, to_id: str) -> bool {
    for p in [root -->][?:Place] {
        if jid(p) == from_id {
            del [edge p ->:Road:->];
            return True;
        }
    }
    return False;
}
