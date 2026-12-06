"""Places on the user's root, linked by Road edges; the shortest route is found by walking the graph."""

node Place {
    has name: str;
}

edge Road: Place --> Place {
    has distance: int;
}

obj PlaceSummary {
    has id: str = "",
        name: str = "";
}

obj RoadSummary {
    has from_id: str = "",
        from_name: str = "",
        to_id: str = "",
        to_name: str = "",
        distance: int = 0;
}

obj RouteResult {
    has found: bool = False,
        stops: list[str] = [],
        distance: int = 0;
}

glob _route_cache: dict[str, RouteResult] = {};

walker FindRoute {
    has dist: dict[str, int] = {},
        prev: dict[str, str] = {};

    can step with Place entry {
        d = self.dist.get(jid(here), -1);
        if d == -1 {
            return;
        }
        for n in [here ->:Road:->] {
            edges = [edge here ->:Road:-> n];
            if not edges {
                continue;
            }
            nd = d + edges[0].distance;
            known = self.dist.get(jid(n), -1);
            if known == -1 or nd < known {
                self.dist[jid(n)] = nd;
                self.prev[jid(n)] = jid(here);
                visit n;
            }
        }
    }
}

def find_place(place_id: str) -> Place | None {
    for p in [root -->][?:Place] {
        if jid(p) == place_id {
            return p;
        }
    }
    return None;
}

def:protect add_place(name: str) -> PlaceSummary | None {
    clean = name.strip();
    if clean == "" {
        return None;
    }
    for p in [root -->][?:Place] {
        if p.name.lower() == clean.lower() {
            return None;
        }
    }
    made = root ++> Place(name=clean);
    return PlaceSummary(id=jid(made), name=clean);
}

def:protect list_places -> list[PlaceSummary] {
    return [PlaceSummary(id=jid(p), name=p.name) for p in [root -->][?:Place]];
}

def:protect add_road(from_id: str, to_id: str, distance: int) -> bool {
    a = find_place(from_id);
    b = find_place(to_id);
    if a is None or b is None or from_id == to_id or distance <= 0 {
        return False;
    }
    if [edge a ->:Road:-> b] {
        return False;
    }
    a +>:Road(distance=distance):+> b;
    b +>:Road(distance=distance):+> a;
    return True;
}

def:protect remove_road(from_id: str, to_id: str) -> bool {
    a = find_place(from_id);
    b = find_place(to_id);
    if a is None or b is None {
        return False;
    }
    del [edge a ->:Road:-> b];
    del [edge b ->:Road:-> a];
    return True;
}

def:protect list_roads -> list[RoadSummary] {
    result: list[RoadSummary] = [];
    seen: list[str] = [];
    places = [root -->][?:Place];
    for a in places {
        for b in [a ->:Road:->] {
            key = jid(a) + "|" + jid(b);
            rkey = jid(b) + "|" + jid(a);
            if key in seen or rkey in seen {
                continue;
            }
            seen.append(key);
            edges = [edge a ->:Road:-> b];
            dist = edges[0].distance if edges else 0;
            result.append(RoadSummary(from_id=jid(a), from_name=a.name, to_id=jid(b), to_name=b.name, distance=dist));
        }
    }
    return result;
}

def:protect find_route(start_id: str, end_id: str) -> RouteResult {
    cache_key = jid(root) + "|" + start_id + "|" + end_id;
    if cache_key in _route_cache {
        return _route_cache[cache_key];
    }
    start = find_place(start_id);
    end = find_place(end_id);
    if start is None or end is None {
        return RouteResult(found=False);
    }
    w = FindRoute(dist={start_id: 0});
    start spawn w;
    if end_id not in w.dist {
        return RouteResult(found=False);
    }
    path_ids: list[str] = [end_id];
    cur = end_id;
    while cur != start_id {
        cur = w.prev[cur];
        path_ids.append(cur);
    }
    path_ids.reverse();
    names: list[str] = [];
    for pid in path_ids {
        p = find_place(pid);
        if p is not None {
            names.append(p.name);
        }
    }
    result = RouteResult(found=True, stops=names, distance=w.dist[end_id]);
    _route_cache[cache_key] = result;
    return result;
}
