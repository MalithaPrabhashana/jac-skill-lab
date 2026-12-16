impl layout_graph(ids: list[str], links: list[LinkInfo]) -> dict[str, list[float]] {
    n = len(ids);
    pos: dict[str, list[float]] = {};
    for (i, cid) in enumerate(ids) {
        angle = i * 2.399963;
        radius = 40.0 * math.sqrt(i + 1);
        pos[cid] = [radius * math.cos(angle), radius * math.sin(angle)];
    }
    if n < 2 {
        return pos;
    }
    spring = 150.0;
    rounds = 320;
    for step in range(rounds) {
        heat = 1.0 - step / rounds;
        force: dict[str, list[float]] = {};
        for cid in ids {
            force[cid] = [0.0, 0.0];
        }
        for i in range(n) {
            a = ids[i];
            pa = pos[a];
            for j in range(i + 1, n) {
                b = ids[j];
                pb = pos[b];
                dx = pa[0] - pb[0];
                dy = pa[1] - pb[1];
                d2 = max(dx * dx + dy * dy, 25.0);
                push = 24000.0 / d2;
                d = math.sqrt(d2);
                fx = dx / d * push;
                fy = dy / d * push;
                force[a][0] += fx;
                force[a][1] += fy;
                force[b][0] -= fx;
                force[b][1] -= fy;
            }
        }
        for l in links {
            if l.source not in pos or l.target not in pos {
                continue;
            }
            pa = pos[l.source];
            pb = pos[l.target];
            dx = pb[0] - pa[0];
            dy = pb[1] - pa[1];
            d = max(math.sqrt(dx * dx + dy * dy), 1.0);
            pull = (d - spring) * 0.06;
            fx = dx / d * pull;
            fy = dy / d * pull;
            force[l.source][0] += fx;
            force[l.source][1] += fy;
            force[l.target][0] -= fx;
            force[l.target][1] -= fy;
        }
        for cid in ids {
            f = force[cid];
            p = pos[cid];
            f[0] -= p[0] * 0.012;
            f[1] -= p[1] * 0.012;
            most = 30.0 * heat + 1.0;
            size = math.sqrt(f[0] * f[0] + f[1] * f[1]);
            scale = min(1.0, most / size) if size > 0 else 0.0;
            pos[cid] = [p[0] + f[0] * scale, p[1] + f[1] * scale];
        }
    }
    return pos;
}

impl ConceptMapTab(course_id: str) -> JsxElement {
    has data: ConceptMap | None = None;
    has error: str = "";
    has pos: dict[str, list[float]] = {};
    has view: list[float] = [450.0, 310.0, 1.0];
    has selected: str = "";
    has mode: str = "graph";
    has query: str = "";
    has suggesting: bool = False;
    has suggestions: list[LinkSuggestion] = [];
    has suggest_error: str = "";
    has show_suggest: bool = False;
    has open_note: str = "";
    has svg_box: Ref[any] = Ref(None);
    has drag: Ref[any] = Ref(None);
    has view_now: Ref[any] = Ref(None);
    has wheel: Ref[any] = Ref(None);
    has pending_fit: Ref[bool] = Ref(False);
    has pos_now: Ref[any] = Ref(None);

    view_now.current = view;
    pos_now.current = pos;

    def fit(p: dict[str, list[float]]) {
        el: any = svg_box.current;
        w = 900.0;
        h = 620.0;
        if el is not None {
            rect: any = el.getBoundingClientRect();
            w = float(rect.width) or 900.0;
            h = float(rect.height) or 620.0;
        }
        if not p {
            view = [w / 2, h / 2, 1.0];
            return;
        }
        xs = [v[0] for v in p.values()];
        ys = [v[1] for v in p.values()];
        span_x = max(max(xs) - min(xs), 1.0) + 160.0;
        span_y = max(max(ys) - min(ys), 1.0) + 120.0;
        k = max(0.25, min(1.6, min(w / span_x, h / span_y)));
        cx = (max(xs) + min(xs)) / 2;
        cy = (max(ys) + min(ys)) / 2;
        view = [w / 2 - cx * k, h / 2 - cy * k, k];
    }

    async def load {
        try {
            got = await concept_map(course_id);
            p = layout_graph([c.id for c in got.concepts], got.links);
            pos = p;
            data = got;
            error = "";
            fit(p);
            pending_fit.current = True;
        } except RemoteError as e {
            error = e.detail;
        }
    }

    def zoom_at(factor: float, px: float, py: float) {
        v: list[float] = view_now.current;
        k = max(0.2, min(3.0, v[2] * factor));
        ratio = k / v[2];
        view = [px - (px - v[0]) * ratio, py - (py - v[1]) * ratio, k];
    }

    def zoom_center(factor: float) {
        el: any = svg_box.current;
        rect: any = el.getBoundingClientRect();
        zoom_at(factor, float(rect.width) / 2, float(rect.height) / 2);
    }

    def down(e: any, node_id: str) {
        e.stopPropagation();
        start = pos.get(node_id, [0.0, 0.0]);
        drag.current = {
            "mode": "node" if node_id != "" else "pan",
            "id": node_id,
            "x": e.clientX,
            "y": e.clientY,
            "ox": start[0],
            "oy": start[1],
            "tx": view[0],
            "ty": view[1],
            "moved": False,
        };
    }

    def move(e: any) {
        d: any = drag.current;
        if d is None {
            return;
        }
        dx: float = e.clientX - d["x"];
        dy: float = e.clientY - d["y"];
        if abs(dx) + abs(dy) > 4 {
            d["moved"] = True;
        }
        if not d["moved"] {
            return;
        }
        if d["mode"] == "pan" {
            view = [d["tx"] + dx, d["ty"] + dy, view[2]];
        } else {
            nxt = dict(pos);
            nxt[d["id"]] = [d["ox"] + dx / view[2], d["oy"] + dy / view[2]];
            pos = nxt;
        }
    }

    def up {
        d: any = drag.current;
        drag.current = None;
        if d is None {
            return;
        }
        if not d["moved"] {
            selected = d["id"];
        }
    }

    def jump(e: any) {
        e.preventDefault();
        if data is None or query.strip() == "" {
            return;
        }
        q = query.strip().lower();
        hits = [c for c in data.concepts if q in c.name.lower()];
        if hits {
            selected = hits[0].id;
            p = pos.get(hits[0].id);
            el: any = svg_box.current;
            if p is not None and el is not None {
                rect: any = el.getBoundingClientRect();
                k = max(view[2], 1.0);
                view = [float(rect.width) / 2 - p[0] * k, float(rect.height) / 2 - p[1] * k, k];
            }
        }
    }

    async def ask_suggestions {
        suggesting = True;
        suggest_error = "";
        show_suggest = True;
        try {
            got = await suggest_missing_links(course_id);
            suggestions = got.suggestions;
            suggest_error = got.error;
        } except RemoteError as e {
            suggest_error = e.detail or "The suggestion request failed.";
        }
        suggesting = False;
    }

    async def accept(s: LinkSuggestion) {
        try {
            await add_link(course_id, s.source_id, s.target_id, s.kind);
            suggestions = [
                x
                for x in suggestions
                if not (x.source_id == s.source_id and x.target_id == s.target_id)
            ];
            got = await concept_map(course_id);
            data = got;
        } except RemoteError as e {
            suggest_error = e.detail;
        }
    }

    async def accept_all {
        try {
            for s in suggestions {
                await add_link(course_id, s.source_id, s.target_id, s.kind);
            }
            suggestions = [];
            show_suggest = False;
            got = await concept_map(course_id);
            data = got;
        } except RemoteError as e {
            suggest_error = e.detail;
        }
    }

    async can with entry {
        await load();
    }

    can with [data, mode] entry {
        if pending_fit.current and svg_box.current is not None {
            pending_fit.current = False;
            fit(pos_now.current);
        }
    }

    can with [mode] entry {
        el: any = svg_box.current;
        if el is not None {
            wheel.current = lambda (e: any) {
                e.preventDefault();
                rect: any = el.getBoundingClientRect();
                zoom_at(
                    1.15 if e.deltaY < 0 else 1 / 1.15, e.clientX - rect.left, e.clientY - rect.top
                );
            };
            el.addEventListener("wheel", wheel.current, {"passive": False});
        }
    }

    can with [mode] exit {
        el: any = svg_box.current;
        if el is not None and wheel.current is not None {
            el.removeEventListener("wheel", wheel.current);
        }
    }

    if error != "" {
        return <ErrorBox message={error} on_retry={load} />;
    }
    if data is None {
        return <Loading text="Drawing your concept map…" />;
    }
    m: ConceptMap = data;
    if not m.concepts {
        return <EmptyState
            icon="🕸️"
            title="No concepts yet"
            text="Upload your first notes in the Notes tab: the AI will pull out key concepts and link them here."
        />;
    }

    names: dict[str, str] = {};
    levels: dict[str, str] = {};
    degree: dict[str, int] = {};
    for c in m.concepts {
        names[c.id] = c.name;
        levels[c.id] = c.level;
        degree[c.id] = 0;
    }
    near: set[str] = set();
    for l in m.links {
        degree[l.source] = degree.get(l.source, 0) + 1;
        degree[l.target] = degree.get(l.target, 0) + 1;
        if l.source == selected {
            near.add(l.target);
        }
        if l.target == selected {
            near.add(l.source);
        }
    }
    q = query.strip().lower();
    counts = {"weak": 0, "learning": 0, "strong": 0};
    for c in m.concepts {
        counts[c.level] = counts.get(c.level, 0) + 1;
    }

    edge_lines: list[JsxElement] = [];
    for l in m.links {
        a = pos.get(l.source);
        b = pos.get(l.target);
        if a is None or b is None {
            continue;
        }
        dx = b[0] - a[0];
        dy = b[1] - a[1];
        d = max(math.sqrt(dx * dx + dy * dy), 1.0);
        rb = 11.0 + min(degree.get(l.target, 0), 6) * 1.5 + 3.0;
        hl = selected != "" and (l.source == selected or l.target == selected);
        dim = selected != "" and not hl;
        edge_lines.append(
            <line
                key={l.id}
                x1={a[0]}
                y1={a[1]}
                x2={b[0] - dx / d * rb}
                y2={b[1] - dy / d * rb}
                className={"edge-line " + l.kind + (" hl" if hl else "")}
                opacity={0.2 if dim else 1}
                markerEnd={"url(#sg-arrow)" if l.kind != "related_to" else None}
            >
                <title>
                    {names.get(l.source, "")
                        + " "
                        + KIND_LABEL.get(l.kind, l.kind)
                        + " "
                        + names.get(l.target, "")}
                </title>
            </line>,
        );
    }

    node_marks: list[JsxElement] = [];
    for c in m.concepts {
        p = pos.get(c.id);
        if p is None {
            continue;
        }
        r = 11.0 + min(degree.get(c.id, 0), 6) * 1.5;
        is_sel = c.id == selected;
        hit = q != "" and q in c.name.lower();
        faded = (selected != "" and not is_sel and c.id not in near) or (q != "" and not hit);
        node_marks.append(
            <g
                key={c.id}
                transform={f"translate({p[0]},{p[1]})"}
                className="map-node"
                opacity={0.25 if faded else 1}
                onPointerDown={lambda (e: any) { down(e, c.id); }}
                style={{"cursor": "pointer"}}
                role="button"
                aria-label={f"{c.name}, {c.level}"}
            >
                <circle r={r + 5} className={"node-halo" + (" on" if is_sel or hit else "")} />
                <circle r={r} className={"node-dot " + c.level} />
                <text y={r + 15} textAnchor="middle" className="node-label">{c.name}</text>
            </g>,
        );
    }

    canvas = <div className="card map-canvas">
        <svg
            ref={svg_box}
            onPointerDown={lambda (e: any) { down(e, ""); }}
            onPointerMove={move}
            onPointerUp={lambda { up(); }}
            onPointerLeave={lambda { drag.current = None; }}
            role="img"
            aria-label="Concept map"
        >
            <defs>
                <marker
                    id="sg-arrow"
                    viewBox="0 0 10 10"
                    refX="9"
                    refY="5"
                    markerWidth="7"
                    markerHeight="7"
                    orient="auto-start-reverse"
                ><path d="M0,0 L10,5 L0,10 z" className="arrowhead" /></marker>
            </defs>
            <g transform={f"translate({view[0]},{view[1]}) scale({view[2]})"}>
                {edge_lines}
                {node_marks}
            </g>
        </svg>
        <div className="map-tools">
            <button
                className="btn small icon"
                onClick={lambda { zoom_center(1.25); }}
                aria-label="Zoom in"
            >＋</button>
            <button
                className="btn small icon"
                onClick={lambda { zoom_center(0.8); }}
                aria-label="Zoom out"
            >－</button>
            <button className="btn small" onClick={lambda { fit(pos); }}>Fit</button>
            <button
                className="btn small"
                onClick={lambda {
                    relaid = layout_graph([c.id for c in m.concepts], m.links);
                    pos = relaid;
                    fit(relaid);
                }}
            >Re-layout</button>
        </div>
        <div className="map-legend">
            <span><i className="dot weak" />Weak</span>
            <span><i className="dot learning" />Learning</span>
            <span><i className="dot strong" />Strong</span>
            <span className="muted">→ prerequisite · ⇢ part of · — related</span>
        </div>
    </div>;

    ordered = sorted(m.concepts, key=lambda (c: ConceptInfo) -> float { c.mastery });
    listing = <div className="card" style={{"padding": "6px 16px"}}>
        {[
            <div
                key={c.id}
                className="concept-row"
                style={{"cursor": "pointer"}}
                onClick={lambda { selected = c.id; }}
            >
                <div className="row" style={{"gap": "8px", "flexWrap": "nowrap"}}>
                    <span className={"dot " + c.level} />
                    <b
                        className={"grow" if c.id != selected else "grow"}
                        style={{"color": "var(--accent)" if c.id == selected else "inherit"}}
                    >{c.name}</b>
                </div>
                <div className="small muted">{c.definition}</div>
                <LevelPill level={c.level} mastery={c.mastery} />
            </div>
            for c in ordered
            if q == "" or q in c.name.lower()
        ]}
    </div>;

    side = <div className="card stack">
        <h3 style={{"margin": "0"}}>Concept details</h3>
        <p
            className="muted small"
        >Click a concept on the map to see its definition, links, source notes and mastery.</p>
        <div className="row small">
            <span className="pill weak">{counts.get("weak", 0)} weak</span>
            <span className="pill learning">{counts.get("learning", 0)} learning</span>
            <span className="pill strong">{counts.get("strong", 0)} strong</span>
        </div>
        <p className="small muted" style={{"margin": "0"}}>{len(m.concepts)} concepts · {len(
                m.links
            )} links</p>
    </div>;
    if selected != "" {
        side = <ConceptPanel
            key={selected}
            course_id={course_id}
            concept_id={selected}
            on_pick={lambda (cid: str) { selected = cid; }}
            on_close={lambda { selected = ""; }}
            on_note={lambda (nid: str) { open_note = nid; }}
        />;
    }

    return <div className="stack">
        <div className="row between">
            <form className="row grow" onSubmit={jump} style={{"maxWidth": "420px"}}>
                <input
                    value={query}
                    placeholder="Find a concept…"
                    aria-label="Find a concept"
                    onInput={lambda (e: any) { query = e.target.value; }}
                />
            </form>
            <div className="row">
                <div className="segmented" role="tablist">
                    <button
                        className={"on" if mode == "graph" else ""}
                        onClick={lambda {
                            pending_fit.current = True;
                            mode = "graph";
                        }}
                    >Graph</button>
                    <button
                        className={"on" if mode == "list" else ""}
                        onClick={lambda { mode = "list"; }}
                    >List</button>
                </div>
                <button className="btn primary" onClick={ask_suggestions} disabled={suggesting}>
                    {<><Spinner />Thinking…</> if suggesting else "✨ Suggest missing links"}
                </button>
            </div>
        </div>
        <div className="map-wrap">
            {canvas if mode == "graph" else listing}
            <div className="detail-panel">{side}</div>
        </div>
        {<Modal title="Suggested links" on_close={lambda { show_suggest = False; }}>
            {<Loading text="The AI is looking for missing links in your notes…" />
                if suggesting
                else (
                    <ErrorBox message={suggest_error} on_retry={ask_suggestions} />
                        if suggest_error != ""
                        else (
                            <EmptyState
                                icon="✅"
                                title="No missing links found"
                                text="Your map already connects these concepts well."
                            />
                                if not suggestions
                                else <div className="stack">
                                    {[
                                        <div
                                            key={s.source_id + s.target_id}
                                            className="card flat row"
                                            style={{"padding": "12px"}}
                                        >
                                            <div className="grow">
                                                <div><b>{s.source}</b> <span className="muted">
                                                        {KIND_LABEL.get(s.kind, s.kind)}
                                                    </span> <b>{s.target}</b></div>
                                                <div className="small muted">{s.reason}</div>
                                            </div>
                                            <button
                                                className="btn small primary"
                                                onClick={lambda { accept(s) }}
                                            >Add</button>
                                            <button
                                                className="btn small ghost"
                                                onClick={lambda { suggestions = [x for x in suggestions if x != s]; }}
                                            >Skip</button>
                                        </div>
                                        for s in suggestions
                                    ]}
                                    <div className="row">
                                        <button
                                            className="btn primary"
                                            onClick={accept_all}
                                        >Add all {len(suggestions)}</button>
                                    </div>
                                </div>
                        )
                )}
        </Modal>
            if show_suggest
            else None}
        {<NoteViewer
            course_id={course_id}
            note_id={open_note}
            on_close={lambda { open_note = ""; }}
        />
            if open_note != ""
            else None}
    </div>;
}

impl ConceptPanel(
    course_id: str,
    concept_id: str,
    on_pick: Callable[[str], None],
    on_close: Callable[[], None],
    on_note: Callable[[str], None],
) -> JsxElement {
    has detail: ConceptDetail | None = None;
    has error: str = "";

    async def load {
        try {
            got = await concept_detail(course_id, concept_id);
            detail = got;
            error = "";
        } except RemoteError as e {
            error = e.detail;
        }
    }

    async can with entry {
        await load();
    }

    if error != "" {
        return <div className="card"><ErrorBox message={error} on_retry={load} /></div>;
    }
    if detail is None {
        return <div className="card"><Loading /></div>;
    }
    d: ConceptDetail = detail;
    c = d.concept;
    return <div className="card stack">
        <div className="row between" style={{"alignItems": "flex-start"}}>
            <h2 style={{"margin": "0"}} className="grow">{c.name}</h2>
            <button
                className="btn ghost icon small"
                onClick={lambda { on_close(); }}
                aria-label="Close details"
            >✕</button>
        </div>
        <div className="row">
            <LevelPill level={c.level} mastery={c.mastery} />
            <span className="pill">{c.difficulty}</span>
        </div>
        <p style={{"margin": "0"}}>{c.definition}</p>
        <div>
            <div className="row between small">
                <span className="muted">Mastery</span>
                <b>{pct(c.mastery)}</b>
            </div>
            <Meter value={c.mastery} level={c.level} />
            <p
                className="small muted"
                style={{"marginTop": "6px", "marginBottom": "0"}}
            >{"Not quizzed yet"
                    if c.reviews == 0
                    else f"Quizzed {c.reviews}× · last score {pct(d.last_score)}"} · next review {fmt_due(
                    c.next_review
                )}</p>
        </div>
        <div>
            <h4>Linked concepts</h4>
            {<p className="small muted">No links yet. Try “Suggest missing links”.</p>
                if not d.linked
                else None}
            {[
                <div
                    key={l.id + l.kind + str(l.outgoing)}
                    className="link-chip"
                    onClick={lambda { on_pick(l.id); }}
                    role="button"
                >
                    <span className={"dot " + l.level} />
                    <span className="small grow">
                        {<>
                            <span className="muted">{KIND_LABEL.get(l.kind, l.kind)} </span>
                            <b>{l.name}</b>
                        </>
                            if l.outgoing
                            else <>
                                <b>{l.name}</b>
                                <span className="muted"> {KIND_LABEL.get(
                                        l.kind, l.kind
                                    )} this</span>
                            </>}
                    </span>
                </div>
                for l in d.linked
            ]}
        </div>
        <div>
            <h4>Source notes</h4>
            {[
                <div
                    key={s.id}
                    className="link-chip"
                    onClick={lambda { on_note(s.id); }}
                    role="button"
                >
                    <span aria-hidden="true">
                        {"📕" if s.kind == "pdf" else ("🖼️" if s.kind == "image" else "📝")}
                    </span>
                    <span className="small">{s.title}</span>
                </div>
                for s in d.sources
            ]}
        </div>
    </div>;
}
