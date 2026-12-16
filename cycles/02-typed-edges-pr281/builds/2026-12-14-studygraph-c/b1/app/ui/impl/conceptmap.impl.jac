impl layout_graph(count: int, pairs: list[list[int]]) -> list[list[float]] {
    pos: list[list[float]] = [];
    spread = 70.0 * math.sqrt(float(max(count, 1)));
    for i in range(count) {
        angle = float(i) * 2.399963;
        r = spread * math.sqrt((float(i) + 0.5) / float(max(count, 1)));
        pos.append([r * math.cos(angle), r * math.sin(angle)]);
    }
    if count < 2 {
        return pos;
    }
    k = 80.0;
    temp = spread / 3.0;
    steps = 260 if count < 120 else 140;
    for step in range(steps) {
        disp: list[list[float]] = [[0.0, 0.0] for i in range(count)];
        for i in range(count) {
            pi = pos[i];
            for j in range(i + 1, count) {
                pj = pos[j];
                dx = pi[0] - pj[0];
                dy = pi[1] - pj[1];
                d2 = dx * dx + dy * dy + 0.01;
                force = (k * k) / d2;
                disp[i][0] += dx * force;
                disp[i][1] += dy * force;
                disp[j][0] -= dx * force;
                disp[j][1] -= dy * force;
            }
        }
        for p in pairs {
            a = p[0];
            b = p[1];
            dx = pos[a][0] - pos[b][0];
            dy = pos[a][1] - pos[b][1];
            d = math.sqrt(dx * dx + dy * dy) + 0.01;
            pull = d / k;
            disp[a][0] -= dx * pull;
            disp[a][1] -= dy * pull;
            disp[b][0] += dx * pull;
            disp[b][1] += dy * pull;
        }
        for i in range(count) {
            disp[i][0] -= pos[i][0] * 0.5;
            disp[i][1] -= pos[i][1] * 0.5;
            dx = disp[i][0];
            dy = disp[i][1];
            d = math.sqrt(dx * dx + dy * dy) + 0.01;
            moved = min(d, temp);
            pos[i][0] += dx / d * moved;
            pos[i][1] += dy / d * moved;
        }
        temp = max(1.0, temp * 0.975);
    }
    return pos;
}

impl relation_text(kind: str, outgoing: bool) -> str {
    if kind == "prerequisite_of" {
        return "Prerequisite of" if outgoing else "Requires";
    }
    if kind == "part_of" {
        return "Part of" if outgoing else "Includes";
    }
    return "Related to";
}

impl short_label(name: str) -> str {
    if len(name) <= 22 {
        return name;
    }
    return name[:20] + "…";
}

impl no_points -> dict[str, list[float]] {
    return {};
}

impl ConceptMap(course_id: str, on_changed: any) -> JsxElement {
    has data: GraphView | None = None;
    has error: str = "";
    has selected: str = "";
    has query: str = "";
    has tick: float = 0.0;
    has version: int = 0;
    has suggesting: bool = False;
    has suggestions: list[LinkInfo] = [];
    has suggest_error: str = "";
    has suggest_done: bool = False;
    has action_error: str = "";
    has viewing_note: str = "";
    has points: Ref[dict[str, list[float]]] = Ref(no_points());
    has view: Ref[dict[str, float]] = Ref({"x": 0.0, "y": 0.0, "k": 1.0});
    has drag: Ref[any] = Ref(None);
    has box: Ref[any] = Ref(None);
    has wheel: Ref[any] = Ref(None);

    async def load {
        try {
            got: GraphView = await get_graph(course_id);
            data = got;
            error = "";
            version = version + 1;
        } except RemoteError as err {
            error = error_text(err);
        }
    }

    def fit {
        el: any = box.current;
        pts = points.current;
        if el is None or pts is None or len(pts) == 0 {
            return;
        }
        w: float = el.clientWidth;
        h: float = el.clientHeight;
        xs = [p[0] for p in pts.values()];
        ys = [p[1] for p in pts.values()];
        bw = max(xs) - min(xs) + 160.0;
        bh = max(ys) - min(ys) + 120.0;
        k = min(w / bw, h / bh, 1.4);
        cx = (max(xs) + min(xs)) / 2.0;
        cy = (max(ys) + min(ys)) / 2.0;
        view.current = {"x": w / 2.0 - cx * k, "y": h / 2.0 - cy * k, "k": k};
        tick = performance.now();
    }

    def zoom_by(factor: float, px: float, py: float) {
        v = view.current;
        if v is None {
            return;
        }
        k = max(0.2, min(3.5, v["k"] * factor));
        gx = (px - v["x"]) / v["k"];
        gy = (py - v["y"]) / v["k"];
        view.current = {"x": px - gx * k, "y": py - gy * k, "k": k};
        tick = performance.now();
    }

    def zoom_center(factor: float) {
        el: any = box.current;
        if el is None {
            return;
        }
        zoom_by(factor, el.clientWidth / 2.0, el.clientHeight / 2.0);
    }

    def local_point(e: any) -> list[float] {
        el: any = box.current;
        rect: any = el.getBoundingClientRect();
        return [float(e.clientX) - float(rect.left), float(e.clientY) - float(rect.top)];
    }

    def node_down(e: any, cid: str) {
        e.stopPropagation();
        drag.current = {
            "mode": "node",
            "id": cid,
            "moved": False,
            "sx": e.clientX,
            "sy": e.clientY,
        };
    }

    def bg_down(e: any) {
        v = view.current;
        drag.current = {
            "mode": "pan",
            "sx": e.clientX,
            "sy": e.clientY,
            "ox": v["x"],
            "oy": v["y"],
            "moved": False,
        };
    }

    def moved(e: any) {
        d: any = drag.current;
        if d is None {
            return;
        }
        dist = abs(float(e.clientX) - float(d["sx"])) + abs(float(e.clientY) - float(d["sy"]));
        if dist > 3.0 {
            d["moved"] = True;
            drag.current = d;
        }
        if not d["moved"] {
            return;
        }
        v = view.current;
        if d["mode"] == "node" {
            p = local_point(e);
            pts = points.current;
            pts[str(d["id"])] = [(p[0] - v["x"]) / v["k"], (p[1] - v["y"]) / v["k"]];
        } else {
            view.current = {
                "x": float(d["ox"]) + float(e.clientX) - float(d["sx"]),
                "y": float(d["oy"]) + float(e.clientY) - float(d["sy"]),
                "k": v["k"],
            };
        }
        tick = performance.now();
    }

    def released(e: any) {
        d: any = drag.current;
        drag.current = None;
        if d is None {
            return;
        }
        if not d["moved"] {
            if d["mode"] == "node" {
                selected = str(d["id"]);
            } else {
                selected = "";
            }
        }
    }

    async def ask_suggestions {
        suggesting = True;
        suggest_error = "";
        suggest_done = False;
        try {
            got: LinkSuggestions = await suggest_links(course_id);
            suggestions = got.links;
            suggest_error = got.error;
            suggest_done = True;
        } except RemoteError as err {
            suggest_error = error_text(err);
        }
        suggesting = False;
    }

    async def accept(link: LinkInfo) {
        action_error = "";
        try {
            done: Outcome = await add_link(course_id, link.source, link.target, link.kind);
            if not done.ok {
                action_error = done.error;
                return;
            }
            suggestions = [
                s
                for s in suggestions
                if not (s.source == link.source and s.target == link.target)
            ];
            await load();
        } except RemoteError as err {
            action_error = error_text(err);
        }
    }

    async def accept_all {
        action_error = "";
        try {
            for link in suggestions {
                await add_link(course_id, link.source, link.target, link.kind);
            }
            suggestions = [];
            suggest_done = False;
            await load();
        } except RemoteError as err {
            action_error = error_text(err);
        }
    }

    async def unlink(a: str, b: str) {
        action_error = "";
        try {
            await remove_link(course_id, a, b);
            await load();
        } except RemoteError as err {
            action_error = error_text(err);
        }
    }

    async can with [course_id] entry {
        data = None;
        selected = "";
        suggestions = [];
        suggest_done = False;
        await load();
    }

    can with [version, data] entry {
        if data is not None {
            old = points.current if points.current is not None else no_points();
            ids = [c.id for c in data.concepts];
            index: dict[str, int] = {};
            for (i, cid) in enumerate(ids) {
                index[cid] = i;
            }
            pairs: list[list[int]] = [];
            for l in data.links {
                if l.source in index and l.target in index {
                    pairs.append([index[l.source], index[l.target]]);
                }
            }
            fresh = len([cid for cid in ids if cid not in old]) > 0 or len(old) == 0;
            if fresh {
                laid = layout_graph(len(ids), pairs);
                table: dict[str, list[float]] = {};
                for (i, cid) in enumerate(ids) {
                    table[cid] = laid[i];
                }
                points.current = table;
                fit();
            } else {
                tick = performance.now();
            }
            el: any = box.current;
            if el is not None and wheel.current is None {
                handler = lambda (e: any) {
                    e.preventDefault();
                    p = local_point(e);
                    zoom_by(1.12 if e.deltaY < 0 else 1.0 / 1.12, p[0], p[1]);
                };
                wheel.current = handler;
                el.addEventListener("wheel", handler, {"passive": False});
            }
        }
    }

    can with exit {
        if box.current is not None and wheel.current is not None {
            box.current.removeEventListener("wheel", wheel.current);
        }
    }

    if error != "" and data is None {
        return <section className="tab-panel">
            <ErrorBox message={error} on_retry={load} />
        </section>;
    }
    if data is None {
        return <section className="tab-panel"><Spinner label="Loading concept map…" /></section>;
    }
    if len(data.concepts) == 0 {
        return <section className="tab-panel">
            <EmptyState
                icon="🕸"
                title="No concepts yet"
                text="Upload your first notes in the Notes tab. StudyGraph will pull out the key concepts and link them into a map here."
            />
        </section>;
    }

    seen = tick;
    pts = points.current if points.current is not None else no_points();
    v = view.current if view.current is not None else {"x": 0.0, "y": 0.0, "k": 1.0};
    by_id: dict[str, ConceptInfo] = {};
    degree: dict[str, int] = {};
    for c in data.concepts {
        by_id[c.id] = c;
        degree[c.id] = 0;
    }
    for l in data.links {
        if l.source in degree {
            degree[l.source] = degree[l.source] + 1;
        }
        if l.target in degree {
            degree[l.target] = degree[l.target] + 1;
        }
    }
    near: list[str] = [];
    if selected != "" {
        near = [selected];
        for l in data.links {
            if l.source == selected {
                near.append(l.target);
            }
            if l.target == selected {
                near.append(l.source);
            }
        }
    }
    q = query.strip().lower();
    matches = [c.id for c in data.concepts if q != "" and q in c.name.lower()];

    zoom = max(0.3, min(v["k"], 1.0));
    grow = 1.0 / math.sqrt(zoom);
    font = 11.5 / zoom;
    lines: list[any] = [];
    for (i, l) in enumerate(data.links) {
        if l.source in pts and l.target in pts {
            a = pts[l.source];
            b = pts[l.target];
            dx = b[0] - a[0];
            dy = b[1] - a[1];
            d = math.sqrt(dx * dx + dy * dy) + 0.01;
            rb = (12.0 + min(10.0, float(degree.get(l.target, 0)) * 1.5)) * grow + 4.0;
            ex = b[0] - dx / d * rb;
            ey = b[1] - dy / d * rb;
            dim = selected != "" and not (l.source == selected or l.target == selected);
            lines.append(
                <line
                    key={"l" + str(i)}
                    x1={a[0]}
                    y1={a[1]}
                    x2={ex}
                    y2={ey}
                    className={"map-link " + l.kind + (" dim" if dim else "") + (" hot" if selected != "" and not dim else "")}
                    markerEnd={"url(#arrow-" + l.kind + ")" if l.kind != "related_to" else None}
                />,
            );
        }
    }

    circles: list[any] = [];
    for c in data.concepts {
        if c.id in pts {
            p = pts[c.id];
            r = (12.0 + min(10.0, float(degree.get(c.id, 0)) * 1.5)) * grow;
            band = mastery_band(c.mastery, c.reviews);
            dim = (selected != "" and c.id not in near) or (q != "" and c.id not in matches);
            circles.append(
                <g
                    key={c.id}
                    className={"map-node " + band + (" dim" if dim else "") + (" selected" if c.id == selected else "") + (" match" if c.id in matches else "")}
                    transform={f"translate({p[0]},{p[1]})"}
                    onPointerDown={lambda (e: any) { node_down(e, c.id); }}
                >
                    <title>{c.name + " — " + mastery_label(c.mastery, c.reviews)}</title>
                    <circle r={r} />
                    <text
                        y={r + font + 2.0}
                        textAnchor="middle"
                        className="map-label"
                        style={{"fontSize": str(font) + "px"}}
                    >{short_label(c.name)}</text>
                </g>,
            );
        }
    }

    panel: any = <div className="map-panel-empty muted">
        <p><strong
            >Click a concept</strong> to see its definition, linked concepts, source notes and mastery.</p>
        <p
            className="small"
        >Drag to move around, scroll or use the buttons to zoom, and drag a concept to rearrange the map.</p>
    </div>;
    if selected != "" and selected in by_id {
        c = by_id[selected];
        band = mastery_band(c.mastery, c.reviews);
        related: list[any] = [];
        for l in data.links {
            if l.source == c.id and l.target in by_id {
                other = by_id[l.target];
                related.append(
                    <li key={"o" + other.id}>
                        <span className="rel-kind">{relation_text(l.kind, True)}</span>
                        <button className="link-btn" onClick={lambda { selected = other.id; }}>
                            {other.name}
                        </button>
                        <button
                            className="icon-btn small"
                            title="Remove this link"
                            aria-label="Remove this link"
                            onClick={lambda { unlink(c.id, other.id) }}
                        >✕</button>
                    </li>,
                );
            } elif l.target == c.id and l.source in by_id {
                other = by_id[l.source];
                related.append(
                    <li key={"i" + other.id}>
                        <span className="rel-kind">{relation_text(l.kind, False)}</span>
                        <button className="link-btn" onClick={lambda { selected = other.id; }}>
                            {other.name}
                        </button>
                        <button
                            className="icon-btn small"
                            title="Remove this link"
                            aria-label="Remove this link"
                            onClick={lambda { unlink(other.id, c.id) }}
                        >✕</button>
                    </li>,
                );
            }
        }
        panel = <div className="concept-detail">
            <div className="detail-head">
                <h3>{c.name}</h3>
                <button
                    className="icon-btn small"
                    onClick={lambda { selected = ""; }}
                    aria-label="Close details"
                >✕</button>
            </div>
            <div className="detail-tags">
                <span className={"diff " + c.difficulty}>{c.difficulty}</span>
                <span className={"band " + band}>{mastery_label(c.mastery, c.reviews)}</span>
            </div>
            <div className="mastery-row">
                <div className="meter">
                    <div className={"meter-fill " + band} style={{"width": pct(c.mastery)}}></div>
                </div>
                <span className="small">{pct(c.mastery)} mastery</span>
            </div>
            <p className="muted small">
                {f"Reviewed {c.reviews} times · " if c.reviews > 0 else ""}
                {"Due for review now" if c.due else "Next review " + when(c.next_review)}
            </p>
            <p className="definition">
                {c.definition if c.definition != "" else "No definition found in the notes."}
            </p>
            <h4>Linked concepts</h4>
            {<ul className="rel-list">{related}</ul>
                if len(related) > 0
                else <p className="muted small">No links yet. Try “Suggest missing links”.</p>}
            <h4>Source notes</h4>
            <ul className="src-list">
                {[
                    <li key={n.id}>
                        <button
                            className="link-btn"
                            onClick={lambda { viewing_note = n.id; }}
                        >📄 {n.title}</button>
                    </li>
                    for n in c.notes
                ]}
            </ul>
        </div>;
    }

    suggest_box: any = None;
    if suggesting {
        suggest_box = <div className="card suggest-card">
            <Spinner label="Asking the AI for missing links…" />
        </div>;
    } elif suggest_error != "" {
        suggest_box = <ErrorBox message={suggest_error} on_retry={ask_suggestions} />;
    } elif suggest_done {
        suggest_box = <div className="card suggest-card">
            <div className="suggest-head">
                <h3>Suggested links</h3>
                <div className="row-end">
                    {<button className="btn btn-primary small" onClick={accept_all}>Add all</button>
                        if len(suggestions) > 0
                        else None}
                    <button
                        className="btn btn-ghost small"
                        onClick={lambda {
                            suggest_done = False;
                            suggestions = [];
                        }}
                    >Close</button>
                </div>
            </div>
            {<p
                className="muted small"
            >The AI found no important missing links. Your map looks well connected.</p>
                if len(suggestions) == 0
                else None}
            <ul className="suggest-list">
                {[
                    <li key={s.source + s.target}>
                        <div>
                            <strong>{by_id[s.source].name if s.source in by_id else "?"}</strong>
                            <span className="rel-kind"> {relation_text(
                                    s.kind, True
                                ).lower()} </span>
                            <strong>{by_id[s.target].name if s.target in by_id else "?"}</strong>
                            {<div className="muted small">{s.reason}</div>
                                if s.reason != ""
                                else None}
                        </div>
                        <div className="row-end">
                            <button
                                className="btn btn-secondary small"
                                onClick={lambda { accept(s) }}
                            >Add</button>
                            <button
                                className="btn btn-ghost small"
                                onClick={lambda { suggestions = [x for x in suggestions if x != s]; }}
                            >Dismiss</button>
                        </div>
                    </li>
                    for s in suggestions
                ]}
            </ul>
        </div>;
    }

    return <section className="tab-panel" data-tick={seen}>
        <div className="map-toolbar">
            <input
                className="map-search"
                value={query}
                placeholder="Search concepts…"
                onInput={lambda (e: any) { query = e.target.value; }}
                aria-label="Search concepts"
            />
            <div className="map-zoom">
                <button
                    className="icon-btn"
                    onClick={lambda { zoom_center(1.25); }}
                    aria-label="Zoom in"
                    title="Zoom in"
                >＋</button>
                <button
                    className="icon-btn"
                    onClick={lambda { zoom_center(0.8); }}
                    aria-label="Zoom out"
                    title="Zoom out"
                >－</button>
                <button
                    className="icon-btn"
                    onClick={fit}
                    aria-label="Fit to view"
                    title="Fit to view"
                >⤢</button>
            </div>
            <button className="btn btn-primary" onClick={ask_suggestions} disabled={suggesting}>
                {"Thinking…" if suggesting else "✦ Suggest missing links"}
            </button>
        </div>
        {suggest_box}
        {<div className="inline-error" role="alert">{action_error}</div>
            if action_error != ""
            else None}
        <div className="map-layout">
            <div className="map-canvas card" ref={box}>
                <svg
                    width="100%"
                    height="100%"
                    onPointerDown={bg_down}
                    onPointerMove={moved}
                    onPointerUp={released}
                    onPointerLeave={released}
                >
                    <defs>
                        <marker
                            id="arrow-prerequisite_of"
                            viewBox="0 0 10 10"
                            refX="9"
                            refY="5"
                            markerWidth="7"
                            markerHeight="7"
                            orient="auto-start-reverse"
                        >
                            <path d="M 0 0 L 10 5 L 0 10 z" className="arrow prerequisite_of" />
                        </marker>
                        <marker
                            id="arrow-part_of"
                            viewBox="0 0 10 10"
                            refX="9"
                            refY="5"
                            markerWidth="7"
                            markerHeight="7"
                            orient="auto-start-reverse"
                        ><path d="M 0 0 L 10 5 L 0 10 z" className="arrow part_of" /></marker>
                    </defs>
                    <g transform={f"translate({v['x']},{v['y']}) scale({v['k']})"}>
                        {lines}
                        {circles}
                    </g>
                </svg>
                <div className="map-legend">
                    <span><i className="sw weak"></i>Weak</span>
                    <span><i className="sw learning"></i>Learning</span>
                    <span><i className="sw strong"></i>Strong</span>
                    <span><i className="sw new"></i>New</span>
                    <span><i className="ln prerequisite_of"></i>prerequisite of</span>
                    <span><i className="ln part_of"></i>part of</span>
                    <span><i className="ln related_to"></i>related to</span>
                </div>
            </div>
            <aside className="map-panel card">{panel}</aside>
        </div>
        {<NoteViewer note_id={viewing_note} on_close={lambda { viewing_note = ""; }} />
            if viewing_note != ""
            else None}
    </section>;
}
