impl layout(ids: list[str], pairs: list[list[int]], size: float) -> dict[str, list[float]] {
    n = len(ids);
    xs: list[float] = [];
    ys: list[float] = [];
    center = size / 2.0;
    for i in range(n) {
        angle = i * 2.399963;
        radius = 38.0 * math.sqrt(i + 1.0);
        xs.append(center + radius * math.cos(angle));
        ys.append(center + radius * math.sin(angle));
    }
    k = 120.0;
    rounds = 260 if n < 90 else 140;
    for step in range(rounds) {
        dx: list[float] = [0.0 for i in range(n)];
        dy: list[float] = [0.0 for i in range(n)];
        for i in range(n) {
            for j in range(i + 1, n) {
                ex = xs[i] - xs[j];
                ey = ys[i] - ys[j];
                d2 = ex * ex + ey * ey + 0.01;
                f = k * k / d2 if d2 < 9.0 * k * k else 0.0;
                dx[i] = dx[i] + ex * f;
                dy[i] = dy[i] + ey * f;
                dx[j] = dx[j] - ex * f;
                dy[j] = dy[j] - ey * f;
            }
        }
        for p in pairs {
            a = p[0];
            b = p[1];
            ex = xs[a] - xs[b];
            ey = ys[a] - ys[b];
            d = math.sqrt(ex * ex + ey * ey) + 0.01;
            f = d / k;
            dx[a] = dx[a] - ex * f;
            dy[a] = dy[a] - ey * f;
            dx[b] = dx[b] + ex * f;
            dy[b] = dy[b] + ey * f;
        }
        heat = 24.0 * (1.0 - step / rounds) + 0.8;
        for i in range(n) {
            gx = dx[i] - (xs[i] - center) * 0.35;
            gy = dy[i] - (ys[i] - center) * 0.35;
            m = math.sqrt(gx * gx + gy * gy) + 0.01;
            moved = min(m, heat);
            xs[i] = xs[i] + gx / m * moved;
            ys[i] = ys[i] + gy / m * moved;
        }
    }
    placed: dict[str, list[float]] = {};
    for i in range(n) {
        placed[ids[i]] = [xs[i], ys[i]];
    }
    return placed;
}

impl bounds(pos: dict[str, list[float]]) -> list[float] {
    if len(pos) == 0 {
        return [0.0, 0.0, 800.0, 600.0];
    }
    xs = [p[0] for p in pos.values()];
    ys = [p[1] for p in pos.values()];
    pad = 90.0;
    w = max(max(xs) - min(xs) + pad * 2, 360.0);
    h = max(max(ys) - min(ys) + pad * 2, 300.0);
    cx = (max(xs) + min(xs)) / 2.0;
    cy = (max(ys) + min(ys)) / 2.0;
    return [cx - w / 2.0, cy - h / 2.0, w, h];
}

impl kind_label(kind: str, outgoing: bool) -> str {
    if kind == "prerequisite_of" {
        return "is a prerequisite of" if outgoing else "builds on";
    }
    if kind == "part_of" {
        return "is part of" if outgoing else "includes";
    }
    return "is related to";
}

impl short(name: str) -> str {
    return name if len(name) <= 24 else name[:22] + "…";
}

impl node_radius(c: ConceptView) -> float {
    return 11.0 + min(c.links, 8) * 1.3;
}

impl ConceptMapTab(courseId: str, goTab: Callable[[str], None]) -> JsxElement {
    has data: ConceptMap | None = None;
    has loading: bool = True;
    has error: str = "";
    has pos: dict[str, list[float]] = {};
    has vb: list[float] = [0.0, 0.0, 800.0, 600.0];
    has selected: str = "";
    has detail: ConceptDetail | None = None;
    has detail_loading: bool = False;
    has detail_error: str = "";
    has query: str = "";
    has suggestions: list[LinkView] = [];
    has suggesting: bool = False;
    has suggest_error: str = "";
    has suggested_once: bool = False;
    has svgref: Ref[any] = Ref(None);
    has drag: Ref[any] = Ref(None);

    async def load(relayout: bool) {
        error = "";
        try {
            got: ConceptMap = await concept_map(courseId);
            index: dict[str, int] = {};
            ids: list[str] = [];
            for (i, c) in enumerate(got.concepts) {
                index[c.id] = i;
                ids.append(c.id);
            }
            if relayout or len([i for i in ids if i not in pos]) > 0 {
                pairs: list[list[int]] = [];
                for l in got.links {
                    if l.source in index and l.target in index {
                        pairs.append([index[l.source], index[l.target]]);
                    }
                }
                placed = layout(ids, pairs, 900.0);
                pos = placed;
                vb = bounds(placed);
            }
            data = got;
        } except Exception as err {
            error = error_text(err);
        }
        loading = False;
    }

    async can with [courseId] entry {
        loading = True;
        data = None;
        selected = "";
        detail = None;
        suggestions = [];
        await load(True);
    }

    async def open_detail(id: str) {
        selected = id;
        detail_loading = True;
        detail_error = "";
        try {
            got: ConceptDetail = await concept_detail(courseId, id);
            detail = got;
        } except Exception as err {
            detail_error = error_text(err);
        }
        detail_loading = False;
    }

    async def suggest {
        suggesting = True;
        suggest_error = "";
        try {
            got: list[LinkView] = await suggest_missing_links(courseId);
            suggestions = got;
            suggested_once = True;
        } except Exception as err {
            suggest_error = error_text(err);
        }
        suggesting = False;
    }

    async def accept(l: LinkView) {
        try {
            await accept_link(courseId, l.source, l.target, l.kind);
            suggestions = [
                s
                for s in suggestions
                if not (s.source == l.source and s.target == l.target)
            ];
            await load(False);
        } except Exception as err {
            suggest_error = error_text(err);
        }
    }

    async def accept_all {
        try {
            for l in suggestions {
                await accept_link(courseId, l.source, l.target, l.kind);
            }
            suggestions = [];
            await load(False);
        } except Exception as err {
            suggest_error = error_text(err);
        }
    }

    def to_svg(e: any) -> list[float] {
        el: any = svgref.current;
        pt: any = el.createSVGPoint();
        pt.x = e.clientX;
        pt.y = e.clientY;
        p: any = pt.matrixTransform(el.getScreenCTM().inverse());
        return [float(p.x), float(p.y)];
    }

    def scale_now -> float {
        el: any = svgref.current;
        w = float(el.clientWidth) or 1.0;
        h = float(el.clientHeight) or 1.0;
        return max(vb[2] / w, vb[3] / h);
    }

    def node_down(e: any, id: str) {
        e.stopPropagation();
        drag.current = {"mode": "node", "id": id, "x": e.clientX, "y": e.clientY, "moved": False};
        svgref.current.setPointerCapture(e.pointerId);
    }

    def back_down(e: any) {
        drag.current = {
            "mode": "pan",
            "id": "",
            "x": e.clientX,
            "y": e.clientY,
            "moved": False,
            "vb": vb,
            "scale": scale_now(),
        };
        svgref.current.setPointerCapture(e.pointerId);
    }

    def move(e: any) {
        d: any = drag.current;
        if d is None {
            return;
        }
        if abs(e.clientX - d["x"]) + abs(e.clientY - d["y"]) > 4 {
            d["moved"] = True;
        }
        if not d["moved"] {
            return;
        }
        if d["mode"] == "node" {
            table = dict(pos);
            table[str(d["id"])] = to_svg(e);
            pos = table;
        } else {
            start: any = d["vb"];
            s = float(d["scale"]);
            vb = [
                float(start[0]) - (e.clientX - d["x"]) * s,
                float(start[1]) - (e.clientY - d["y"]) * s,
                float(start[2]),
                float(start[3]),
            ];
        }
    }

    def up(e: any) {
        d: any = drag.current;
        drag.current = None;
        if d is None {
            return;
        }
        if not d["moved"] {
            if d["mode"] == "node" {
                asyncio.create_task(open_detail(str(d["id"])));
            } else {
                selected = "";
                detail = None;
            }
        }
    }

    def zoom(factor: float) {
        cx = vb[0] + vb[2] / 2.0;
        cy = vb[1] + vb[3] / 2.0;
        w = min(max(vb[2] * factor, 120.0), 8000.0);
        h = vb[3] * (w / vb[2]);
        vb = [cx - w / 2.0, cy - h / 2.0, w, h];
    }

    can with [data] entry {
        el: any = svgref.current;
        if el is None {
            return;
        }
        def wheel(e: any) {
            e.preventDefault();
            zoom(1.12 if e.deltaY > 0 else 0.89);
        }
        el.addEventListener("wheel", wheel, {"passive": False});
        drag.current = None;
    }

    concepts: list[ConceptView] = data.concepts if data is not None else [];
    links: list[LinkView] = data.links if data is not None else [];
    by_id: dict[str, ConceptView] = {c.id: c for c in concepts};
    q = query.strip().lower();
    neighbours: list[str] = [];
    if selected != "" {
        for l in links {
            if l.source == selected {
                neighbours.append(l.target);
            } elif l.target == selected {
                neighbours.append(l.source);
            }
        }
    }

    def lit(id: str) -> bool {
        if q != "" {
            c = by_id.get(id, None);
            return c is not None and q in c.name.lower();
        }
        if selected != "" {
            return id == selected or id in neighbours;
        }
        return True;
    }

    lines: list[any] = [];
    for (i, l) in enumerate(links) {
        a = pos.get(l.source, None);
        b = pos.get(l.target, None);
        ca = by_id.get(l.source, None);
        cb = by_id.get(l.target, None);
        if a is None or b is None or ca is None or cb is None {
            continue;
        }
        ex = b[0] - a[0];
        ey = b[1] - a[1];
        d = math.sqrt(ex * ex + ey * ey) + 0.01;
        ra = node_radius(ca) + 2.0;
        rb = node_radius(cb) + 6.0;
        on = lit(l.source) and lit(l.target);
        marker = "url(#arrow-" + l.kind + ")" if l.kind != "related_to" else None;
        lines.append(
            <line
                key={"l" + str(i)}
                className={"cm-link " + l.kind + ("" if on else " dim")}
                x1={a[0] + ex / d * ra}
                y1={a[1] + ey / d * ra}
                x2={b[0] - ex / d * rb}
                y2={b[1] - ey / d * rb}
                markerEnd={marker}
            />,
        );
    }

    nodes = [
        <g
            key={c.id}
            className={"cm-node " + mastery_level(c.mastery, c.reviews) + (" sel" if c.id == selected else "") + ("" if lit(c.id) else " dim")}
            transform={"translate(" + str(pos[c.id][0]) + "," + str(pos[c.id][1]) + ")"}
            onPointerDown={lambda (e: any) { node_down(e, c.id); }}
            role="button"
            aria-label={c.name}
        >
            <title>{c.name}</title>
            <circle r={node_radius(c)} />
            <text y={node_radius(c) + 15}>{short(c.name)}</text>
        </g>
        for c in concepts
        if c.id in pos
    ];

    defs = <defs>
        <marker
            id="arrow-prerequisite_of"
            viewBox="0 0 10 10"
            refX="8"
            refY="5"
            markerWidth="7"
            markerHeight="7"
            orient="auto-start-reverse"
        ><path d="M0,0 L10,5 L0,10 z" className="cm-arrow" /></marker>
        <marker
            id="arrow-part_of"
            viewBox="0 0 10 10"
            refX="8"
            refY="5"
            markerWidth="7"
            markerHeight="7"
            orient="auto-start-reverse"
        ><path d="M0,0 L10,5 L0,10 z" className="cm-arrow part" /></marker>
    </defs>;

    panel: any = <div className="card cm-panel">
        <h3>Explore your concepts</h3>
        <p
            className="muted small"
        >Click a concept to see its definition, links, source notes and mastery. Drag concepts to rearrange; drag the background to pan; scroll or use the buttons to zoom.</p>
        <div className="cm-legend">
            <div className="row small"><span className="dot weak" />Weak / not yet quizzed</div>
            <div className="row small"><span className="dot learning" />Learning</div>
            <div className="row small"><span className="dot strong" />Strong</div>
            <div className="row small"><svg width="34" height="10">
                    <line x1="0" y1="5" x2="34" y2="5" className="cm-link prerequisite_of" />
                </svg>prerequisite of</div>
            <div className="row small"><svg width="34" height="10">
                    <line x1="0" y1="5" x2="34" y2="5" className="cm-link part_of" />
                </svg>part of</div>
            <div className="row small"><svg width="34" height="10">
                    <line x1="0" y1="5" x2="34" y2="5" className="cm-link related_to" />
                </svg>related to</div>
        </div>
    </div>;
    if selected != "" {
        if detail_loading {
            panel = <div className="card cm-panel"><Spinner label="Loading concept…" /></div>;
        } elif detail_error != "" {
            panel = <div className="card cm-panel">
                <ErrorBox message={detail_error} onRetry={lambda { open_detail(selected) }} />
            </div>;
        } elif detail is not None {
            k = detail.concept;
            level = mastery_level(k.mastery, k.reviews);
            panel = <div className="card cm-panel stack">
                <div className="row" style={{"alignItems": "flex-start"}}>
                    <h2 className="spacer" style={{"margin": "0"}}>{k.name}</h2>
                    <button
                        className="btn ghost sm"
                        aria-label="Close"
                        onClick={lambda {
                            selected = "";
                            detail = None;
                        }}
                    >✕</button>
                </div>
                <div className="row">
                    <span className={"badge " + level}>
                        <span className={"dot " + level} />
                        {level_label(level)}
                    </span>
                    <span className="badge">{k.difficulty}</span>
                    <span className="badge">{k.reviews} reviews</span>
                </div>
                <div>
                    <div className="row small">
                        <span className="muted">Mastery</span>
                        <span className="spacer" />
                        <b>{percent(k.mastery) if k.reviews > 0 else "Not quizzed yet"}</b>
                    </div>
                    <div className="progress">
                        <div className={"bar-" + level} style={{"width": percent(k.mastery)}} />
                    </div>
                    {<p className="muted small" style={{"margin": "0.3rem 0 0"}}>Next review: {new(
                            Date, k.due * 1000
                        ).toLocaleDateString()}</p>
                        if k.reviews > 0
                        else None}
                </div>
                <p style={{"margin": "0"}}>{k.definition}</p>
                <div>
                    <h3>Linked concepts</h3>
                    {<div className="stack" style={{"gap": "0.3rem"}}>
                        {[
                            <button
                                key={x.id + x.kind + str(x.outgoing)}
                                className="link-row"
                                onClick={lambda { open_detail(x.id) }}
                            >
                                <span className={"dot " + mastery_level(x.mastery, x.reviews)} />
                                <span className="muted small">
                                    {kind_label(x.kind, x.outgoing)}
                                </span>
                                <b>{x.name}</b>
                            </button>
                            for x in detail.linked
                        ]}
                    </div>
                        if len(detail.linked) > 0
                        else <p
                            className="muted small"
                        >No links yet. Try “Suggest missing links”.</p>}
                </div>
                <div>
                    <h3>Source notes</h3>
                    {[
                        <div key={s.id} className="source">
                            <div className="row"><span>📝</span><b>{s.title}</b></div>
                            <p className="muted small" style={{"margin": "0.2rem 0 0"}}>
                                {s.excerpt}
                            </p>
                        </div>
                        for s in detail.sources
                    ]}
                </div>
                <div className="row">
                    <button
                        className="btn sm"
                        onClick={lambda { goTab("quiz"); }}
                    >🎯 Practice in a quiz</button>
                    <button
                        className="btn sm"
                        onClick={lambda { goTab("tutor"); }}
                    >💬 Ask the tutor</button>
                </div>
            </div>;
        }
    }

    suggest_box: any = None;
    if suggesting or suggest_error != "" or len(suggestions) > 0 or suggested_once {
        suggest_box = <div className="card stack">
            <div className="row">
                <h3 className="spacer" style={{"margin": "0"}}>✨ Suggested links</h3>
                {<button className="btn sm primary" onClick={accept_all}>Add all</button>
                    if len(suggestions) > 1
                    else None}
                <button
                    className="btn ghost sm"
                    onClick={lambda {
                        suggestions = [];
                        suggested_once = False;
                        suggest_error = "";
                    }}
                >Close</button>
            </div>
            {<Spinner label="Asking the AI for missing links…" /> if suggesting else None}
            <ErrorBox message={suggest_error} onRetry={suggest} />
            {<p className="muted small">No new links to suggest — your map looks well connected.</p>
                if not suggesting and suggest_error == "" and len(suggestions) == 0
                else None}
            {[
                <div key={s.source + s.target} className="suggestion row">
                    <div className="spacer"><b>{s.source_name}</b> <span className="muted small">
                            {kind_label(s.kind, True)}
                        </span> <b>{s.target_name}</b><div className="muted small">
                            {s.reason}
                        </div></div>
                    <button className="btn sm" onClick={lambda { accept(s) }}>Add</button>
                </div>
                for s in suggestions
            ]}
        </div>;
    }

    if loading {
        return <Spinner label="Loading concept map…" />;
    }
    if error != "" {
        return <ErrorBox message={error} onRetry={lambda { load(True) }} />;
    }
    if len(concepts) == 0 {
        return <EmptyState
            icon="🕸️"
            title="No concepts yet"
            text="Upload your first notes to get started: StudyGraph pulls out the key concepts and links them here."
        >
            <button
                className="btn primary"
                onClick={lambda { goTab("notes"); }}
            >Go to Notes</button>
        </EmptyState>;
    }
    return <div className="stack" style={{"gap": "1rem"}}>
        <div className="row">
            <input
                className="input"
                style={{"maxWidth": "260px"}}
                placeholder="🔍 Find a concept"
                value={query}
                onInput={lambda (e: any) { query = e.target.value; }}
            />
            <span className="muted small">{len(concepts)} concepts · {len(links)} links</span>
            <span className="spacer" />
            <button className="btn primary sm" onClick={suggest} disabled={suggesting}>
                {"Thinking…" if suggesting else "✨ Suggest missing links"}
            </button>
        </div>
        {suggest_box}
        <div className="cm-wrap">
            <div className="cm-canvas card">
                <svg
                    ref={svgref}
                    className="cm-svg"
                    viewBox={" ".join([str(v) for v in vb])}
                    preserveAspectRatio="xMidYMid meet"
                    onPointerDown={back_down}
                    onPointerMove={move}
                    onPointerUp={up}
                    onPointerCancel={lambda { drag.current = None; }}
                >{defs}<g>{lines}</g><g>{nodes}</g></svg>
                <div className="cm-tools">
                    <button
                        className="btn sm"
                        aria-label="Zoom in"
                        onClick={lambda { zoom(0.8); }}
                    >＋</button>
                    <button
                        className="btn sm"
                        aria-label="Zoom out"
                        onClick={lambda { zoom(1.25); }}
                    >－</button>
                    <button className="btn sm" onClick={lambda { vb = bounds(pos); }}>Fit</button>
                    <button className="btn sm" onClick={lambda { load(True) }}>Re-layout</button>
                </div>
            </div>
            {panel}
        </div>
    </div>;
}
