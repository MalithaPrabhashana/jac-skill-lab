node Place {
    has name: str;
}

node RoadLink {
    has from_place: Place;
    has to_place: Place;
    has distance: float;
}

obj RouteResult {
    has places: list[str];
    has total_distance: float;
}

def:protect add_place(name: str) -> Place | None {
    if not name.strip() { return None; }
    for p in [root -->][?:Place] {
        if p.name.lower() == name.lower().strip() { return None; }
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
    for r in [root -->][?:RoadLink] {
        if jid(r.from_place) == place_id or jid(r.to_place) == place_id {
            del r;
        }
    }
    return False;
}

def:protect add_road(from_id: str, to_id: str, distance: float) -> bool {
    if distance <= 0 { return False; }
    if from_id == to_id { return False; }
    for p1 in [root -->][?:Place] {
        if jid(p1) == from_id {
            for p2 in [root -->][?:Place] {
                if jid(p2) == to_id {
                    root ++> RoadLink(from_place=p1, to_place=p2, distance=distance);
                    return True;
                }
            }
        }
    }
    return False;
}

def:protect list_roads -> list[tuple[str, str, float]] {
    res: list[tuple[str, str, float]] = [];
    for road in [root -->][?:RoadLink] {
        res.append((road.from_place.name, road.to_place.name, road.distance));
    }
    return res;
}

def:protect remove_road(from_id: str, to_id: str) -> bool {
    for r in [root -->][?:RoadLink] {
        if jid(r.from_place) == from_id and jid(r.to_place) == to_id {
            del r;
            return True;
        }
    }
    return False;
}

walker Dijkstra {
    has start_id: str,
        target_id: str,
        distances: dict[str, float] = {},
        previous: dict[str, str | None] = {},
        visited: list[str] = [],
        all_roads: list[RoadLink] = [];

    can start with Root entry {
        self.all_roads = [-->][?:RoadLink];
        for p in [-->][?:Place] {
            self.distances[jid(p)] = 999999.0;
            self.previous[jid(p)] = None;
        }
        for p in [-->][?:Place] {
            if jid(p) == self.start_id {
                self.distances[jid(p)] = 0;
                visit p;
            }
        }
    }

    can explore with Place entry {
        current_id: str = jid(here);
        if current_id in self.visited { skip; }

        self.visited.append(current_id);

        for road in self.all_roads {
            if jid(road.from_place) == current_id {
                next_id: str = jid(road.to_place);
                if next_id not in self.visited {
                    new_dist: float = self.distances[current_id] + road.distance;
                    if new_dist < self.distances[next_id] {
                        self.distances[next_id] = new_dist;
                        self.previous[next_id] = current_id;
                    }
                }
            }
        }
    }
}

def find_shortest_path(start_id: str, end_id: str) -> RouteResult | None {
    if start_id == end_id { return RouteResult(places=[], total_distance=0); }

    root_places: list[Place] = [root -->][?:Place];
    place_map: dict[str, Place] = {};
    for p in root_places {
        place_map[jid(p)] = p;
    }

    w: Dijkstra = Dijkstra(start_id=start_id, target_id=end_id);
    res_w = (root spawn w);

    if res_w.distances[end_id] >= 999999.0 { return None; }

    path: list[str] = [];
    current_id: str | None = end_id;
    while current_id is not None {
        if current_id in place_map {
            path.insert(0, place_map[current_id].name);
        }
        current_id = res_w.previous[current_id];
    }

    return RouteResult(places=path, total_distance=res_w.distances[end_id]);
}

def:protect get_route(start_id: str, end_id: str) -> RouteResult | None {
    return find_shortest_path(start_id, end_id);
}
