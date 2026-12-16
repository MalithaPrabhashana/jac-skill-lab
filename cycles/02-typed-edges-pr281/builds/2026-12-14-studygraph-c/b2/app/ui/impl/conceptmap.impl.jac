impl layout(
    ids: list[str], pairs: list[list[str]], width: float, height: float
) -> dict[str, list[float]] {
    n = len(ids);
    pos: dict[str, list[float]] = {};
    if n == 0 {
        return pos;
    }
    cx = width / 2.0;
    cy = height / 2.0;
    r0 = min(width, height) * 0.42;
    for (i, nid) in enumerate(ids) {
        rr = r0 * math.sqrt((i + 0.5) / n);
        a = i * 2.399963;
        pos[nid] = [cx + rr * math.cos(a), cy + rr * math.sin(a)];
    }
    k = math.sqrt(width * height / n) * 0.5;
    temp = width / 7.0;
    iters = 320 if n < 50 else (200 if n < 120 else 110);
    for it in range(iters) {
        dx_all: dict[str, float] = {};
        dy_all: dict[str, float] = {};
        for nid in ids {
            dx_all[nid] = 0.0;
            dy_all[nid] = 0.0;
        }
        for i in range(n) {
            a_id = ids[i];
            pa = pos[a_id];
            for j in range(i + 1, n) {
                b_id = ids[j];
                pb = pos[b_id];
                dx = pa[0] - pb[0];
                dy = pa[1] - pb[1];
                d2 = dx * dx + dy * dy;
                if d2 < 0.01 {
                    dx = 0.1 * (i - j);
                    dy = 0.1;
                    d2 = dx * dx + dy * dy;
                }
                d = math.sqrt(d2);
                f = k * k / d;
                fx = dx / d * f;
                fy = dy / d * f;
                dx_all[a_id] += fx;
                dy_all[a_id] += fy;
                dx_all[b_id] -= fx;
                dy_all[b_id] -= fy;
            }
        }
        for pair in pairs {
            pa = pos.get(pair[0], None);
            pb = pos.get(pair[1], None);
            if pa is None or pb is None {
                continue;
            }
            dx = pa[0] - pb[0];
            dy = pa[1] - pb[1];
            d = max(0.1, math.sqrt(dx * dx + dy * dy));
            f = d * d / k;
            fx = dx / d * f;
            fy = dy / d * f;
            dx_all[pair[0]] -= fx;
            dy_all[pair[0]] -= fy;
            dx_all[pair[1]] += fx;
            dy_all[pair[1]] += fy;
        }
        for nid in ids {
            p = pos[nid];
            gx = (cx - p[0]) * 0.035;
            gy = (cy - p[1]) * 0.035;
            mx = dx_all[nid] + gx * k / 10.0;
            my = dy_all[nid] + gy * k / 10.0;
            m = max(0.01, math.sqrt(mx * mx + my * my));
            step = min(m, temp);
            pos[nid] = [p[0] + mx / m * step, p[1] + my / m * step];
        }
        temp = max(1.0, temp * 0.97);
    }
    return fit(pos, width, height);
}

impl fit(pos: dict[str, list[float]], width: float, height: float) -> dict[str, list[float]] {
    if len(pos) == 0 {
        return pos;
    }
    xs = [p[0] for p in pos.values()];
    ys = [p[1] for p in pos.values()];
    (x0, x1, y0, y1) = (min(xs), max(xs), min(ys), max(ys));
    mx = 90.0;
    my = 50.0;
    sx = (width - 2 * mx) / max(1.0, x1 - x0);
    sy = (height - 2 * my - 20) / max(1.0, y1 - y0);
    sc = min(sx, sy, 2.5);
    ox = (width - (x1 - x0) * sc) / 2.0;
    oy = (height - (y1 - y0) * sc) / 2.0 - 8;
    out: dict[str, list[float]] = {};
    for (nid, p) in pos.items() {
        out[nid] = [ox + (p[0] - x0) * sc, oy + (p[1] - y0) * sc];
    }
    return out;
}

impl declutter(
    pos: dict[str, list[float]], widths: dict[str, float], width: float, height: float
) -> dict[str, list[float]] {
    ids = list(pos.keys());
    n = len(ids);
    out: dict[str, list[float]] = {};
    for nid in ids {
        out[nid] = [pos[nid][0], pos[nid][1]];
    }
    for it in range(120) {
        moved = False;
        for i in range(n) {
            a = out[ids[i]];
            for j in range(i + 1, n) {
                b = out[ids[j]];
                need_x = (widths.get(ids[i], 60.0) + widths.get(ids[j], 60.0)) / 2.0;
                need_y = 46.0;
                dx = b[0] - a[0];
                dy = b[1] - a[1];
                if abs(dx) < need_x and abs(dy) < need_y {
                    ox = need_x - abs(dx);
                    oy = need_y - abs(dy);
                    if oy < ox {
                        push = oy / 2.0 + 0.5;
                        sy = 1.0 if dy >= 0 else -1.0;
                        a[1] -= sy * push;
                        b[1] += sy * push;
                    } else {
                        push = ox / 2.0 + 0.5;
                        sx = 1.0 if dx >= 0 else -1.0;
                        a[0] -= sx * push;
                        b[0] += sx * push;
                    }
                    moved = True;
                }
            }
        }
        for nid in ids {
            p = out[nid];
            half = widths.get(nid, 60.0) / 2.0;
            p[0] = min(width - half, max(half, p[0]));
            p[1] = min(height - 36.0, max(28.0, p[1]));
        }
        if not moved {
            break;
        }
    }
    return out;
}

impl kind_class(kind: str) -> str {
    if kind == "prerequisite of" {
        return "edge-prereq";
    }
    if kind == "part of" {
        return "edge-part";
    }
    return "edge-related";
}

impl node_radius(difficulty: str) -> float {
    if difficulty == "hard" {
        return 19.0;
    }
    if difficulty == "medium" {
        return 16.0;
    }
    return 13.0;
}

impl ConceptMapTab(courseId: str, onGo: any) -> JsxElement {
    has data: ConceptMap | None = None;
    has loading: bool = True;
    has error: str = "";
    has pos: dict[str, list[float]] = {};
    has selected: str = "";
    has detail: ConceptDetail | None = None;
    has detailLoading: bool = False;
    has detailError: str = "";
    has view: list[float] = [0.0, 0.0, 1.0];
    has drag: Ref[any] = Ref(None);
    has svgRef: Ref[any] = Ref(None);
    has wheel: Ref[any] = Ref(None);
    has suggestions: list[LinkSuggestion] = [];
    has suggesting: bool = False;
    has suggestError: str = "";
    has suggestShown: bool = False;
    has search: str = "";
    has noteOpen: str = "";

    async def load {
        loading = True;
        error = "";
        try {
            got: ConceptMap = await concept_map(courseId);
            data = got;
            ids = [c.id for c in got.concepts];
            pairs = [[l.source, l.target] for l in got.links];
            widths: dict[str, float] = {
                c.id: min(26, len(c.name)) * 8.6 + 10.0
                for c in got.concepts
            };
            pos = declutter(layout(ids, pairs, MAP_W, MAP_H), widths, MAP_W, MAP_H);
            view = [0.0, 0.0, 1.0];
        } except RemoteError as e {
            error = error_text(e);
        }
        loading = False;
    }

    async def reload_links {
        try {
            got: ConceptMap = await concept_map(courseId);
            data = got;
        } except RemoteError as e {
            print("map reload failed", e);
        }
    }

    async def open_detail(cid: str) {
        selected = cid;
        detailLoading = True;
        detailError = "";
        try {
            got: ConceptDetail = await concept_detail(courseId, cid);
            detail = got;
        } except RemoteError as e {
            detailError = error_text(e);
        }
        detailLoading = False;
    }

    async can with entry {
        await load();
    }

    can with entry {
        def on_wheel(e: any) {
            e.preventDefault();
            factor = 1.12 if e.deltaY < 0 else 1.0 / 1.12;
            v = view;
            nk = min(3.5, max(0.35, v[2] * factor));
            cx = MAP_W / 2.0;
            cy = MAP_H / 2.0;
            view = [cx - (cx - v[0]) * nk / v[2], cy - (cy - v[1]) * nk / v[2], nk];
        }
        wheel.current = on_wheel;
    }

    can with [loading] entry {
        el = svgRef.current;
        if el is not None and wheel.current is not None {
            el.addEventListener("wheel", wheel.current, {"passive": False});
        }
    }

    can with [loading] exit {
        el = svgRef.current;
        if el is not None and wheel.current is not None {
            el.removeEventListener("wheel", wheel.current);
        }
    }

    def scale_of -> float {
        el = svgRef.current;
        if el is None {
            return 1.0;
        }
        box = el.getBoundingClientRect();
        if box.width <= 0 {
            return 1.0;
        }
        return max(MAP_W / box.width, MAP_H / box.height);
    }

    def node_down(e: any, cid: str) {
        e.stopPropagation();
        drag.current = {"mode": "node", "id": cid, "x": e.clientX, "y": e.clientY, "moved": False};
        if svgRef.current is not None {
            svgRef.current.setPointerCapture(e.pointerId);
        }
    }

    def bg_down(e: any) {
        drag.current = {"mode": "pan", "id": "", "x": e.clientX, "y": e.clientY, "moved": False};
        if svgRef.current is not None {
            svgRef.current.setPointerCapture(e.pointerId);
        }
    }

    def moved(e: any) {
        d = drag.current;
        if d is None {
            return;
        }
        s = scale_of();
        ddx = (e.clientX - d["x"]) * s;
        ddy = (e.clientY - d["y"]) * s;
        if abs(ddx) + abs(ddy) < 2 {
            return;
        }
        drag.current = {
            "mode": d["mode"],
            "id": d["id"],
            "x": e.clientX,
            "y": e.clientY,
            "moved": True,
        };
        if d["mode"] == "node" {
            old = pos.get(d["id"], None);
            if old is not None {
                k = view[2];
                np = dict(pos);
                np[d["id"]] = [old[0] + ddx / k, old[1] + ddy / k];
                pos = np;
            }
        } else {
            view = [view[0] + ddx, view[1] + ddy, view[2]];
        }
    }

    async def released(e: any) {
        d = drag.current;
        drag.current = None;
        if d is None {
            return;
        }
        if d["mode"] == "node" and not d["moved"] {
            await open_detail(d["id"]);
        }
    }

    def zoom(factor: float) {
        v = view;
        nk = min(3.5, max(0.35, v[2] * factor));
        cx = MAP_W / 2.0;
        cy = MAP_H / 2.0;
        view = [cx - (cx - v[0]) * nk / v[2], cy - (cy - v[1]) * nk / v[2], nk];
    }

    async def ask_suggestions {
        suggestShown = True;
        suggesting = True;
        suggestError = "";
        suggestions = [];
        try {
            got: SuggestResult = await suggest_missing_links(courseId);
            if got.error != "" {
                suggestError = got.error;
            } else {
                suggestions = got.suggestions;
            }
        } except RemoteError as e {
            suggestError = error_text(e);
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
            await reload_links();
            if selected != "" {
                await open_detail(selected);
            }
        } except RemoteError as e {
            suggestError = error_text(e);
        }
    }

    async def accept_all {
        pending = suggestions;
        for s in pending {
            try {
                await add_link(courseId, s.source_id, s.target_id, s.kind);
            } except RemoteError as e {
                print("skip", e);
            }
        }
        suggestions = [];
        await reload_links();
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
            await delete_link(courseId, link_id);
            await reload_links();
            if selected != "" {
                await open_detail(selected);
            }
        } except RemoteError as e {
            detailError = error_text(e);
        }
    }

    async def find(e: any) {
        e.preventDefault();
        q = search.strip().lower();
        if q == "" or data is None {
            return;
        }
        hits = [c for c in data.concepts if q in c.name.lower()];
        if len(hits) > 0 {
            await open_detail(hits[0].id);
        }
    }

    if loading {
        return <Spinner label="Loading concept map" />;
    }
    if error != "" {
        return <ErrorBox message={error} onRetry={load} />;
    }
    if data is None or len(data.concepts) == 0 {
        return <EmptyState
            icon="🕸"
            title="No concepts yet"
            text="Upload notes in the Notes tab. StudyGraph pulls out the key concepts and links them into a map here."
        >
            <button
                className="btn btn-primary"
                onClick={lambda { onGo("notes"); }}
            >Go to Notes</button>
        </EmptyState>;
    }

    by_id: dict[str, ConceptInfo] = {c.id: c for c in data.concepts};
    neighbours: set[str] = set();
    if selected != "" {
        for l in data.links {
            if l.source == selected {
                neighbours.add(l.target);
            }
            if l.target == selected {
                neighbours.add(l.source);
            }
        }
    }
    q = search.strip().lower();
    note_titles: dict[str, str] = {n.id: n.title for n in data.notes};
    strong = len([c for c in data.concepts if mastery_level(c.mastery) == "strong"]);
    learning = len([c for c in data.concepts if mastery_level(c.mastery) == "learning"]);
    weak = len(data.concepts) - strong - learning;

    edge_marks: list[any] = [];
    for l in data.links {
        a = pos.get(l.source, None);
        b = pos.get(l.target, None);
        if a is None or b is None {
            continue;
        }
        dx = b[0] - a[0];
        dy = b[1] - a[1];
        d = max(1.0, math.sqrt(dx * dx + dy * dy));
        ta = by_id.get(l.target, None);
        rb = node_radius(ta.difficulty) + 4.0 if ta is not None else 16.0;
        ex = b[0] - dx / d * rb;
        ey = b[1] - dy / d * rb;
        lit = selected != "" and (l.source == selected or l.target == selected);
        dim = selected != "" and not lit;
        cls = "edge "
            + kind_class(l.kind)
            + (" edge-suggested" if l.suggested else "")
            + (" lit" if lit else "")
            + (" dim" if dim else "");
        marker = "" if l.kind == "related to" else ("url(#arrow-lit)" if lit else "url(#arrow)");
        edge_marks.append(
            <line key={l.id} className={cls} x1={a[0]} y1={a[1]} x2={ex} y2={ey} markerEnd={marker}>
                <title>
                    {f"{by_id[l.source].name if l.source in by_id else '?'} — {l.kind} → "
                        f"{ta.name if ta is not None else '?'}"}
                </title>
            </line>,
        );
    }

    node_marks: list[any] = [];
    for c in data.concepts {
        p = pos.get(c.id, None);
        if p is None {
            continue;
        }
        r = node_radius(c.difficulty);
        is_sel = c.id == selected;
        is_near = c.id in neighbours;
        is_hit = q != "" and q in c.name.lower();
        dim = (selected != "" and not is_sel and not is_near)
            or (q != "" and not is_hit and not is_sel);
        cls = "node"
            + (" sel" if is_sel else "")
            + (" near" if is_near else "")
            + (" hit" if is_hit else "")
            + (" dim" if dim else "");
        label = c.name if len(c.name) <= 26 else c.name[:24] + "…";
        node_marks.append(
            <g
                key={c.id}
                className={cls}
                transform={f"translate({p[0]} {p[1]})"}
                onPointerDown={lambda (e: any) { node_down(e, c.id); }}
                role="button"
                tabIndex={0}
                aria-label={f"{c.name}, mastery {pct(c.mastery)}"}
                onKeyDown={lambda (e: any) {
                    if e.key == "Enter" {
                        asyncio.create_task(open_detail(c.id));
                    }
                }}
            >
                <circle r={r + 5.0} className="halo"></circle>
                <circle r={r} fill={mastery_color(c.mastery)}></circle>
                <text y={r + 18.0} textAnchor="middle">{label}</text>
                <title>{f"{c.name} — {mastery_level(c.mastery)} ({pct(c.mastery)})"}</title>
            </g>,
        );
    }

    panel: any = None;
    if selected == "" {
        panel = <div className="detail-hint">
            <h3>Explore your map</h3>
            <p
                className="muted"
            >Click a concept to see its definition, linked concepts, source notes and mastery. Drag concepts to rearrange them, drag the background to pan, and scroll or use the buttons to zoom.</p>
            <div className="mini-stats">
                <div><strong>{len(data.concepts)}</strong><span>concepts</span></div>
                <div><strong>{len(data.links)}</strong><span>links</span></div>
                <div><strong>{len(data.notes)}</strong><span>notes</span></div>
            </div>
            <div className="mastery-split">
                <span className="badge badge-weak">{weak} weak</span>
                <span className="badge badge-learning">{learning} learning</span>
                <span className="badge badge-strong">{strong} strong</span>
            </div>
        </div>;
    } elif detailLoading and (detail is None or detail.concept.id != selected) {
        panel = <Spinner label="Loading concept" />;
    } elif detailError != "" {
        panel = <ErrorBox message={detailError} onRetry={lambda { open_detail(selected) }} />;
    } elif detail is not None {
        dc = detail.concept;
        panel = <div className="detail">
            <div className="detail-top">
                <h3>{dc.name}</h3>
                <button
                    className="icon-btn"
                    onClick={lambda {
                        selected = "";
                        detail = None;
                    }}
                    aria-label="Close details"
                >✕</button>
            </div>
            <div className="row">
                <MasteryBadge m={dc.mastery} />
                <span className="badge badge-neutral">{dc.difficulty}</span>
                <span className="muted small">
                    {when_due(dc.next_review)}
                    {f" · reviewed {dc.reviews}×" if dc.reviews > 0 else " · not quizzed yet"}
                </span>
            </div>
            <div className="mastery-meter" aria-hidden="true">
                <div
                    style={{"width": pct(dc.mastery), "background": mastery_color(dc.mastery)}}
                ></div>
            </div>
            <p className="definition">{dc.definition}</p>
            <h4>Linked concepts</h4>
            {<ul className="link-list">
                {[
                    <li key={lc.link_id}>
                        <span className="link-kind">
                            {(lc.kind if lc.outgoing else "← " + lc.kind)}
                        </span>
                        <button
                            className="chip"
                            style={{"borderLeft": "4px solid " + mastery_color(lc.mastery)}}
                            onClick={lambda { open_detail(lc.id) }}
                        >{lc.name}</button>
                        <button
                            className="icon-btn icon-small"
                            title="Remove this link"
                            aria-label={f"Remove link to {lc.name}"}
                            onClick={lambda { unlink(lc.link_id) }}
                        >✕</button>
                    </li>
                    for lc in detail.linked
                ]}
            </ul>
                if len(detail.linked) > 0
                else <p className="muted small">No links yet. Try “Suggest missing links”.</p>}
            <h4>Source notes</h4>
            <div className="chips">
                {[
                    <button
                        key={n.id}
                        className="chip chip-note"
                        onClick={lambda { noteOpen = n.id; }}
                    >📄 {n.title}</button>
                    for n in detail.notes
                ]}
            </div>
        </div>;
    }

    suggest_box: any = None;
    if suggestShown {
        inner: any = None;
        if suggesting {
            inner = <Spinner label="Asking the AI for missing links…" />;
        } elif suggestError != "" {
            inner = <ErrorBox message={suggestError} onRetry={ask_suggestions} />;
        } elif len(suggestions) == 0 {
            inner = <p
                className="muted"
            >No new links to suggest right now. Your map looks well connected.</p>;
        } else {
            inner = <ul className="suggest-list">
                {[
                    <li key={s.source_id + s.target_id}>
                        <div className="suggest-text"><strong>{s.source_name}</strong> <span
                                className={"kind-tag " + kind_class(s.kind)}
                            >{s.kind}</span> <strong>{s.target_name}</strong>{<div
                                className="muted small"
                            >{s.reason}</div>
                                if s.reason != ""
                                else None}</div>
                        <div className="row">
                            <button
                                className="btn btn-primary btn-small"
                                onClick={lambda { accept(s) }}
                            >Add</button>
                            <button
                                className="btn btn-ghost btn-small"
                                onClick={lambda { dismiss(s); }}
                            >Dismiss</button>
                        </div>
                    </li>
                    for s in suggestions
                ]}
            </ul>;
        }
        suggest_box = <section className="panel suggest-panel">
            <div className="section-head tight">
                <h3>AI-suggested links</h3>
                <div className="row">
                    {<button className="btn btn-small" onClick={accept_all}>Add all</button>
                        if len(suggestions) > 1 and not suggesting
                        else None}
                    <button
                        className="btn btn-ghost btn-small"
                        onClick={lambda { suggestShown = False; }}
                    >Close</button>
                </div>
            </div>
            {inner}
        </section>;
    }

    ranked = sorted(data.concepts, key=lambda (c: ConceptInfo) -> float { c.mastery });

    return <div className="map-tab">
        <div className="map-toolbar">
            <form className="map-search" onSubmit={find}>
                <input
                    type="search"
                    placeholder="Find a concept…"
                    aria-label="Find a concept"
                    value={search}
                    onInput={lambda (e: any) { search = e.target.value; }}
                />
            </form>
            <div className="legend" aria-label="Legend">
                <span><i className="dot" style={{"background": "#e5484d"}}></i>weak</span>
                <span><i className="dot" style={{"background": "#e2a400"}}></i>learning</span>
                <span><i className="dot" style={{"background": "#22a06b"}}></i>strong</span>
                <span><i className="ln ln-prereq"></i>prerequisite of</span>
                <span><i className="ln ln-part"></i>part of</span>
                <span><i className="ln ln-related"></i>related to</span>
            </div>
            <button className="btn btn-primary" onClick={ask_suggestions} disabled={suggesting}>
                {"Thinking…" if suggesting else "✨ Suggest missing links"}
            </button>
        </div>
        {suggest_box}
        <div className="map-layout">
            <div className="map-canvas panel">
                <svg
                    ref={svgRef}
                    className="map-svg"
                    viewBox={f"0 0 {MAP_W} {MAP_H}"}
                    onPointerDown={bg_down}
                    onPointerMove={moved}
                    onPointerUp={released}
                    onPointerCancel={lambda { drag.current = None; }}
                    role="img"
                    aria-label="Concept map"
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
                        ><path d="M0,0 L10,5 L0,10 z" className="arrow-head"></path></marker>
                        <marker
                            id="arrow-lit"
                            viewBox="0 0 10 10"
                            refX="9"
                            refY="5"
                            markerWidth="7"
                            markerHeight="7"
                            orient="auto-start-reverse"
                        ><path d="M0,0 L10,5 L0,10 z" className="arrow-head lit"></path></marker>
                    </defs>
                    <g transform={f"translate({view[0]} {view[1]}) scale({view[2]})"}>
                        <g>{edge_marks}</g>
                        <g>{node_marks}</g>
                    </g>
                </svg>
                <div className="zoom-btns">
                    <button
                        className="icon-btn"
                        onClick={lambda { zoom(1.25); }}
                        aria-label="Zoom in"
                    >+</button>
                    <button
                        className="icon-btn"
                        onClick={lambda { zoom(0.8); }}
                        aria-label="Zoom out"
                    >−</button>
                    <button
                        className="icon-btn"
                        onClick={lambda { view = [0.0, 0.0, 1.0]; }}
                        aria-label="Reset view"
                    >⟲</button>
                </div>
            </div>
            <aside className="map-detail panel">{panel}</aside>
        </div>
        <section className="panel concept-table">
            <div className="section-head tight">
                <h3>All concepts</h3>
                <span className="muted small">weakest first</span>
            </div>
            <ul className="concept-rows">
                {[
                    <li key={c.id}>
                        <button
                            className={"concept-row" + (" on" if c.id == selected else "")}
                            onClick={lambda { open_detail(c.id) }}
                        >
                            <span
                                className="course-dot"
                                style={{"background": mastery_color(c.mastery)}}
                            ></span>
                            <span className="concept-row-name">{c.name}</span>
                            <span className="muted small">{c.difficulty}</span>
                            <span className="muted small row-sources">
                                {", ".join([note_titles.get(s, "") for s in c.sources][:2])}
                            </span>
                            <MasteryBadge m={c.mastery} />
                        </button>
                    </li>
                    for c in ranked
                ]}
            </ul>
        </section>
        {<NoteViewer courseId={courseId} noteId={noteOpen} onClose={lambda { noteOpen = ""; }} />
            if noteOpen != ""
            else None}
    </div>;
}
