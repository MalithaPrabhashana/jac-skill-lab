impl layout_graph(
    ids: list[str],
    pairs: list[list[str]],
    seed: dict[str, list[float]],
    width: float,
    height: float,
) -> dict[str, list[float]] {
    n = len(ids);
    pos: dict[str, list[float]] = {};
    cx = width / 2;
    cy = height / 2;
    fresh = 0;
    for (i, key) in enumerate(ids) {
        if key in seed {
            pos[key] = [seed[key][0], seed[key][1]];
        } else {
            angle = 2.0 * math.pi * i / max(n, 1);
            radius = min(width, height) * 0.38;
            pos[key] = [
                cx + radius * math.cos(angle) + (i % 7) * 3.0,
                cy + radius * math.sin(angle) - (i % 5) * 3.0,
            ];
            fresh += 1;
        }
    }
    if n < 2 {
        return pos;
    }
    k = 115.0;
    rounds = 320 if fresh > n // 3 else 80;
    heat = width / 8.0 if fresh > n // 3 else width / 40.0;
    for step in range(rounds) {
        moves: dict[str, list[float]] = {key: [0.0, 0.0] for key in ids};
        for i in range(n) {
            a = ids[i];
            pa = pos[a];
            for j in range(i + 1, n) {
                b = ids[j];
                pb = pos[b];
                dx = pa[0] - pb[0];
                dy = pa[1] - pb[1];
                d = max(math.sqrt(dx * dx + dy * dy), 0.01);
                push = k * k / d;
                moves[a][0] += dx / d * push;
                moves[a][1] += dy / d * push;
                moves[b][0] -= dx / d * push;
                moves[b][1] -= dy / d * push;
            }
        }
        for pair in pairs {
            pa = pos[pair[0]];
            pb = pos[pair[1]];
            dx = pa[0] - pb[0];
            dy = pa[1] - pb[1];
            d = max(math.sqrt(dx * dx + dy * dy), 0.01);
            pull = d * d / k;
            moves[pair[0]][0] -= dx / d * pull;
            moves[pair[0]][1] -= dy / d * pull;
            moves[pair[1]][0] += dx / d * pull;
            moves[pair[1]][1] += dy / d * pull;
        }
        for key in ids {
            p = pos[key];
            mx = moves[key][0] + (cx - p[0]) * 0.035 * k / 40.0;
            my = moves[key][1] + (cy - p[1]) * 0.035 * k / 40.0;
            size = max(math.sqrt(mx * mx + my * my), 0.01);
            limit = min(size, heat);
            pos[key] = [p[0] + mx / size * limit, p[1] + my / size * limit];
        }
        heat = max(heat * 0.975, 0.8);
    }
    return pos;
}

impl fit_view(pos: dict[str, list[float]], aspect: float) -> list[float] {
    if len(pos) == 0 {
        return [0.0, 0.0, 1000.0, 1000.0 * aspect];
    }
    xs = [p[0] for p in pos.values()];
    ys = [p[1] for p in pos.values()];
    pad = 45.0 + 0.05 * max(max(xs) - min(xs), max(ys) - min(ys));
    x0 = min(xs) - pad * 1.3;
    y0 = min(ys) - pad;
    w = max(max(xs) - min(xs) + 2.6 * pad, 300.0);
    h = max(max(ys) - min(ys) + 2.4 * pad, 300.0 * aspect);
    if h / w > aspect {
        neww = h / aspect;
        x0 -= (neww - w) / 2;
        w = neww;
    } else {
        newh = w * aspect;
        y0 -= (newh - h) / 2;
        h = newh;
    }
    return [x0, y0, w, h];
}

impl link_phrase(kind: str, outgoing: bool) -> str {
    if kind == "prerequisite_of" {
        return "Prerequisite of" if outgoing else "Requires";
    }
    if kind == "part_of" {
        return "Part of" if outgoing else "Includes";
    }
    return "Related to";
}

impl kind_label(kind: str) -> str {
    if kind == "prerequisite_of" {
        return "prerequisite of";
    }
    if kind == "part_of" {
        return "part of";
    }
    return "related to";
}

impl MapTab(courseId: str) -> JsxElement {
    has data: ConceptMap | None = None;
    has error: str = "";
    has pos: dict[str, list[float]] = {};
    has view: list[float] = [0.0, 0.0, 1000.0, 600.0];
    has selected: str = "";
    has suggestions: list[LinkSuggestion] = [];
    has suggesting: bool = False;
    has suggestError: str = "";
    has suggested: bool = False;
    has svgRef: Ref[any] = Ref(None);
    has gesture: Ref[any] = Ref(None);
    has viewRef: Ref[any] = Ref(None);
    has wheel: Ref[any] = Ref(None);
    has fitted: Ref[bool] = Ref(False);
    has px: Ref[float] = Ref(600.0);

    viewRef.current = view;
    unit = view[2] / max(px.current, 1.0);

    def aspect -> float {
        el: any = svgRef.current;
        if el is None {
            return 0.6;
        }
        rect: any = el.getBoundingClientRect();
        if rect.width < 10 {
            return 0.6;
        }
        px.current = rect.width;
        return rect.height / rect.width;
    }

    async def load(keep: bool) {
        error = "";
        try {
            got: ConceptMap = await concept_map(courseId);
            ids = [c.id for c in got.concepts];
            pairs = [[l.source, l.target] for l in got.links];
            seed: dict[str, list[float]] = pos if keep else {};
            side = 160.0 * math.sqrt(max(len(ids), 1));
            placed = layout_graph(ids, pairs, seed, side * 1.4, side);
            if not keep {
                fitted.current = False;
            }
            data = got;
            pos = placed;
        } except RemoteError as err {
            error = err.detail;
        }
    }

    def to_svg(x: float, y: float) -> list[float] {
        rect: any = svgRef.current.getBoundingClientRect();
        v = viewRef.current;
        return [
            v[0] + (x - rect.left) / rect.width * v[2],
            v[1] + (y - rect.top) / rect.height * v[3],
        ];
    }

    def zoom(factor: float, fx: float, fy: float) {
        v = viewRef.current;
        nw = v[2] * factor;
        nh = v[3] * factor;
        if nw < 150 or nw > 12000 {
            return;
        }
        view = [fx - (fx - v[0]) * factor, fy - (fy - v[1]) * factor, nw, nh];
    }

    def zoom_center(factor: float) {
        v = viewRef.current;
        zoom(factor, v[0] + v[2] / 2, v[1] + v[3] / 2);
    }

    def node_down(e: any, key: str) {
        e.stopPropagation();
        svgRef.current.setPointerCapture(e.pointerId);
        gesture.current = {
            "mode": "node",
            "id": key,
            "moved": False,
            "x": e.clientX,
            "y": e.clientY,
        };
    }

    def back_down(e: any) {
        svgRef.current.setPointerCapture(e.pointerId);
        gesture.current = {"mode": "pan", "id": "", "moved": False, "x": e.clientX, "y": e.clientY};
    }

    def moved(e: any) {
        g: any = gesture.current;
        if g is None {
            return;
        }
        if abs(e.clientX - g["x"]) + abs(e.clientY - g["y"]) > 4 {
            g["moved"] = True;
        }
        if not g["moved"] {
            return;
        }
        if g["mode"] == "node" {
            p = to_svg(e.clientX, e.clientY);
            next: dict[str, list[float]] = dict(pos);
            next[str(g["id"])] = p;
            pos = next;
        } else {
            rect: any = svgRef.current.getBoundingClientRect();
            v = viewRef.current;
            dx = (e.clientX - g["x"]) / rect.width * v[2];
            dy = (e.clientY - g["y"]) / rect.height * v[3];
            g["x"] = e.clientX;
            g["y"] = e.clientY;
            view = [v[0] - dx, v[1] - dy, v[2], v[3]];
        }
    }

    def released(e: any) {
        g: any = gesture.current;
        gesture.current = None;
        if g is None {
            return;
        }
        if not g["moved"] {
            selected = str(g["id"]) if g["mode"] == "node" else "";
        }
    }

    async def ask_suggestions {
        suggesting = True;
        suggestError = "";
        try {
            got = await suggest_missing_links(courseId);
            suggestions = got;
            suggested = True;
        } except RemoteError as err {
            suggestError = err.detail;
        }
        suggesting = False;
    }

    async def accept(s: LinkSuggestion) {
        try {
            await add_link(courseId, s.source_id, s.target_id, s.kind);
            suggestions = [
                x
                for x in suggestions
                if not (x.source_id == s.source_id and x.target_id == s.target_id)
            ];
            await load(True);
        } except RemoteError as err {
            suggestError = err.detail;
        }
    }

    async def accept_all {
        for s in suggestions {
            try {
                await add_link(courseId, s.source_id, s.target_id, s.kind);
            } except RemoteError as err {
                suggestError = err.detail;
            }
        }
        suggestions = [];
        await load(True);
    }

    async def unlink(linkId: str) {
        try {
            await remove_link(courseId, linkId);
            await load(True);
        } except RemoteError as err {
            error = err.detail;
        }
    }

    can with entry {
        asyncio.create_task(load(False));
        wheel.current = lambda (e: any) {
            e.preventDefault();
            p = to_svg(e.clientX, e.clientY);
            zoom(1.12 if e.deltaY > 0 else 0.89, p[0], p[1]);
        };
    }

    can with [data, pos] entry {
        el: any = svgRef.current;
        if el is not None and wheel.current is not None {
            el.removeEventListener("wheel", wheel.current);
            el.addEventListener("wheel", wheel.current, {"passive": False});
        }
        if el is not None and data is not None and not fitted.current {
            fitted.current = True;
            view = fit_view(pos, aspect());
        }
    }

    if error != "" {
        return <ErrorBox
            message={error}
            onRetry={lambda { asyncio.create_task(load(False)); }}
            title="Could not load the concept map."
        />;
    }
    if data is None {
        return <Spinner label="Drawing your concept map…" />;
    }
    shown: ConceptMap = data;
    if len(shown.concepts) == 0 {
        return <EmptyState
            icon="🕸️"
            title="No concepts yet"
            text="Upload your first notes on the Notes tab. StudyGraph will pull out the key concepts and link them here."
        />;
    }
    by_id: dict[str, ConceptNode] = {c.id: c for c in shown.concepts};
    near: list[str] = [];
    for l in shown.links {
        if l.source == selected {
            near.append(l.target);
        } elif l.target == selected {
            near.append(l.source);
        }
    }

    lines = [
        <line
            key={l.id}
            x1={pos[l.source][0]}
            y1={pos[l.source][1]}
            x2={pos[l.target][0]}
            y2={pos[l.target][1]}
            className={"map-edge " + ("prerequisite" if l.kind == "prerequisite_of" else ("part" if l.kind == "part_of" else "related")) + (" suggested" if l.suggested else "")}
            opacity={1.0 if selected == "" or l.source == selected or l.target == selected else 0.25}
            markerEnd={"url(#arrow-" + l.kind + ")" if l.kind != "related_to" else None}
        />
        for l in shown.links
        if l.source in pos and l.target in pos
    ];
    circles = [
        <g
            key={c.id}
            className="map-node"
            transform={f"translate({pos[c.id][0]},{pos[c.id][1]})"}
            onPointerDown={lambda (e: any) { node_down(e, c.id); }}
            opacity={1.0 if selected == "" or c.id == selected or c.id in near else 0.35}
        >
            <circle
                r={(7 if c.difficulty == "easy" else (9 if c.difficulty == "medium" else 11)) * unit}
                fill={mastery_color(c.mastery, c.reviews)}
                stroke={"var(--text)" if c.id == selected else "var(--panel)"}
                strokeWidth={(3 if c.id == selected else 2) * unit}
            />
            <text
                y={((7 if c.difficulty == "easy" else (9 if c.difficulty == "medium" else 11)) + 14) * unit}
                textAnchor="middle"
                style={{"fontSize": f"{12.5 * unit}px", "strokeWidth": f"{3 * unit}px", "fontWeight": 600 if c.id == selected else 500}}
            >{c.name}</text>
        </g>
        for c in shown.concepts
        if c.id in pos
    ];

    detail: any = <div className="card detail">
        <h3>Explore the map</h3>
        <p
            className="muted small"
        >Click a concept to see its definition, linked concepts, source notes and mastery. Drag concepts to rearrange them; drag the background to pan and scroll to zoom.</p>
        <p className="small"><strong>{len(shown.concepts)}</strong> concepts · <strong>
                {len(shown.links)}
            </strong> links</p>
    </div>;
    if selected in by_id {
        c = by_id[selected];
        linked = [
            <span key={l.id} className="link-chip">
                <span
                    onClick={lambda { selected = (l.target if l.source == c.id else l.source); }}
                ><span className="muted">
                        {link_phrase(l.kind, l.source == c.id)}
                    </span> {by_id[l.target if l.source == c.id else l.source].name}{" ✨"
                        if l.suggested
                        else ""}</span>
                <span
                    title="Remove this link"
                    onClick={lambda { asyncio.create_task(unlink(l.id)); }}
                >×</span>
            </span>
            for l in shown.links
            if (l.source == c.id or l.target == c.id) and l.source in by_id and l.target in by_id
        ];
        detail = <div className="card detail">
            <div className="row">
                <h2 style={{"margin": "0"}}>{c.name}</h2>
                <span className="spacer"></span>
                <button className="btn small ghost" onClick={lambda { selected = ""; }}>✕</button>
            </div>
            <div className="row" style={{"marginTop": "0.3rem"}}>
                <span
                    className={"pill " + ("ok" if c.difficulty == "easy" else ("warn" if c.difficulty == "medium" else "bad"))}
                >{c.difficulty}</span>
                <span className="pill">{mastery_label(c.mastery, c.reviews)}</span>
            </div>
            <section>
                <h4>Definition</h4>
                <div>{c.definition if c.definition != "" else "No definition yet."}</div>
            </section>
            <section>
                <h4>Mastery</h4>
                <div className="row">
                    <div className="meter" style={{"flex": "1"}}>
                        <span
                            style={{"width": pct(c.mastery), "background": mastery_color(c.mastery, c.reviews)}}
                        ></span>
                    </div>
                    <strong>{pct(c.mastery)}</strong>
                </div>
                <div className="muted small">
                    {f"Reviewed {c.reviews} time"
                        + ("" if c.reviews == 1 else "s")
                        + f" · next review {when(c.due)}"
                        if c.reviews > 0
                        else "Not quizzed yet: take a quiz to start tracking it."}
                </div>
            </section>
            <section>
                <h4>Linked concepts</h4>
                {linked if len(linked) > 0 else <div className="muted small">No links yet.</div>}
            </section>
            <section>
                <h4>Source notes</h4>
                {[<div key={n.id} className="small">📄 {n.title}</div> for n in c.notes]
                    if len(c.notes) > 0
                    else <div className="muted small">No source note.</div>}
            </section>
        </div>;
    }

    ideas = [
        <div key={s.source_id + s.target_id + s.kind} className="suggestion">
            <div style={{"flex": "1"}}><strong>{s.source}</strong> <span className="muted">
                    {kind_label(s.kind)}
                </span> <strong>{s.target}</strong><div className="muted small">
                    {s.reason}
                </div></div>
            <button
                className="btn small primary"
                onClick={lambda { asyncio.create_task(accept(s)); }}
            >Add</button>
            <button
                className="btn small ghost"
                onClick={lambda { suggestions = [x for x in suggestions if x != s]; }}
            >✕</button>
        </div>
        for s in suggestions
    ];
    helper = <div className="card" style={{"marginTop": "1rem"}}>
        <div className="row">
            <h3 style={{"margin": "0"}}>✨ Missing links</h3>
            <span className="spacer"></span>
            <button className="btn small primary" disabled={suggesting} onClick={ask_suggestions}>
                {"Thinking…" if suggesting else "Suggest links"}
            </button>
        </div>
        <p
            className="muted small"
        >Ask the AI which concepts should be connected but are not yet.</p>
        {<Spinner label="Looking for missing links…" /> if suggesting else None}
        {<ErrorBox
            message={suggestError}
            onRetry={lambda { asyncio.create_task(ask_suggestions()); }}
            title="No suggestions."
        />
            if suggestError != ""
            else None}
        {ideas}
        {<button
            className="btn small"
            style={{"marginTop": "0.6rem"}}
            onClick={accept_all}
        >Add all {len(suggestions)}</button>
            if len(suggestions) > 1
            else None}
        {<div className="muted small">No missing links found: your map looks well connected.</div>
            if suggested and len(suggestions) == 0 and not suggesting and suggestError == ""
            else None}
    </div>;

    everything = [
        <span key={c.id} className="link-chip" onClick={lambda { selected = c.id; }}>
            <span
                className="legend-dot"
                style={{"background": mastery_color(c.mastery, c.reviews)}}
            ></span>
            {c.name}
        </span>
        for c in shown.concepts
    ];

    markers = [
        <marker
            key={k}
            id={"arrow-" + k}
            viewBox="0 0 10 10"
            refX="22"
            refY="5"
            markerWidth="7"
            markerHeight="7"
            orient="auto-start-reverse"
        >
            <path
                d="M 0 0 L 10 5 L 0 10 z"
                fill={"var(--accent)" if k == "prerequisite_of" else "#14b8a6"}
            />
        </marker>
        for k in ["prerequisite_of", "part_of"]
    ];

    return <div className="map-wrap">
        <div>
            <div className="card map-canvas">
                <svg
                    ref={svgRef}
                    viewBox={f"{view[0]} {view[1]} {view[2]} {view[3]}"}
                    onPointerDown={back_down}
                    onPointerMove={moved}
                    onPointerUp={released}
                    onPointerCancel={released}
                    role="img"
                    aria-label="Concept map"
                ><defs>{markers}</defs>{lines}{circles}</svg>
                <div className="map-tools">
                    <button
                        className="btn small"
                        onClick={lambda { zoom_center(0.8); }}
                        title="Zoom in"
                    >＋</button>
                    <button
                        className="btn small"
                        onClick={lambda { zoom_center(1.25); }}
                        title="Zoom out"
                    >－</button>
                    <button
                        className="btn small"
                        onClick={lambda { view = fit_view(pos, aspect()); }}
                        title="Fit to screen"
                    >⤢</button>
                </div>
                <div className="map-legend">
                    <span><span
                            className="legend-dot"
                            style={{"background": "var(--weak)"}}
                        ></span>Weak / new</span>
                    <span><span
                            className="legend-dot"
                            style={{"background": "var(--learning)"}}
                        ></span>Learning</span>
                    <span><span
                            className="legend-dot"
                            style={{"background": "var(--strong)"}}
                        ></span>Strong</span>
                    <span style={{"color": "var(--accent)"}}>→ prerequisite</span>
                    <span style={{"color": "#14b8a6"}}>→ part of</span>
                    <span>— related</span>
                </div>
            </div>
            <div className="card" style={{"marginTop": "1rem"}}>
                <h4 style={{"margin": "0 0 0.5rem"}}>All concepts</h4>
                {everything}
            </div>
        </div>
        <div>{detail}{helper}</div>
    </div>;
}
