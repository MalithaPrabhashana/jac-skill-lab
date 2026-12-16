impl layout_positions(
    concepts: list[ConceptInfo], links: list[LinkInfo]
) -> dict[str, list[float]] {
    n = len(concepts);
    idx: dict[str, int] = {};
    xs: list[float] = [];
    ys: list[float] = [];
    for (i, c) in enumerate(concepts) {
        angle = i * 2.399963;
        r = 36.0 * math.sqrt(i + 1.0);
        xs.append(r * math.cos(angle));
        ys.append(r * math.sin(angle));
        idx[c.id] = i;
    }
    pairs: list[list[int]] = [];
    for l in links {
        if l.source in idx and l.target in idx {
            pairs.append([idx[l.source], idx[l.target]]);
        }
    }
    iters = 300 if n < 60 else (180 if n < 140 else 100);
    ideal = 125.0;
    for it in range(iters) {
        temp = 1.0 - it / iters;
        fx: list[float] = [0.0 for _ in range(n)];
        fy: list[float] = [0.0 for _ in range(n)];
        for i in range(n) {
            for j in range(i + 1, n) {
                dx = xs[i] - xs[j];
                dy = ys[i] - ys[j];
                d2 = dx * dx + dy * dy + 0.01;
                d = math.sqrt(d2);
                f = 26000.0 / d2;
                fx[i] += dx / d * f;
                fy[i] += dy / d * f;
                fx[j] -= dx / d * f;
                fy[j] -= dy / d * f;
            }
        }
        for p in pairs {
            a = p[0];
            b = p[1];
            dx = xs[b] - xs[a];
            dy = ys[b] - ys[a];
            d = math.sqrt(dx * dx + dy * dy) + 0.01;
            f = (d - ideal) * 0.06;
            fx[a] += dx / d * f;
            fy[a] += dy / d * f;
            fx[b] -= dx / d * f;
            fy[b] -= dy / d * f;
        }
        cap = 14.0 * temp + 0.6;
        for i in range(n) {
            gx = fx[i] - xs[i] * 0.012;
            gy = fy[i] - ys[i] * 0.012;
            m = math.sqrt(gx * gx + gy * gy);
            if m > cap {
                gx = gx / m * cap;
                gy = gy / m * cap;
            }
            xs[i] += gx;
            ys[i] += gy;
        }
    }
    pos: dict[str, list[float]] = {};
    for c in concepts {
        i = idx[c.id];
        pos[c.id] = [xs[i], ys[i]];
    }
    return pos;
}

impl fit_box(pos: dict[str, list[float]], aspect: float) -> list[float] {
    if len(pos) == 0 {
        return [-200.0, -150.0, 400.0, 300.0];
    }
    minx = 1000000.0;
    miny = 1000000.0;
    maxx = -1000000.0;
    maxy = -1000000.0;
    for p in pos.values() {
        minx = min(minx, p[0]);
        miny = min(miny, p[1]);
        maxx = max(maxx, p[0]);
        maxy = max(maxy, p[1]);
    }
    pad = 95.0;
    w = max(maxx - minx + pad * 2, 300.0);
    h = max(maxy - miny + pad * 2, 220.0);
    if w / h < aspect {
        w = h * aspect;
    } else {
        h = w / aspect;
    }
    cx = (minx + maxx) / 2;
    cy = (miny + maxy) / 2;
    return [cx - w / 2, cy - h / 2, w, h];
}

impl inverse_relation(relation: str) -> str {
    if relation == "prerequisite of" {
        return "requires";
    }
    if relation == "part of" {
        return "has part";
    }
    return "related to";
}

impl link_class(relation: str) -> str {
    if relation == "prerequisite of" {
        return "map-link prereq";
    }
    if relation == "part of" {
        return "map-link part";
    }
    return "map-link";
}

impl short_name(name: str) -> str {
    return name if len(name) <= 24 else name[:22] + "…";
}

impl ConceptMapTab(course_id: str) -> JsxElement {
    has data: ConceptMap | None = None;
    has loading: bool = True;
    has error: str = "";
    has pos: dict[str, list[float]] = {};
    has vb: list[float] = [-200.0, -150.0, 400.0, 300.0];
    has selected: str = "";
    has query: str = "";
    has suggestions: list[LinkSuggestion] = [];
    has sugg_loading: bool = False;
    has sugg_error: str = "";
    has sugg_done: bool = False;
    has viewing: NoteText | None = None;
    has svg: Ref[any] = Ref(None);
    has drag: Ref[dict[str, any]] = Ref(None);
    has fit_pending: Ref[bool] = Ref(False);

    def aspect -> float {
        el = svg.current;
        if el is None {
            return 1.6;
        }
        box: any = el.getBoundingClientRect();
        if box.width < 10 or box.height < 10 {
            return 1.6;
        }
        return box.width / box.height;
    }

    async def load(keep: bool = False) {
        try {
            got = await concept_map(course_id);
            fresh: dict[str, list[float]] = {};
            missing: list[ConceptInfo] = [];
            if keep {
                for c in got.concepts {
                    if c.id in pos {
                        fresh[c.id] = pos[c.id];
                    } else {
                        missing.append(c);
                    }
                }
            }
            if not keep or len(missing) > 0 {
                fresh = layout_positions(got.concepts, got.links);
                vb = fit_box(fresh, aspect());
                fit_pending.current = True;
            }
            pos = fresh;
            data = got;
            error = "";
        } except RemoteError as e {
            error = e.detail;
        }
        loading = False;
    }

    can with [data, pos] entry {
        if fit_pending.current and svg.current is not None {
            fit_pending.current = False;
            vb = fit_box(pos, aspect());
        }
    }

    async can with [course_id] entry {
        loading = True;
        selected = "";
        suggestions = [];
        sugg_done = False;
        await load();
    }

    def zoom(factor: float) {
        cx = vb[0] + vb[2] / 2;
        cy = vb[1] + vb[3] / 2;
        w = vb[2] * factor;
        h = vb[3] * factor;
        vb = [cx - w / 2, cy - h / 2, w, h];
    }

    def scale_ratio -> float {
        el = svg.current;
        if el is None {
            return 1.0;
        }
        box: any = el.getBoundingClientRect();
        if box.width < 1 {
            return 1.0;
        }
        return max(vb[2] / box.width, vb[3] / box.height);
    }

    def down_bg(e: any) {
        drag.current = {"mode": "pan", "x": e.clientX, "y": e.clientY};
    }

    def down_node(e: any, cid: str) {
        e.stopPropagation();
        selected = cid;
        drag.current = {"mode": "node", "id": cid, "x": e.clientX, "y": e.clientY};
    }

    def move(e: any) {
        d = drag.current;
        if d is None {
            return;
        }
        r = scale_ratio();
        dx: float = (e.clientX - d["x"]) * r;
        dy: float = (e.clientY - d["y"]) * r;
        drag.current = {"mode": d["mode"], "id": d.get("id", ""), "x": e.clientX, "y": e.clientY};
        if d["mode"] == "pan" {
            vb = [vb[0] - dx, vb[1] - dy, vb[2], vb[3]];
        } else {
            cid: str = d["id"];
            fresh: dict[str, list[float]] = {};
            for (k, v) in pos.items() {
                fresh[k] = v;
            }
            p = pos.get(cid);
            if p is not None {
                fresh[cid] = [p[0] + dx, p[1] + dy];
            }
            pos = fresh;
        }
    }

    def up(e: any) {
        drag.current = None;
    }

    async def ask_suggestions {
        sugg_loading = True;
        sugg_error = "";
        try {
            got = await suggest_missing_links(course_id);
            if got.error != "" {
                sugg_error = got.error;
            } else {
                suggestions = got.suggestions;
                sugg_done = True;
            }
        } except RemoteError as e {
            sugg_error = e.detail;
        }
        sugg_loading = False;
    }

    async def accept(s: LinkSuggestion) {
        try {
            await add_link(course_id, s.source_id, s.target_id, s.relation);
            suggestions = [
                x
                for x in suggestions
                if not (x.source_id == s.source_id and x.target_id == s.target_id)
            ];
            await load(True);
        } except RemoteError as e {
            sugg_error = e.detail;
        }
    }

    async def accept_all {
        for s in suggestions {
            try {
                await add_link(course_id, s.source_id, s.target_id, s.relation);
            } except RemoteError as e {
                sugg_error = e.detail;
            }
        }
        suggestions = [];
        await load(True);
    }

    def dismiss(s: LinkSuggestion) {
        suggestions = [
            x
            for x in suggestions
            if not (x.source_id == s.source_id and x.target_id == s.target_id)
        ];
    }

    async def unlink(link_id: str) {
        try {
            await delete_link(link_id);
            await load(True);
        } except RemoteError as e {
            window.alert(e.detail);
        }
    }

    async def open_source(note_id: str) {
        try {
            viewing = await get_note(note_id);
        } except RemoteError as e {
            window.alert(e.detail);
        }
    }

    def pick_search(e: any) {
        e.preventDefault();
        q = query.strip().lower();
        if q == "" or data is None {
            return;
        }
        for c in data.concepts {
            if q in c.name.lower() {
                selected = c.id;
                p = pos.get(c.id);
                if p is not None {
                    vb = [p[0] - vb[2] / 2, p[1] - vb[3] / 2, vb[2], vb[3]];
                }
                return;
            }
        }
    }

    if loading {
        return <Spinner label="Loading the concept map…" />;
    }
    if error != "" {
        return <ErrorBox
            message={error}
            onRetry={lambda { load() }}
            title="Couldn't load the concept map"
        />;
    }
    if data is None or len(data.concepts) == 0 {
        return <EmptyState
            icon="🕸️"
            title="No concepts yet"
            text="Upload notes in the Notes tab. StudyGraph pulls out the key concepts and links them here."
        >
            <Link to={"/course/" + course_id + "/notes"} className="btn primary">Go to Notes</Link>
        </EmptyState>;
    }
    m: ConceptMap = data;
    by_id: dict[str, ConceptInfo] = {};
    for c in m.concepts {
        by_id[c.id] = c;
    }
    degree: dict[str, int] = {};
    neighbors: list[str] = [];
    for l in m.links {
        degree[l.source] = degree.get(l.source, 0) + 1;
        degree[l.target] = degree.get(l.target, 0) + 1;
        if selected != "" and l.source == selected {
            neighbors.append(l.target);
        }
        if selected != "" and l.target == selected {
            neighbors.append(l.source);
        }
    }
    sel = by_id.get(selected);
    weak = len([c for c in m.concepts if c.reviews == 0 or c.mastery < 0.4]);
    learning = len([
        c
        for c in m.concepts
        if c.reviews > 0 and c.mastery >= 0.4 and c.mastery < 0.75
    ]);
    strong = len([c for c in m.concepts if c.reviews > 0 and c.mastery >= 0.75]);

    def radius(cid: str) -> float {
        return 9.0 + min(9.0, degree.get(cid, 0) * 1.6);
    }

    def link_line(l: LinkInfo) -> JsxElement | None {
        a = pos.get(l.source);
        b = pos.get(l.target);
        if a is None or b is None {
            return None;
        }
        dx = b[0] - a[0];
        dy = b[1] - a[1];
        d = math.sqrt(dx * dx + dy * dy) + 0.01;
        rb = radius(l.target) + 4.0;
        ra = radius(l.source);
        x1 = a[0] + dx / d * ra;
        y1 = a[1] + dy / d * ra;
        x2 = b[0] - dx / d * rb;
        y2 = b[1] - dy / d * rb;
        cls = link_class(l.relation);
        if selected != "" {
            cls = cls + (" hl" if l.source == selected or l.target == selected else " dim");
        }
        return <line
            key={l.id}
            className={cls}
            x1={x1}
            y1={y1}
            x2={x2}
            y2={y2}
            markerEnd={"url(#arrow)" if l.relation != "related to" else None}
        >
            <title>{by_id[l.source].name
                    if l.source in by_id
                    else ""} {l.relation} {by_id[l.target].name
                    if l.target in by_id
                    else ""}</title>
        </line>;
    }

    def node_dot(c: ConceptInfo) -> JsxElement | None {
        p = pos.get(c.id);
        if p is None {
            return None;
        }
        cls = "map-node";
        if c.id == selected {
            cls = cls + " selected";
        } elif selected != "" and c.id not in neighbors {
            cls = cls + " dim";
        }
        r = radius(c.id);
        return <g
            key={c.id}
            className={cls}
            transform={"translate(" + str(p[0]) + "," + str(p[1]) + ")"}
            onPointerDown={lambda (e: any) { down_node(e, c.id); }}
        >
            <circle r={r} fill={mastery_color(c.mastery, c.reviews)}>
                <title>{c.name} · {mastery_label(c.mastery, c.reviews)} {pct(c.mastery)
                        if c.reviews > 0
                        else ""}</title>
            </circle>
            <text y={r + 14} textAnchor="middle">{short_name(c.name)}</text>
        </g>;
    }

    def relation_rows(cid: str) -> list[JsxElement] {
        rows: list[JsxElement] = [];
        for l in m.links {
            other = "";
            label = "";
            if l.source == cid {
                other = l.target;
                label = l.relation;
            } elif l.target == cid {
                other = l.source;
                label = inverse_relation(l.relation);
            }
            if other != "" and other in by_id {
                o = by_id[other];
                rows.append(
                    <span key={l.id} className="chip" onClick={lambda { selected = other; }}>
                        <span className="rel">{label}</span>
                        {o.name}
                        <button
                            className="btn ghost small"
                            style={{"padding": "0 4px", "marginLeft": "4px"}}
                            title="Remove this link"
                            onClick={lambda (e: any) {
                                e.stopPropagation();
                                asyncio.create_task(unlink(l.id));
                            }}
                        >×</button>
                    </span>,
                );
            }
        }
        return rows;
    }

    detail = <div className="card detail">
        <h3>Concept details</h3>
        <p
            className="muted small"
        >Click a concept on the map to see its definition, links, source notes and mastery. Drag to move around, drag a concept to rearrange.</p>
        <div className="row small" style={{"gap": "14px"}}>
            <span><span
                    className="legend-dot"
                    style={{"background": "var(--red)"}}
                />{weak} weak / new</span>
            <span><span
                    className="legend-dot"
                    style={{"background": "var(--yellow)"}}
                />{learning} learning</span>
            <span><span
                    className="legend-dot"
                    style={{"background": "var(--green)"}}
                />{strong} strong</span>
        </div>
        <div className="detail-sec">
            <h4>Weakest concepts</h4>
            <div className="chip-list">
                {[
                    <span key={c.id} className="chip" onClick={lambda { selected = c.id; }}>
                        {c.name}
                    </span>
                    for c in sorted(
                        m.concepts,
                        key=lambda (c: ConceptInfo) -> float {
                            (c.mastery - 0.6) if c.reviews > 0 else -0.5
                        },
                    )[:10]
                ]}
            </div>
        </div>
    </div>;
    if sel is not None {
        s: ConceptInfo = sel;
        detail = <div className="card detail">
            <div className="row between">
                <h3 style={{"margin": "0"}}>{s.name}</h3>
                <button
                    className="btn ghost icon small"
                    aria-label="Close details"
                    onClick={lambda { selected = ""; }}
                >✕</button>
            </div>
            <div className="row" style={{"margin": "8px 0"}}>
                <span className={"badge " + mastery_tone(s.mastery, s.reviews)}>
                    {mastery_label(s.mastery, s.reviews)}
                </span>
                <span className="badge">{s.difficulty}</span>
            </div>
            <p>{s.definition}</p>
            <div className="detail-sec">
                <h4>Mastery</h4>
                <div className="row between small muted">
                    <span>{pct(s.mastery) if s.reviews > 0 else "Not quizzed yet"}</span>
                    <span>{str(s.reviews) + " reviews" if s.reviews > 0 else ""}</span>
                </div>
                <Meter value={s.mastery} color={mastery_color(s.mastery, s.reviews)} />
                <div className="small muted" style={{"marginTop": "6px"}}>
                    {("Due for review now" if s.due_now else "Next review " + short_date(s.due))
                        if s.reviews > 0
                        else "Due for its first review"}
                </div>
            </div>
            <div className="detail-sec">
                <h4>Linked concepts</h4>
                {<div className="chip-list">{relation_rows(s.id)}</div>
                    if s.id in neighbors or s.id in degree
                    else <p className="small muted">No links yet. Try “Suggest missing links”.</p>}
            </div>
            <div className="detail-sec">
                <h4>Source notes</h4>
                <div className="chip-list">
                    {[
                        <span
                            key={r.id}
                            className="chip"
                            onClick={lambda { open_source(r.id) }}
                        >📄 {r.title}</span>
                        for r in s.sources
                    ]}
                </div>
            </div>
        </div>;
    }

    return <div className="stack">
        <form className="row" onSubmit={pick_search}>
            <input
                className="input"
                style={{"maxWidth": "320px"}}
                placeholder="Find a concept…"
                value={query}
                onInput={lambda (e: any) { query = e.target.value; }}
            />
            <button className="btn small" type="submit">Find</button>
            <span className="spacer" />
            <span className="small muted">{len(m.concepts)} concepts · {len(m.links)} links</span>
        </form>
        <div className="map-layout">
            <div className="map-box">
                <svg
                    ref={svg}
                    className="map-svg"
                    viewBox={" ".join([str(v) for v in vb])}
                    onPointerDown={down_bg}
                    onPointerMove={move}
                    onPointerUp={up}
                    onPointerLeave={up}
                    onClick={lambda (e: any) {
                        if e.target == svg.current {
                            selected = "";
                        }
                    }}
                >
                    <defs>
                        <marker
                            id="arrow"
                            viewBox="0 0 10 10"
                            refX="9"
                            refY="5"
                            markerWidth="7"
                            markerHeight="7"
                            orient="auto-start-reverse"
                        ><path d="M 0 0 L 10 5 L 0 10 z" fill="var(--accent)" /></marker>
                    </defs>
                    <g>{[link_line(l) for l in m.links]}</g>
                    <g>{[node_dot(c) for c in m.concepts]}</g>
                </svg>
                <div className="map-tools">
                    <button
                        className="btn small icon"
                        title="Zoom in"
                        aria-label="Zoom in"
                        onClick={lambda { zoom(0.8); }}
                    >＋</button>
                    <button
                        className="btn small icon"
                        title="Zoom out"
                        aria-label="Zoom out"
                        onClick={lambda { zoom(1.25); }}
                    >－</button>
                    <button
                        className="btn small"
                        title="Fit the map"
                        onClick={lambda { vb = fit_box(pos, aspect()); }}
                    >Fit</button>
                    <button
                        className="btn small"
                        title="Lay the map out again"
                        onClick={lambda { pos = layout_positions(m.concepts, m.links); }}
                    >Re-layout</button>
                </div>
                <div className="map-legend">
                    <span><span
                            className="legend-dot"
                            style={{"background": "var(--red)"}}
                        />Weak</span>
                    <span><span
                            className="legend-dot"
                            style={{"background": "var(--yellow)"}}
                        />Learning</span>
                    <span><span
                            className="legend-dot"
                            style={{"background": "var(--green)"}}
                        />Strong</span>
                    <span className="hide-mobile">→ prerequisite / part of · — related</span>
                </div>
            </div>
            {detail}
        </div>
        <div className="card">
            <div className="card-title">
                <div>
                    <h3>Missing links</h3>
                    <p
                        className="small muted"
                        style={{"margin": "0"}}
                    >Ask the AI to spot connections between concepts that the map is missing.</p>
                </div>
                <div className="row">
                    {<button className="btn small" onClick={accept_all}>Accept all</button>
                        if len(suggestions) > 1
                        else None}
                    <button
                        className="btn primary"
                        disabled={sugg_loading}
                        onClick={ask_suggestions}
                    >{"Thinking…" if sugg_loading else "✨ Suggest missing links"}</button>
                </div>
            </div>
            {<Spinner label="Looking for missing links…" /> if sugg_loading else None}
            {<ErrorBox
                message={sugg_error}
                onRetry={ask_suggestions}
                title="Couldn't suggest links"
            />
                if sugg_error != "" and not sugg_loading
                else None}
            {<p
                className="small muted"
            >No new links to suggest: the map already covers the connections the AI found.</p>
                if sugg_done and len(suggestions) == 0 and not sugg_loading and sugg_error == ""
                else None}
            <div>
                {[
                    <div key={x.source_id + x.target_id} className="suggestion">
                        <div className="grow">
                            <div><strong>{x.source_name}</strong> <span className="muted">
                                    {x.relation}
                                </span> <strong>{x.target_name}</strong></div>
                            <div className="small muted">{x.reason}</div>
                        </div>
                        <button
                            className="btn small primary"
                            onClick={lambda { accept(x) }}
                        >Accept</button>
                        <button
                            className="btn small"
                            onClick={lambda { dismiss(x); }}
                        >Dismiss</button>
                    </div>
                    for x in suggestions
                ]}
            </div>
        </div>
        {<NoteViewer note={viewing} onClose={lambda { viewing = None; }} />
            if viewing is not None
            else None}
    </div>;
}
