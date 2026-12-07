node Place {
    has name: str;
}

node Road {
    has from_place: Place,
        to_place: Place,
        distance: float;
}

def:protect add_place(name: str) -> Place | None {
    if not name.strip() { return None; }
    for p in [root -->][?:Place] {
        if p.name.lower() == name.strip().lower() { return None; }
    }
    return root ++> Place(name=name.strip());
}

def:protect add_road(from_name: str, to_name: str, distance: float) -> bool {
    if distance <= 0 { return False; }
    from_place: Place | None = None;
    to_place: Place | None = None;
    for p in [root -->][?:Place] {
        if p.name.lower() == from_name.strip().lower() { from_place = p; }
        if p.name.lower() == to_name.strip().lower() { to_place = p; }
    }
    if from_place is None or to_place is None { return False; }
    for r in [root -->][?:Road] {
        if jid(r.from_place) == jid(from_place) and jid(r.to_place) == jid(to_place) { return False; }
    }
    root ++> Road(from_place=from_place, to_place=to_place, distance=distance);
    return True;
}

def:protect list_places -> list[Place] {
    return [root -->][?:Place];
}

obj RoadInfo {
    has from_place: Place;
    has to_place: Place;
    has distance: float;
}

def:protect list_roads -> list[RoadInfo] {
    roads: list[RoadInfo] = [];
    for r in [root -->][?:Road] {
        roads.append(RoadInfo(from_place=r.from_place, to_place=r.to_place, distance=r.distance));
    }
    return roads;
}

obj PathResult {
    has path: list[str];
    has distance: float;
}

walker:protect ShortestPath {
    has source: Place,
        target: Place,
        reports: list[PathResult] = [];

    can start with Root entry {
        distances: dict[str, float] = {};
        previous: dict[str, str | None] = {};
        unvisited: list[str] = [];

        for p in [root -->][?:Place] {
            distances[jid(p)] = 999999.0 if jid(p) != jid(source) else 0.0;
            previous[jid(p)] = None;
            unvisited.append(jid(p));
        }

        while len(unvisited) > 0 {
            closest_id: str | None = None;
            closest_dist: float = 999999.0;
            for id in unvisited {
                if distances[id] < closest_dist {
                    closest_dist = distances[id];
                    closest_id = id;
                }
            }

            if closest_id is None or closest_dist == 999999.0 { break; }
            if closest_id == jid(target) { break; }

            unvisited.remove(closest_id);

            current_place: Place | None = None;
            for p in [root -->][?:Place] {
                if jid(p) == closest_id { current_place = p; break; }
            }

            if current_place is not None {
                for road in [root -->][?:Road] {
                    if jid(road.from_place) == jid(current_place) {
                        neighbor_id: str = jid(road.to_place);
                        found: bool = False;
                        for id in unvisited { if id == neighbor_id { found = True; } }
                        if found {
                            new_dist: float = distances[closest_id] + road.distance;
                            if new_dist < distances[neighbor_id] {
                                distances[neighbor_id] = new_dist;
                                previous[neighbor_id] = closest_id;
                            }
                        }
                    }
                }
            }
        }

        if distances[jid(target)] < 999999.0 {
            path: list[str] = [];
            current_id: str | None = jid(target);
            while current_id is not None {
                for p in [root -->][?:Place] {
                    if jid(p) == current_id { path.insert(0, p.name); break; }
                }
                current_id = previous[current_id];
            }
            report PathResult(path=path, distance=distances[jid(target)]);
        }
    }
}

def:protect get_shortest_path(from_name: str, to_name: str) -> PathResult | None {
    from_place: Place | None = None;
    to_place: Place | None = None;
    for p in [root -->][?:Place] {
        if p.name.lower() == from_name.strip().lower() { from_place = p; }
        if p.name.lower() == to_name.strip().lower() { to_place = p; }
    }
    if from_place is None or to_place is None { result: PathResult | None = None; return result; }
    res = root spawn ShortestPath(source=from_place, target=to_place);
    if len(res.reports) > 0 { return res.reports[0]; }
    empty_result: PathResult | None = None;
    return empty_result;
}
