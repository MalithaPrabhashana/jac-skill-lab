impl level_of(mastery: float, reviews: int) -> str {
    if reviews == 0 {
        return "new";
    }
    if mastery >= 0.75 {
        return "strong";
    }
    if mastery >= 0.4 {
        return "learning";
    }
    return "weak";
}

impl level_label(level: str) -> str {
    if level == "strong" {
        return "Strong";
    }
    if level == "learning" {
        return "Learning";
    }
    if level == "weak" {
        return "Weak";
    }
    return "Not reviewed yet";
}

impl kind_out(kind: str) -> str {
    if kind == "prerequisite_of" {
        return "is a prerequisite of";
    }
    if kind == "part_of" {
        return "is part of";
    }
    return "is related to";
}

impl kind_in(kind: str) -> str {
    if kind == "prerequisite_of" {
        return "builds on";
    }
    if kind == "part_of" {
        return "includes";
    }
    return "is related to";
}

impl layout(
    ids: list[str], links: list[ConceptLink], width: float, height: float
) -> dict[str, list[float]] {
    n = len(ids);
    placed: dict[str, list[float]] = {};
    if n == 0 {
        return placed;
    }
    index: dict[str, int] = {};
    for (i, id) in enumerate(ids) {
        index[id] = i;
    }
    xs: list[float] = [];
    ys: list[float] = [];
    for i in range(n) {
        r = 30.0 * math.sqrt(float(i) + 1.0);
        turn = float(i) * 2.39996;
        xs.append(width / 2.0 + r * math.cos(turn));
        ys.append(height / 2.0 + r * math.sin(turn));
    }
    pairs: list[list[int]] = [];
    for l in links {
        if l.source in index and l.target in index {
            pairs.append([index[l.source], index[l.target]]);
        }
    }
    k = math.sqrt(width * height / float(n)) * 0.55;
    temp = width / 10.0;
    rounds = 260 if n < 60 else (160 if n < 120 else 90);
    for it in range(rounds) {
        dx: list[float] = [0.0] * n;
        dy: list[float] = [0.0] * n;
        for i in range(n) {
            for j in range(i + 1, n) {
                ddx = xs[i] - xs[j];
                ddy = ys[i] - ys[j];
                d = math.sqrt(ddx * ddx + ddy * ddy) + 0.01;
                if d < 3.0 * k {
                    f = k * k / d;
                    fx = ddx / d * f;
                    fy = ddy / d * f;
                    dx[i] += fx;
                    dy[i] += fy;
                    dx[j] -= fx;
                    dy[j] -= fy;
                }
            }
        }
        for p in pairs {
            a = p[0];
            b = p[1];
            ddx = xs[a] - xs[b];
            ddy = ys[a] - ys[b];
            d = math.sqrt(ddx * ddx + ddy * ddy) + 0.01;
            f = d * d / k;
            fx = ddx / d * f;
            fy = ddy / d * f;
            dx[a] -= fx;
            dy[a] -= fy;
            dx[b] += fx;
            dy[b] += fy;
        }
        for i in range(n) {
            dx[i] -= (xs[i] - width / 2.0) * 0.12;
            dy[i] -= (ys[i] - height / 2.0) * 0.12;
            disp = math.sqrt(dx[i] * dx[i] + dy[i] * dy[i]) + 0.01;
            step = min(disp, temp);
            xs[i] += dx[i] / disp * step;
            ys[i] += dy[i] / disp * step;
        }
        temp = max(temp * 0.975, 1.0);
    }
    minx = min(xs);
    maxx = max(xs);
    miny = min(ys);
    maxy = max(ys);
    margin = 70.0;
    spanx = max(maxx - minx, 1.0);
    spany = max(maxy - miny, 1.0);
    scale = min((width - 2.0 * margin) / spanx, (height - 2.0 * margin) / spany, 1.4);
    offx = (width - spanx * scale) / 2.0;
    offy = (height - spany * scale) / 2.0;
    for (i, id) in enumerate(ids) {
        placed[id] = [offx + (xs[i] - minx) * scale, offy + (ys[i] - miny) * scale];
    }
    return placed;
}

impl ConceptMap(courseId: str) -> JsxElement {
    has cmap: ConceptGraph | None = None;
    has loading: bool = True;
    has error: str = "";
    has selected: str = "";
    has query: str = "";
    has version: int = 0;
    has pos: Ref[dict[str, list[float]]] = Ref();
    has view: Ref[list[float]] = Ref();
    has drag: Ref[dict[str, any]] = Ref();
    has counter: Ref[int] = Ref();
    has box: Ref[any] = Ref();
    has wheel: Ref[any] = Ref();
    has suggestions: list[LinkSuggestion] = [];
    has suggesting: bool = False;
    has suggest_error: str = "";
    has suggested: bool = False;
    has link_error: str = "";

    def bump {
        counter.current = (counter.current or 0) + 1;
        version = counter.current or 0;
    }

    def arrange(g: ConceptGraph, full: bool) {
        places = pos.current or {};
        missing = [nd.id for nd in g.nodes if nd.id not in places];
        if full or len(missing) > 0 {
            fresh = layout([nd.id for nd in g.nodes], g.links, WIDTH, HEIGHT);
            if full or len(missing) == len(g.nodes) {
                pos.current = fresh;
                view.current = [0.0, 0.0, 1.0];
            } else {
                merged: dict[str, list[float]] = {};
                for (key, value) in places.items() {
                    merged[key] = value;
                }
                for id in missing {
                    merged[id] = fresh[id];
                }
                pos.current = merged;
            }
        }
        bump();
    }

    async def load {
        try {
            g = await concept_graph(courseId);
            cmap = g;
            error = "";
            arrange(g, False);
        } except RemoteError as e {
            error = e.detail;
        }
        loading = False;
    }

    async def ask_ai {
        suggesting = True;
        suggest_error = "";
        try {
            suggestions = await suggest_missing_links(courseId);
            suggested = True;
        } except RemoteError as e {
            suggest_error = e.detail;
        }
        suggesting = False;
    }

    async def accept(s: LinkSuggestion) {
        link_error = "";
        try {
            g = await add_link(courseId, s.source, s.target, s.kind, s.reason);
            cmap = g;
            suggestions = [
                x
                for x in suggestions
                if not (x.source == s.source and x.target == s.target)
            ];
            arrange(g, False);
        } except RemoteError as e {
            link_error = e.detail;
        }
    }

    async def accept_all {
        link_error = "";
        remaining = suggestions;
        try {
            for s in remaining {
                g = await add_link(courseId, s.source, s.target, s.kind, s.reason);
                cmap = g;
            }
            suggestions = [];
            if cmap is not None {
                arrange(cmap, False);
            }
        } except RemoteError as e {
            link_error = e.detail;
        }
    }

    async def unlink(l: ConceptLink) {
        link_error = "";
        try {
            g = await remove_link(courseId, l.source, l.target, l.kind);
            cmap = g;
            bump();
        } except RemoteError as e {
            link_error = e.detail;
        }
    }

    def to_svg(e: any) -> list[float] {
        el: any = box.current;
        pt: any = el.createSVGPoint();
        pt.x = e.clientX;
        pt.y = e.clientY;
        local: any = pt.matrixTransform(el.getScreenCTM().inverse());
        x: float = local.x;
        y: float = local.y;
        return [x, y];
    }

    def zoom_at(factor: float, cx: float, cy: float) {
        v = view.current or [0.0, 0.0, 1.0];
        s = max(0.3, min(3.0, v[2] * factor));
        real = s / v[2];
        view.current = [cx - (cx - v[0]) * real, cy - (cy - v[1]) * real, s];
        bump();
    }

    def down_node(e: any, id: str) {
        e.stopPropagation();
        at = to_svg(e);
        p = (pos.current or {}).get(id, [0.0, 0.0]);
        drag.current = {
            "mode": "node",
            "id": id,
            "sx": at[0],
            "sy": at[1],
            "ox": p[0],
            "oy": p[1],
            "moved": False,
        };
        box.current.setPointerCapture(e.pointerId);
    }

    def down_back(e: any) {
        at = to_svg(e);
        v = view.current or [0.0, 0.0, 1.0];
        drag.current = {
            "mode": "pan",
            "id": "",
            "sx": at[0],
            "sy": at[1],
            "ox": v[0],
            "oy": v[1],
            "moved": False,
        };
        box.current.setPointerCapture(e.pointerId);
    }

    def move(e: any) {
        d: any = drag.current;
        if d is None {
            return;
        }
        at = to_svg(e);
        sx: float = d["sx"];
        sy: float = d["sy"];
        ox: float = d["ox"];
        oy: float = d["oy"];
        ddx = at[0] - sx;
        ddy = at[1] - sy;
        if abs(ddx) + abs(ddy) > 4.0 {
            d["moved"] = True;
        }
        v = view.current or [0.0, 0.0, 1.0];
        if d["mode"] == "node" {
            places: dict[str, list[float]] = {};
            for (key, value) in (pos.current or {}).items() {
                places[key] = value;
            }
            places[str(d["id"])] = [ox + ddx / v[2], oy + ddy / v[2]];
            pos.current = places;
        } else {
            view.current = [ox + ddx, oy + ddy, v[2]];
        }
        bump();
    }

    def up(e: any) {
        d: any = drag.current;
        drag.current = None;
        if d is None {
            return;
        }
        if not d["moved"] {
            if d["mode"] == "node" {
                id: str = d["id"];
                selected = "" if selected == id else id;
            } else {
                selected = "";
            }
        }
    }

    async can with [courseId] entry {
        loading = True;
        cmap = None;
        selected = "";
        suggestions = [];
        suggested = False;
        pos.current = {};
        view.current = [0.0, 0.0, 1.0];
        await load();
    }

    can with [loading, cmap] entry {
        el: any = box.current;
        if el is JsNull {
            el = None;
        }
        if el is not None {
            w: float = el.clientWidth;
            h: float = el.clientHeight;
            if w > 200.0 and h > 200.0 and (abs(w - WIDTH) > 20.0 or abs(h - HEIGHT) > 20.0) {
                WIDTH = w;
                HEIGHT = h;
                if cmap is not None {
                    arrange(cmap, True);
                }
            }
        }
        if el is not None and wheel.current is None {
            wheel.current = lambda (e: any) {
                e.preventDefault();
                at = to_svg(e);
                zoom_at(0.9 if e.deltaY > 0 else 1.1, at[0], at[1]);
            };
            el.addEventListener("wheel", wheel.current, {"passive": False});
        }
    }

    can with exit {
        el: any = box.current;
        if el is not None and el is not JsNull and wheel.current is not None {
            el.removeEventListener("wheel", wheel.current);
        }
        wheel.current = None;
    }

    if loading {
        return <Spinner label="Loading the concept map…" />;
    }
    if error != "" {
        return <ErrorBox message={error} onRetry={load} />;
    }
    g: ConceptGraph = cmap if cmap is not None else ConceptGraph(nodes=[], links=[]);
    if len(g.nodes) == 0 {
        return <EmptyState
            icon="🕸"
            title="No concepts yet"
            text="Upload your first notes and StudyGraph will pull out the key concepts and link them into a map."
        >
            <Link to={f"/course/{courseId}/notes"} className="btn btn-primary">Go to Notes</Link>
        </EmptyState>;
    }
    places = pos.current or {};
    v = view.current or [0.0, 0.0, 1.0];
    q = query.strip().lower();
    names: dict[str, str] = {};
    degree: dict[str, int] = {};
    for nd in g.nodes {
        names[nd.id] = nd.name;
        degree[nd.id] = 0;
    }
    for l in g.links {
        degree[l.source] = degree.get(l.source, 0) + 1;
        degree[l.target] = degree.get(l.target, 0) + 1;
    }
    near: list[str] = [selected];
    for l in g.links {
        if l.source == selected {
            near.append(l.target);
        }
        if l.target == selected {
            near.append(l.source);
        }
    }
    chosen: ConceptNode | None = None;
    for nd in g.nodes {
        if nd.id == selected {
            chosen = nd;
        }
    }
    counts: dict[str, int] = {"new": 0, "weak": 0, "learning": 0, "strong": 0};
    for nd in g.nodes {
        lv = level_of(nd.mastery, nd.reviews);
        counts[lv] = counts.get(lv, 0) + 1;
    }

    def radius(id: str) -> float {
        return 9.0 + min(degree.get(id, 0), 8) * 1.3;
    }

    def is_dim(id: str) -> bool {
        if selected != "" {
            return id not in near;
        }
        if q != "" {
            return q not in names.get(id, "").lower();
        }
        return False;
    }

    def edge_line(l: ConceptLink, i: int) -> JsxElement | None {
        a = places.get(l.source);
        b = places.get(l.target);
        if a is None or b is None {
            return None;
        }
        ddx = b[0] - a[0];
        ddy = b[1] - a[1];
        d = math.sqrt(ddx * ddx + ddy * ddy) + 0.01;
        r = radius(l.target) + 4.0;
        ex = b[0] - ddx / d * r;
        ey = b[1] - ddy / d * r;
        hi = selected != "" and (l.source == selected or l.target == selected);
        dim = (selected != "" and not hi)
            or (selected == "" and q != "" and is_dim(l.source) and is_dim(l.target));
        cls = "edge-line "
            + (
                "prereq"
                    if l.kind == "prerequisite_of"
                    else ("part" if l.kind == "part_of" else "rel")
            )
            + (" hi" if hi else "")
            + (" dim" if dim else "");
        marker = "url(#arrow-prereq)"
            if l.kind == "prerequisite_of"
            else ("url(#arrow-part)" if l.kind == "part_of" else "");
        return <line
            key={f"e{i}"}
            x1={a[0]}
            y1={a[1]}
            x2={ex}
            y2={ey}
            className={cls}
            markerEnd={marker if marker != "" else None}
        >
            <title>
                {f"{names.get(l.source, '')} {kind_out(l.kind)} {names.get(l.target, '')}"}
            </title>
        </line>;
    }

    def node_mark(nd: ConceptNode) -> JsxElement | None {
        p = places.get(nd.id);
        if p is None {
            return None;
        }
        r = radius(nd.id);
        lv = level_of(nd.mastery, nd.reviews);
        cls = "node-g" + (" sel" if nd.id == selected else "") + (" dim" if is_dim(nd.id) else "");
        return <g
            key={nd.id}
            className={cls}
            transform={f"translate({p[0]},{p[1]})"}
            onPointerDown={lambda (e: any) { down_node(e, nd.id); }}
        >
            <circle r={r} className={"node-circle fill-" + lv} />
            {<circle r={r * 0.45} className="node-new-dot" /> if lv == "new" else None}
            <text y={r + 14.0} textAnchor="middle" className="node-label">{nd.name}</text>
            <title>{f"{nd.name}: {level_label(lv)}, {int(nd.mastery * 100)}% mastery"}</title>
        </g>;
    }

    def link_row(l: ConceptLink, i: int) -> JsxElement {
        outgoing = l.source == selected;
        other = l.target if outgoing else l.source;
        return <li key={f"l{i}"}>
            <span className="link-kind">{kind_out(l.kind) if outgoing else kind_in(l.kind)} </span>
            <button className="linkish" onClick={lambda { selected = other; }}>
                <b>{names.get(other, "?")}</b>
            </button>
            <button
                className="icon-btn icon-tiny"
                title="Remove this link"
                aria-label="Remove link"
                onClick={lambda { asyncio.create_task(unlink(l)); }}
            >✕</button>
        </li>;
    }

    def suggestion_row(s: LinkSuggestion, i: int) -> JsxElement {
        return <li key={f"s{i}"} className="suggest-item">
            <div className="grow">
                <div><b>{s.source_name}</b> <span className="link-kind">{kind_out(s.kind)}</span> <b
                    >{s.target_name}</b></div>
                <p>{s.reason}</p>
            </div>
            <div className="row">
                <button
                    className="btn btn-small btn-primary"
                    onClick={lambda { asyncio.create_task(accept(s)); }}
                >Add</button>
                <button
                    className="btn btn-small btn-ghost"
                    onClick={lambda { suggestions = [x for x in suggestions if x is not s]; }}
                >Dismiss</button>
            </div>
        </li>;
    }

    detail: JsxElement | None = None;
    if chosen is not None {
        lv = level_of(chosen.mastery, chosen.reviews);
        mine = [l for l in g.links if l.source == chosen.id or l.target == chosen.id];
        detail = <div>
            <div className="row panel-top">
                <h2>{chosen.name}</h2>
                <button
                    className="icon-btn"
                    aria-label="Close details"
                    onClick={lambda { selected = ""; }}
                >✕</button>
            </div>
            <div>
                <span className={"pill pill-" + chosen.difficulty}>{chosen.difficulty}</span>
                <span className={"pill pill-level-" + lv}>{level_label(lv)}</span>
            </div>
            <p className="definition">{chosen.definition}</p>
            <div className="panel-sec">
                <h4>Mastery</h4>
                <div className={"mastery-big bar-" + ("weak" if lv == "new" else lv)}>
                    <div className="bar">
                        <div
                            className="bar-fill"
                            style={{"width": f"{max(int(chosen.mastery * 100), 2)}%"}}
                        ></div>
                    </div>
                    <b>{int(chosen.mastery * 100)}%</b>
                </div>
                <small className="muted">
                    {"Not quizzed yet."
                        if chosen.reviews == 0
                        else f"Reviewed {chosen.reviews} time(s)"
                            + (f" · next review {chosen.due}" if chosen.due != "" else "")}
                </small>
            </div>
            <div className="panel-sec">
                <h4>Linked concepts ({len(mine)})</h4>
                {<ul className="link-list">{[link_row(l, i) for (i, l) in enumerate(mine)]}</ul>
                    if len(mine) > 0
                    else <p className="muted">No links yet. Try “Suggest missing links”.</p>}
            </div>
            <div className="panel-sec">
                <h4>Source notes</h4>
                <ul className="link-list">
                    {[
                        <li key={nr.id}>
                            <Link to={f"/course/{courseId}/notes"}>{nr.title}</Link>
                        </li>
                        for nr in chosen.notes
                    ]}
                </ul>
            </div>
        </div>;
    } else {
        detail = <div>
            <h2>{len(g.nodes)} concepts · {len(g.links)} links</h2>
            <p
                className="muted"
            >Click a concept to see its definition, links, source notes and mastery. Drag concepts to move them, drag the background to pan, scroll to zoom.</p>
            <div className="level-counts">
                <span><i className="dot dot-weak"></i>{counts["weak"]
                        + counts["new"]} weak or new</span>
                <span><i className="dot dot-learning"></i>{counts["learning"]} learning</span>
                <span><i className="dot dot-strong"></i>{counts["strong"]} strong</span>
            </div>
        </div>;
    }

    return <div className="map-tab">
        <div className="map-tools">
            <input
                className="map-search"
                value={query}
                placeholder="Find a concept…"
                onInput={lambda (e: any) { query = e.target.value; }}
                onKeyDown={lambda (e: any) {
                    if e.key == "Enter" {
                        for nd in g.nodes {
                            if q != "" and q in nd.name.lower() and selected == "" {
                                selected = nd.id;
                            }
                        }
                    }
                }}
            />
            <span className="spacer"></span>
            <button
                className="btn btn-small"
                onClick={lambda { arrange(g, True); }}
            >Re-arrange</button>
            <button className="btn btn-small btn-primary" onClick={ask_ai} disabled={suggesting}>
                {"Asking the AI…" if suggesting else "✨ Suggest missing links"}
            </button>
        </div>
        <div className="map-tools">
            <div className="legend">
                <span><i className="dot dot-weak"></i>Weak</span>
                <span><i className="dot dot-learning"></i>Learning</span>
                <span><i className="dot dot-strong"></i>Strong</span>
                <span><i className="leg-line leg-prereq"></i>prerequisite</span>
                <span><i className="leg-line leg-part"></i>part of</span>
                <span><i className="leg-line leg-rel"></i>related</span>
            </div>
        </div>
        <div className="map-wrap">
            <div className="map-canvas">
                <svg
                    ref={box}
                    viewBox={f"0 0 {WIDTH} {HEIGHT}"}
                    className={"panning" if drag.current is not None and version >= 0 else ""}
                    onPointerDown={down_back}
                    onPointerMove={move}
                    onPointerUp={up}
                    onPointerCancel={up}
                >
                    <defs>
                        <marker
                            id="arrow-prereq"
                            viewBox="0 0 10 10"
                            refX="9"
                            refY="5"
                            markerUnits="userSpaceOnUse"
                            markerWidth="11"
                            markerHeight="11"
                            orient="auto-start-reverse"
                        ><path d="M 0 0 L 10 5 L 0 10 z" className="arrow-prereq" /></marker>
                        <marker
                            id="arrow-part"
                            viewBox="0 0 10 10"
                            refX="9"
                            refY="5"
                            markerUnits="userSpaceOnUse"
                            markerWidth="11"
                            markerHeight="11"
                            orient="auto-start-reverse"
                        ><path d="M 0 0 L 10 5 L 0 10 z" className="arrow-part" /></marker>
                    </defs>
                    <g transform={f"translate({v[0]},{v[1]}) scale({v[2]})"}>
                        <g>{[edge_line(l, i) for (i, l) in enumerate(g.links)]}</g>
                        <g>{[node_mark(nd) for nd in g.nodes]}</g>
                    </g>
                </svg>
                <div className="map-zoom">
                    <button
                        className="icon-btn"
                        aria-label="Zoom in"
                        onClick={lambda { zoom_at(1.2, WIDTH / 2.0, HEIGHT / 2.0); }}
                    >+</button>
                    <button
                        className="icon-btn"
                        aria-label="Zoom out"
                        onClick={lambda { zoom_at(0.83, WIDTH / 2.0, HEIGHT / 2.0); }}
                    >−</button>
                    <button
                        className="icon-btn"
                        aria-label="Reset view"
                        onClick={lambda {
                            view.current = [0.0, 0.0, 1.0];
                            bump();
                        }}
                    >⟲</button>
                </div>
                <div
                    className="map-hint"
                >Drag to move · scroll to zoom · click a concept for details</div>
            </div>
            <aside className="panel">
                {<div className="suggest-box">
                    <div className="row">
                        <h3 className="grow">Suggested links</h3>
                        {<button className="btn btn-small" onClick={accept_all}>Add all</button>
                            if len(suggestions) > 1
                            else None}
                    </div>
                    {<p
                        className="muted"
                    >The AI found no missing links. Your map looks well connected.</p>
                        if len(suggestions) == 0
                        else None}
                    <ul className="suggest-list">
                        {[suggestion_row(s, i) for (i, s) in enumerate(suggestions)]}
                    </ul>
                    {<button
                        className="btn btn-small btn-ghost"
                        onClick={lambda {
                            suggested = False;
                            suggestions = [];
                        }}
                    >Close suggestions</button>
                        if len(suggestions) == 0
                        else None}
                </div>
                    if suggested
                    else None}
                {<div className="suggest-box">
                    <Spinner label="Looking for missing links in your notes…" />
                </div>
                    if suggesting
                    else None}
                {<ErrorBox message={suggest_error} onRetry={ask_ai} />
                    if suggest_error != ""
                    else None}
                {<ErrorBox message={link_error} /> if link_error != "" else None}
                {detail}
            </aside>
        </div>
    </div>;
}
