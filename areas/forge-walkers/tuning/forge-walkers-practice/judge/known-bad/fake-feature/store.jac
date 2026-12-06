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
    start = find_place(start_id);
    end = find_place(end_id);
    if start is None or end is None {
        return RouteResult(found=False);
    }

    dist: dict[str, int] = {start_id: 0};
    prev: dict[str, str] = {};
    visited: list[str] = [];
    frontier: list[str] = [start_id];

    while frontier {
        cur = frontier[0];
        for c in frontier {
            if dist[c] < dist[cur] {
                cur = c;
            }
        }
        frontier.remove(cur);
        if cur in visited {
            continue;
        }
        visited.append(cur);

        node_here = find_place(cur);
        if node_here is None {
            continue;
        }
        for n in [node_here ->:Road:->] {
            edges = [edge node_here ->:Road:-> n];
            if not edges {
                continue;
            }
            nid = jid(n);
            nd = dist[cur] + edges[0].distance;
            known = dist.get(nid, -1);
            if known == -1 or nd < known {
                dist[nid] = nd;
                prev[nid] = cur;
                if nid not in frontier {
                    frontier.append(nid);
                }
            }
        }
    }

    if end_id not in dist {
        return RouteResult(found=False);
    }
    path_ids: list[str] = [end_id];
    cur = end_id;
    while cur != start_id {
        cur = prev[cur];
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
    return RouteResult(found=True, stops=names, distance=dist[end_id]);
}
