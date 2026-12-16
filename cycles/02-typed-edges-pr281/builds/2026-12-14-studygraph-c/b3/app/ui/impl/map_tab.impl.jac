impl layout(
    concepts: list[ConceptInfo],
    links: list[LinkInfo],
    w: float,
    h: float,
    start: dict[str, list[float]],
) -> dict[str, list[float]] {
    n = len(concepts);
    pos: dict[str, list[float]] = {};
    if n == 0 {
        return pos;
    }
    cx = w / 2.0;
    cy = h / 2.0;
    known = 0;
    for (i, c) in enumerate(concepts) {
        if c.id in start {
            pos[c.id] = [start[c.id][0], start[c.id][1]];
            known += 1;
        } else {
            angle = i * 2.399963;
            radius = 30.0 + 22.0 * math.sqrt(i + 1.0);
            pos[c.id] = [cx + radius * math.cos(angle), cy + radius * math.sin(angle)];
        }
    }
    ids = [c.id for c in concepts];
    pairs: list[list[str]] = [
        [l.source, l.target]
        for l in links
        if l.source in pos and l.target in pos
    ];
    area = max(w * h, 200000.0);
    k = min(math.sqrt(area / n) * 0.6, 110.0);
    rounds = 60 if known == n else 320;
    temp = (w / 12.0) if known < n else 12.0;
    for step in range(rounds) {
        disp: dict[str, list[float]] = {};
        for a in ids {
            disp[a] = [0.0, 0.0];
        }
        for i in range(n) {
            a = ids[i];
            pa = pos[a];
            for j in range(i + 1, n) {
                b = ids[j];
                pb = pos[b];
                dx = pa[0] - pb[0];
                dy = pa[1] - pb[1];
                dist = math.sqrt(dx * dx + dy * dy) + 0.01;
                force = (k * k) / dist if dist < k * 4.0 else (k * k) / dist * 0.2;
                fx = dx / dist * force;
                fy = dy / dist * force;
                disp[a] = [disp[a][0] + fx, disp[a][1] + fy];
                disp[b] = [disp[b][0] - fx, disp[b][1] - fy];
            }
        }
        for p in pairs {
            pa = pos[p[0]];
            pb = pos[p[1]];
            dx = pa[0] - pb[0];
            dy = pa[1] - pb[1];
            dist = math.sqrt(dx * dx + dy * dy) + 0.01;
            force = (dist * dist) / k;
            fx = dx / dist * force;
            fy = dy / dist * force;
            disp[p[0]] = [disp[p[0]][0] - fx, disp[p[0]][1] - fy];
            disp[p[1]] = [disp[p[1]][0] + fx, disp[p[1]][1] + fy];
        }
        for a in ids {
            pa = pos[a];
            gx = (cx - pa[0]) * 0.14;
            gy = (cy - pa[1]) * 0.2;
            dx = disp[a][0] + gx;
            dy = disp[a][1] + gy;
            dist = math.sqrt(dx * dx + dy * dy) + 0.01;
            moved = min(dist, temp);
            pos[a] = [pa[0] + dx / dist * moved, pa[1] + dy / dist * moved];
        }
        temp = max(temp * 0.985, 1.5);
    }
    return pos;
}

impl fit_view(pos: dict[str, list[float]], w: float, h: float) -> list[float] {
    if len(pos) == 0 {
        return [0.0, 0.0, 1.0];
    }
    xs = [p[0] for p in pos.values()];
    ys = [p[1] for p in pos.values()];
    minx = min(xs) - 70.0;
    maxx = max(xs) + 70.0;
    miny = min(ys) - 110.0;
    maxy = max(ys) + 60.0;
    s = min(w / max(maxx - minx, 1.0), h / max(maxy - miny, 1.0));
    s = max(0.3, min(s, 1.5));
    tx = (w - (maxx - minx) * s) / 2.0 - minx * s;
    ty = (h - (maxy - miny) * s) / 2.0 - miny * s + 24.0;
    return [tx, ty, s];
}

impl moved_to(pos: dict[str, list[float]], cid: str, x: float, y: float) -> dict[str, list[float]] {
    copy: dict[str, list[float]] = {};
    for (key, p) in pos.items() {
        copy[key] = p;
    }
    copy[cid] = [x, y];
    return copy;
}

impl edge_color(kind: str) -> str {
    if kind == "prerequisite of" {
        return "var(--accent)";
    }
    if kind == "part of" {
        return "#b05bd6";
    }
    return "var(--muted)";
}

impl degree_of(cid: str, links: list[LinkInfo]) -> int {
    return len([l for l in links if l.source == cid or l.target == cid]);
}

impl MapTab(course: CourseInfo, on_changed: Callable[[], None]) -> JsxElement {
    has cmap: GraphView | None = None;
    has loading: bool = True;
    has error: str = "";
    has pos: dict[str, list[float]] = {};
    has view: list[float] = [0.0, 0.0, 1.0];
    has size: list[float] = [900.0, 600.0];
    has selected: str = "";
    has detail: ConceptDetail | None = None;
    has detail_loading: bool = False;
    has detail_error: str = "";
    has suggesting: bool = False;
    has suggest_error: str = "";
    has suggestions: list[LinkSuggestion] = [];
    has asked: bool = False;
    has search: str = "";
    has box: Ref[any] = Ref(None);
    has drag: Ref[any] = Ref(None);
    has need_fit: Ref[bool] = Ref(False);

    def measure -> list[float] {
        if box.current is None {
            return [900.0, 600.0];
        }
        return [
            max(float(box.current.clientWidth), 300.0),
            max(float(box.current.clientHeight), 300.0),
        ];
    }

    async def load(keep: bool) {
        error = "";
        try {
            got: GraphView = await get_graph(course.id);
            dims = measure();
            size = dims;
            seeded = layout(got.concepts, got.links, dims[0], dims[1], pos if keep else {});
            cmap = got;
            pos = seeded;
            if not keep {
                view = fit_view(seeded, dims[0], dims[1]);
                need_fit.current = True;
            }
        } except RemoteError as e {
            error = error_text(e);
        }
        loading = False;
    }

    can with [loading, pos] entry {
        if need_fit.current and not loading and box.current is not None {
            need_fit.current = False;
            dims = measure();
            size = dims;
            view = fit_view(pos, dims[0], dims[1]);
        }
    }

    async can with [course.id] entry {
        loading = True;
        cmap = None;
        selected = "";
        detail = None;
        suggestions = [];
        asked = False;
        await load(False);
    }

    can with entry {
        def on_resize {
            size = measure();
        }
        window.addEventListener("resize", on_resize);
    }

    async def open(cid: str) {
        selected = cid;
        detail = None;
        detail_error = "";
        detail_loading = True;
        try {
            got: ConceptDetail = await get_concept(course.id, cid);
            detail = got;
        } except RemoteError as e {
            detail_error = error_text(e);
        }
        detail_loading = False;
    }

    async def suggest {
        suggesting = True;
        suggest_error = "";
        suggestions = [];
        try {
            got: SuggestResult = await suggest_missing_links(course.id);
            suggestions = got.suggestions;
            suggest_error = got.error;
            asked = True;
        } except RemoteError as e {
            suggest_error = error_text(e);
        }
        suggesting = False;
    }

    async def accept(s: LinkSuggestion) {
        try {
            await accept_link(course.id, s.source_id, s.target_id, s.kind);
            suggestions = [
                x
                for x in suggestions
                if not (x.source_id == s.source_id and x.target_id == s.target_id)
            ];
            await load(True);
            if selected != "" {
                await open(selected);
            }
        } except RemoteError as e {
            suggest_error = error_text(e);
        }
    }

    def point(e: any) -> list[float] {
        rect: any = e.currentTarget.getBoundingClientRect();
        return [float(e.clientX - rect.left), float(e.clientY - rect.top)];
    }

    def down_node(e: any, cid: str) {
        e.stopPropagation();
        p = [float(e.clientX), float(e.clientY)];
        spot = pos.get(cid, [0.0, 0.0]);
        drag.current = {
            "kind": "node",
            "id": cid,
            "sx": p[0],
            "sy": p[1],
            "ox": spot[0],
            "oy": spot[1],
            "moved": False,
        };
    }

    def down_bg(e: any) {
        p = [float(e.clientX), float(e.clientY)];
        drag.current = {
            "kind": "pan",
            "sx": p[0],
            "sy": p[1],
            "ox": view[0],
            "oy": view[1],
            "moved": False,
        };
        try {
            e.currentTarget.setPointerCapture(e.pointerId);
        } except Exception {}
    }

    def move(e: any) {
        d: any = drag.current;
        if d is None {
            return;
        }
        p = [float(e.clientX), float(e.clientY)];
        dx = p[0] - float(d["sx"]);
        dy = p[1] - float(d["sy"]);
        if abs(dx) + abs(dy) > 3 {
            d["moved"] = True;
        }
        if d["kind"] == "node" {
            pos = moved_to(
                pos, str(d["id"]), float(d["ox"]) + dx / view[2], float(d["oy"]) + dy / view[2]
            );
        } else {
            view = [float(d["ox"]) + dx, float(d["oy"]) + dy, view[2]];
        }
    }

    def up(e: any) {
        d: any = drag.current;
        drag.current = None;
        if d is None {
            return;
        }
        if d["kind"] == "node" and not d["moved"] {
            asyncio.create_task(open(str(d["id"])));
        } elif d["kind"] == "pan" and not d["moved"] {
            selected = "";
            detail = None;
        }
    }

    def zoom_at(factor: float, px: float, py: float) {
        s = max(0.2, min(view[2] * factor, 3.5));
        real = s / view[2];
        view = [px - (px - view[0]) * real, py - (py - view[1]) * real, s];
    }

    def wheel(e: any) {
        p = point(e);
        zoom_at(1.12 if e.deltaY < 0 else 1.0 / 1.12, p[0], p[1]);
    }

    def find(e: any) {
        e.preventDefault();
        q = search.strip().lower();
        if q == "" or cmap is None {
            return;
        }
        hits = [c for c in cmap.concepts if q in c.name.lower()];
        if len(hits) > 0 {
            p = pos.get(hits[0].id, [0.0, 0.0]);
            view = [size[0] / 2.0 - p[0] * view[2], size[1] / 2.0 - p[1] * view[2], view[2]];
            asyncio.create_task(open(hits[0].id));
        }
    }

    concepts = cmap.concepts if cmap is not None else [];
    links = cmap.links if cmap is not None else [];
    names: dict[str, str] = {c.id: c.name for c in concepts};
    near: list[str] = [selected]
        + [l.target for l in links if l.source == selected]
        + [l.source for l in links if l.target == selected]
        if selected != ""
        else [];
    transform = f"translate({view[0]},{view[1]}) scale({view[2]})";

    if loading {
        return <div className="content"><Spinner label="Building your concept map..." /></div>;
    }
    if error != "" {
        return <div className="content">
            <ErrorBox message={error} on_retry={lambda { asyncio.create_task(load(False)); }} />
        </div>;
    }
    if len(concepts) == 0 {
        return <div className="content">
            <Empty
                icon="🕸️"
                title="No concepts yet"
                text="Upload your first notes in the Notes tab. StudyGraph will pull out the key concepts and link them into a map here."
            />
        </div>;
    }

    return <div className="map-wrap">
        <div className="map-canvas" ref={box}>
            <svg
                onPointerDown={down_bg}
                onPointerMove={move}
                onPointerUp={up}
                onPointerLeave={up}
                onWheel={wheel}
            >
                <defs>
                    <marker
                        id="arrow"
                        viewBox="0 0 10 10"
                        refX="10"
                        refY="5"
                        markerWidth="7"
                        markerHeight="7"
                        orient="auto-start-reverse"
                    ><path d="M 0 0 L 10 5 L 0 10 z" fill="var(--muted)" /></marker>
                </defs>
                <g transform={transform}>
                    {[
                        <g
                            key={l.source + l.target + l.kind}
                            opacity={1.0 if selected == "" or (l.source == selected or l.target == selected) else 0.15}
                        >
                            <line
                                x1={pos.get(l.source, [0.0, 0.0])[0]}
                                y1={pos.get(l.source, [0.0, 0.0])[1]}
                                x2={pos.get(l.target, [0.0, 0.0])[0]}
                                y2={pos.get(l.target, [0.0, 0.0])[1]}
                                stroke={edge_color(l.kind)}
                                strokeWidth={1.6}
                                strokeDasharray={"5 4" if l.kind == "related to" else ""}
                                markerEnd={"url(#arrow)" if l.kind != "related to" else ""}
                            />
                            {<text
                                className="edge-label"
                                x={(pos.get(l.source, [0.0, 0.0])[0] + pos.get(l.target, [0.0, 0.0])[0]) / 2.0}
                                y={(pos.get(l.source, [0.0, 0.0])[1] + pos.get(l.target, [0.0, 0.0])[1]) / 2.0 - 4.0}
                                textAnchor="middle"
                            >{l.kind}</text>
                                if selected != "" and (l.source == selected or l.target == selected)
                                else None}
                        </g>
                        for l in links
                        if l.source in pos and l.target in pos
                    ]}
                    {[
                        <g
                            key={c.id}
                            transform={f"translate({pos.get(c.id, [0.0, 0.0])[0]},{pos.get(c.id, [0.0, 0.0])[1]})"}
                            style={{"cursor": "pointer"}}
                            opacity={1.0 if selected == "" or c.id in near else 0.25}
                            onPointerDown={lambda (e: any) { down_node(e, c.id); }}
                        >
                            <circle
                                r={9 + min(degree_of(c.id, links), 6) * 1.5}
                                fill={mastery_color(c.mastery, c.reviews)}
                                stroke={"var(--text)" if c.id == selected else "var(--panel)"}
                                strokeWidth={3 if c.id == selected else 2}
                            />
                            <text
                                className="node-label"
                                style={{"fontSize": str(max(12.0, 9.0 / view[2])) + "px"}}
                                y={24 + min(degree_of(c.id, links), 6) * 1.5}
                                textAnchor="middle"
                            >{c.name}</text>
                        </g>
                        for c in concepts
                    ]}
                </g>
            </svg>
            <div className="map-toolbar">
                <form onSubmit={find} className="row">
                    <input
                        className="input"
                        style={{"width": "190px", "padding": "6px 10px"}}
                        placeholder="Find a concept..."
                        value={search}
                        onInput={lambda (e: any) { search = e.target.value; }}
                    />
                </form>
                <button
                    className="btn sm"
                    title="Zoom in"
                    onClick={lambda { zoom_at(1.25, size[0] / 2.0, size[1] / 2.0); }}
                >＋</button>
                <button
                    className="btn sm"
                    title="Zoom out"
                    onClick={lambda { zoom_at(0.8, size[0] / 2.0, size[1] / 2.0); }}
                >－</button>
                <button
                    className="btn sm"
                    title="Fit the map to the screen"
                    onClick={lambda { view = fit_view(pos, size[0], size[1]); }}
                >Fit</button>
                <button
                    className="btn sm"
                    title="Lay the map out again"
                    onClick={lambda { asyncio.create_task(load(False)); }}
                >Re-arrange</button>
                <button className="btn sm primary" disabled={suggesting} onClick={suggest}>
                    {"✨ Thinking..." if suggesting else "✨ Suggest missing links"}
                </button>
                <span className="spacer" />
                <div className="legend">
                    <span><i style={{"background": "var(--weak)"}} />Weak / new</span>
                    <span><i style={{"background": "var(--learning)"}} />Learning</span>
                    <span><i style={{"background": "var(--strong)"}} />Strong</span>
                    <span className="muted">{len(concepts)} concepts · {len(links)} links</span>
                </div>
            </div>
            {(<div className="suggestions card stack" style={{"gap": "10px", "padding": "14px"}}>
                <div className="row">
                    <strong>Suggested links</strong>
                    <span className="spacer" />
                    <button
                        className="btn ghost sm"
                        onClick={lambda {
                            suggestions = [];
                            asked = False;
                            suggest_error = "";
                        }}
                    >Close</button>
                </div>
                {<Spinner label="Looking for missing links..." /> if suggesting else None}
                {<ErrorBox
                    message={suggest_error}
                    on_retry={lambda { asyncio.create_task(suggest()); }}
                />
                    if suggest_error != ""
                    else None}
                {<span
                    className="small muted"
                >No missing links found. Your map looks complete.</span>
                    if asked and not suggesting and suggest_error == "" and len(suggestions) == 0
                    else None}
                {[
                    <div
                        key={s.source_id + s.target_id}
                        className="stack"
                        style={{"gap": "4px", "borderTop": "1px solid var(--border)", "paddingTop": "8px"}}
                    >
                        <div><strong>{s.source}</strong> <span className="muted">
                                {s.kind}
                            </span> <strong>{s.target}</strong></div>
                        <div className="small muted">{s.reason}</div>
                        <div className="row">
                            <button
                                className="btn primary sm"
                                onClick={lambda { asyncio.create_task(accept(s)); }}
                            >Add link</button>
                            <button
                                className="btn ghost sm"
                                onClick={lambda { suggestions = [x for x in suggestions if x is not s]; }}
                            >Dismiss</button>
                        </div>
                    </div>
                    for s in suggestions
                ]}
            </div>)
                if suggesting or asked or suggest_error != ""
                else None}
        </div>
        {(<aside className="map-panel stack">
            <div className="row">
                <span className="spacer" />
                <button
                    className="btn ghost sm"
                    aria-label="Close details"
                    onClick={lambda {
                        selected = "";
                        detail = None;
                    }}
                >✕</button>
            </div>
            {<Spinner label="Loading concept..." /> if detail_loading else None}
            {<ErrorBox
                message={detail_error}
                on_retry={lambda { asyncio.create_task(open(selected)); }}
            />
                if detail_error != ""
                else None}
            {(<div className="stack">
                <h2 style={{"margin": "0"}}>{detail.concept.name}</h2>
                <div className="row wrap">
                    <span
                        className={"badge " + mastery_band(detail.concept.mastery, detail.concept.reviews)}
                    >
                        {mastery_band(detail.concept.mastery, detail.concept.reviews).capitalize()}
                    </span>
                    <span className="badge">{detail.concept.difficulty}</span>
                    {<span className="badge">Review {fmt_due(detail.concept.next_review)}</span>
                        if detail.concept.reviews > 0
                        else None}
                </div>
                <div>
                    <div className="row small muted">
                        <span>Mastery</span>
                        <span className="spacer" />
                        <span>{pct(
                                detail.concept.mastery
                            )} · {detail.concept.reviews} reviews</span>
                    </div>
                    <div className="mastery-bar">
                        <div
                            style={{"width": pct(detail.concept.mastery), "background": mastery_color(detail.concept.mastery, detail.concept.reviews)}}
                        />
                    </div>
                </div>
                <p style={{"margin": "0"}}>{detail.concept.definition}</p>
                <div>
                    <h3>Linked concepts</h3>
                    {<span className="small muted">No links yet.</span>
                        if len(detail.linked) == 0
                        else None}
                    <div className="stack" style={{"gap": "6px"}}>
                        {[
                            <button
                                key={x.id + x.kind + str(x.outgoing)}
                                className="option"
                                style={{"marginBottom": "0", "padding": "8px 10px"}}
                                onClick={lambda { asyncio.create_task(open(x.id)); }}
                            >
                                <span
                                    className="course-dot"
                                    style={{"display": "inline-block", "marginRight": "8px", "background": mastery_color(x.mastery, 1 if x.mastery > 0 else 0)}}
                                />
                                {(<span><span
                                        className="muted small"
                                    >this is {x.kind}</span> <strong>{x.name}</strong></span>)
                                    if x.outgoing
                                    else (<span><strong>{x.name}</strong> <span
                                            className="muted small"
                                        >is {x.kind} this</span></span>)}
                            </button>
                            for x in detail.linked
                        ]}
                    </div>
                </div>
                <div>
                    <h3>Source notes</h3>
                    <div className="chips">
                        {[
                            <span key={n.id} className="chip">📄 {n.title}</span>
                            for n in detail.sources
                        ]}
                    </div>
                </div>
            </div>)
                if detail is not None
                else None}
        </aside>)
            if selected != ""
            else None}
    </div>;
}
