node Place {
    has name: str;
}

edge Road: Place --> Place {
    has distance: float;
}

obj RouteStep {
    has place: Place;
    has distance_so_far: float;
}

obj Route {
    has steps: list[RouteStep];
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
    if distance <= 0 { return False; }
    places = list_places();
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

def:protect list_roads -> list[tuple[str, str, float]] {
    roads: list[tuple[str, str, float]] = [];
    places = list_places();
    for p in places {
        targets = [p ->:Road:->];
        for t in targets {
            edges = [edge p ->:Road:-> t];
            if len(edges) > 0 {
                roads.append((jid(p), jid(t), edges[0].distance));
            }
        }
    }
    return roads;
}

walker FindRoute {
    has path: list[Place] = [];
    has distances: list[float] = [];
    has current_distance: float = 0.0;
    has found_route: list[Place] = [];
    has found_total: float = 999999.0;
    has visited: list[Place] = [];

    can start with Place entry {
        self.path.append(here);
        self.visited.append(here);
        self.current_distance = 0.0;
        visit [here ->:Road:->];
    }

    can step with Place entry {
        if here in self.visited {
            skip;
        }
        self.visited.append(here);

        edges = [edge self.path[-1] ->:Road:-> here];
        if len(edges) > 0 {
            self.current_distance += edges[0].distance;
        }

        self.path.append(here);
        visit [here ->:Road:->];
    }
}

def:protect find_shortest_route(from_id: str, to_id: str) -> Route | None {
    places = list_places();
    from_place: Place | None = None;
    to_place: Place | None = None;

    for p in places {
        if jid(p) == from_id { from_place = p; }
        if jid(p) == to_id { to_place = p; }
    }

    if from_place is None or to_place is None { return None; }
    if from_place == to_place {
        return Route(steps=[RouteStep(place=from_place, distance_so_far=0.0)], total_distance=0.0);
    }

    best_route: list[Place] = [];
    best_distance: float = 999999.0;

    def search_dfs(current: Place, target: Place, visited: list[Place], dist: float) {
        if current == target {
            if dist < best_distance {
                best_distance = dist;
                best_route = [p for p in visited];
            }
            return;
        }
        if dist >= best_distance { return; }

        for next_place in [current ->:Road:->] {
            if next_place not in visited {
                edges = [edge current ->:Road:-> next_place];
                if len(edges) > 0 {
                    new_dist = dist + edges[0].distance;
                    visited.append(next_place);
                    search_dfs(next_place, target, visited, new_dist);
                    visited.pop();
                }
            }
        }
    }

    search_dfs(from_place, to_place, [from_place], 0.0);

    if best_distance == 999999.0 { return None; }

    steps: list[RouteStep] = [];
    dist_so_far: float = 0.0;

    for i in range(len(best_route)) {
        steps.append(RouteStep(place=best_route[i], distance_so_far=dist_so_far));
        if i < len(best_route) - 1 {
            edges = [edge best_route[i] ->:Road:-> best_route[i + 1]];
            if len(edges) > 0 {
                dist_so_far += edges[0].distance;
            }
        }
    }

    return Route(steps=steps, total_distance=best_distance);
}
