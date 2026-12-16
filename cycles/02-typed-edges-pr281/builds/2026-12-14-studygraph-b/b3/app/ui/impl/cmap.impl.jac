impl kind_text(kind: str, outgoing: bool) -> str {
    if kind == "prerequisite_of" {
        return "is a prerequisite of" if outgoing else "builds on";
    }
    if kind == "part_of" {
        return "is part of" if outgoing else "includes";
    }
    return "is related to";
}

impl kind_short(kind: str) -> str {
    if kind == "prerequisite_of" {
        return "prerequisite of";
    }
    if kind == "part_of" {
        return "part of";
    }
    return "related to";
}

impl radius_of(c: ConceptInfo) -> float {
    return 13.0 + 3.0 * min(c.notes, 4);
}

impl layout(concepts: list[ConceptInfo], links: list[LinkInfo]) -> dict[str, list[float]] {
    n = len(concepts);
    pos: dict[str, list[float]] = {};
    if n == 0 {
        return pos;
    }
    index: dict[str, int] = {};
    xs: list[float] = [];
    ys: list[float] = [];
    for (i, c) in enumerate(concepts) {
        index[c.id] = i;
        angle = i * 2.399963;
        r = 40.0 * math.sqrt(i + 1.0);
        xs.append(r * math.cos(angle));
        ys.append(r * math.sin(angle));
    }
    pairs: list[list[int]] = [];
    for l in links {
        a = index.get(l.source, -1);
        b = index.get(l.target, -1);
        if a >= 0 and b >= 0 {
            pairs.append([a, b]);
        }
    }
    k = 100.0;
    far = (3.0 * k) * (3.0 * k);
    temp = 60.0;
    steps = 320 if n <= 80 else 200;
    for step in range(steps) {
        dx = [0.0] * n;
        dy = [0.0] * n;
        for i in range(n) {
            for j in range(i + 1, n) {
                ddx = xs[i] - xs[j];
                ddy = ys[i] - ys[j];
                d2 = ddx * ddx + ddy * ddy + 0.01;
                f = k * k / d2 if d2 < far else 0.0;
                dx[i] += ddx * f;
                dy[i] += ddy * f;
                dx[j] -= ddx * f;
                dy[j] -= ddy * f;
            }
        }
        for p in pairs {
            a = p[0];
            b = p[1];
            ddx = xs[a] - xs[b];
            ddy = ys[a] - ys[b];
            d = math.sqrt(ddx * ddx + ddy * ddy) + 0.01;
            f = d / k;
            dx[a] -= ddx * f;
            dy[a] -= ddy * f;
            dx[b] += ddx * f;
            dy[b] += ddy * f;
        }
        for i in range(n) {
            dx[i] -= xs[i] * 0.05;
            dy[i] -= ys[i] * 0.05;
            m = math.sqrt(dx[i] * dx[i] + dy[i] * dy[i]) + 0.01;
            lim = min(m, temp);
            xs[i] += dx[i] / m * lim;
            ys[i] += dy[i] / m * lim;
        }
        temp = max(1.5, temp * 0.985);
    }
    for c in concepts {
        i = index[c.id];
        pos[c.id] = [xs[i], ys[i]];
    }
    return pos;
}

impl fit_view(pos: dict[str, list[float]]) -> list[float] {
    if not pos {
        return [-400.0, -300.0, 800.0, 600.0];
    }
    min_x = 1000000.0;
    min_y = 1000000.0;
    max_x = -1000000.0;
    max_y = -1000000.0;
    for p in pos.values() {
        min_x = min(min_x, p[0]);
        min_y = min(min_y, p[1]);
        max_x = max(max_x, p[0]);
        max_y = max(max_y, p[1]);
    }
    pad = 90.0;
    w = max(max_x - min_x + pad * 2.0, 420.0);
    h = max(max_y - min_y + pad * 2.0, 320.0);
    cx = (min_x + max_x) / 2.0;
    cy = (min_y + max_y) / 2.0;
    return [cx - w / 2.0, cy - h / 2.0, w, h];
}

impl edge_line(a: list[float], b: list[float], ra: float, rb: float) -> list[float] {
    ddx = b[0] - a[0];
    ddy = b[1] - a[1];
    d = math.sqrt(ddx * ddx + ddy * ddy) + 0.001;
    ux = ddx / d;
    uy = ddy / d;
    return [a[0] + ux * ra, a[1] + uy * ra, b[0] - ux * (rb + 4.0), b[1] - uy * (rb + 4.0)];
}

impl MapTab(courseId: str, onChanged: any) -> JsxElement {
    has concepts: list[ConceptInfo] = [];
    has links: list[LinkInfo] = [];
    has pos: dict[str, list[float]] = {};
    has view: list[float] = [-400.0, -300.0, 800.0, 600.0];
    has loaded: bool = False;
    has error: str = "";
    has selected: str = "";
    has detail: ConceptDetail | None = None;
    has detail_busy: bool = False;
    has detail_error: str = "";
    has query: str = "";
    has panel: str = "";
    has suggesting: bool = False;
    has suggestions: list[LinkSuggestion] = [];
    has suggest_error: str = "";
    has suggest_done: bool = False;
    has accepting: str = "";
    has drag: Ref[Drag] = Ref(Drag(mode="none"));
    has dragging: bool = False;
    has canvas: Ref[any] = Ref(None);

    async def load {
        try {
            found: ConceptMap = await concept_map(courseId);
            placed = layout(found.concepts, found.links);
            concepts = found.concepts;
            links = found.links;
            pos = placed;
            view = fit_view(placed);
            error = "";
        } except RemoteError as err {
            error = error_text(err);
        }
        loaded = True;
    }

    async can with [courseId] entry {
        loaded = False;
        selected = "";
        detail = None;
        panel = "";
        suggestions = [];
        suggest_done = False;
        await load();
    }

    async def show(cid: str) {
        selected = cid;
        panel = "concept";
        detail_busy = True;
        detail_error = "";
        try {
            got: ConceptDetail = await concept_detail(cid);
            detail = got;
        } except RemoteError as err {
            detail_error = error_text(err);
        }
        detail_busy = False;
    }

    def center_on(cid: str) {
        p = pos.get(cid);
        if p is not None {
            view = [p[0] - view[2] / 2.0, p[1] - view[3] / 2.0, view[2], view[3]];
        }
    }

    async def jump(cid: str) {
        center_on(cid);
        await show(cid);
    }

    async def ask_suggestions {
        panel = "suggest";
        selected = "";
        suggesting = True;
        suggest_error = "";
        suggestions = [];
        try {
            got: SuggestResult = await suggest_missing_links(courseId);
            if got.error != "" {
                suggest_error = got.error;
            } else {
                suggestions = got.suggestions;
                suggest_done = True;
            }
        } except RemoteError as err {
            suggest_error = error_text(err);
        }
        suggesting = False;
    }

    async def accept(s: LinkSuggestion) {
        accepting = s.source_id + s.target_id;
        try {
            made: LinkInfo = await accept_link(s.source_id, s.target_id, s.kind);
            links = links + [made];
            suggestions = [
                x
                for x in suggestions
                if not (x.source_id == s.source_id and x.target_id == s.target_id)
            ];
        } except RemoteError as err {
            suggest_error = error_text(err);
        }
        accepting = "";
    }

    async def accept_all {
        made_all: list[LinkInfo] = [];
        for s in suggestions {
            try {
                made: LinkInfo = await accept_link(s.source_id, s.target_id, s.kind);
                made_all.append(made);
            } except RemoteError as err {
                suggest_error = error_text(err);
            }
        }
        links = links + made_all;
        suggestions = [];
    }

    def to_svg(e: any) -> list[float] {
        box: any = canvas.current.getBoundingClientRect();
        sx = view[2] / max(1.0, float(box.width));
        sy = view[3] / max(1.0, float(box.height));
        scale = max(sx, sy);
        ox = view[0] + view[2] / 2.0 - box.width * scale / 2.0;
        oy = view[1] + view[3] / 2.0 - box.height * scale / 2.0;
        return [ox + (e.clientX - box.left) * scale, oy + (e.clientY - box.top) * scale, scale];
    }

    def down(e: any, cid: str) {
        e.stopPropagation();
        p = to_svg(e);
        if cid != "" {
            at = pos.get(cid) or [0.0, 0.0];
            drag.current = Drag(mode="node", id=cid, sx=p[0], sy=p[1], ox=at[0], oy=at[1]);
        } else {
            drag.current = Drag(mode="pan", sx=e.clientX, sy=e.clientY, ox=view[0], oy=view[1]);
        }
        dragging = True;
        canvas.current.setPointerCapture(e.pointerId);
    }

    def move(e: any) {
        d = drag.current;
        if d is None or d.mode == "none" {
            return;
        }
        if d.mode == "node" {
            p = to_svg(e);
            if abs(p[0] - d.sx) + abs(p[1] - d.sy) > 3.0 * p[2] {
                d.moved = True;
            }
            if d.moved {
                changed = dict(pos);
                changed[d.id] = [d.ox + p[0] - d.sx, d.oy + p[1] - d.sy];
                pos = changed;
            }
        } else {
            p = to_svg(e);
            ddx = e.clientX - d.sx;
            ddy = e.clientY - d.sy;
            if abs(ddx) + abs(ddy) > 3.0 {
                d.moved = True;
            }
            view = [d.ox - ddx * p[2], d.oy - ddy * p[2], view[2], view[3]];
        }
    }

    def up(e: any) {
        d = drag.current;
        dragging = False;
        if d is not None and not d.moved {
            if d.mode == "node" {
                asyncio.create_task(show(d.id));
            } elif d.mode == "pan" {
                selected = "";
                if panel == "concept" {
                    panel = "";
                }
            }
        }
        drag.current = Drag(mode="none");
    }

    def zoom(factor: float) {
        cx = view[0] + view[2] / 2.0;
        cy = view[1] + view[3] / 2.0;
        w = min(max(view[2] * factor, 160.0), 12000.0);
        h = view[3] * w / view[2];
        view = [cx - w / 2.0, cy - h / 2.0, w, h];
    }

    def wheel(e: any) {
        p = to_svg(e);
        factor = 1.12 if e.deltaY > 0 else 1.0 / 1.12;
        w = min(max(view[2] * factor, 160.0), 12000.0);
        f = w / view[2];
        view = [p[0] - (p[0] - view[0]) * f, p[1] - (p[1] - view[1]) * f, w, view[3] * f];
    }

    def search_enter(e: any) {
        if e.key == "Enter" {
            q = query.strip().lower();
            for c in concepts {
                if q != "" and q in c.name.lower() {
                    asyncio.create_task(jump(c.id));
                    return;
                }
            }
        }
    }

    if not loaded {
        return <div className="map-wrap">
            <Spinner label="Loading your concept map…" center={True} />
        </div>;
    }
    if error != "" {
        return <div className="content">
            <ErrorBox message={error} onRetry={load} title="Could not load the concept map" />
        </div>;
    }
    if not concepts {
        return <div className="content">
            <Empty
                icon="🕸️"
                title="Your concept map is empty"
                text="Upload your first notes in the Notes tab. StudyGraph pulls out the key concepts and links them here."
            />
        </div>;
    }

    near: set[str] = set();
    for l in links {
        if l.source == selected {
            near.add(l.target);
        }
        if l.target == selected {
            near.add(l.source);
        }
    }
    q = query.strip().lower();
    by_id: dict[str, ConceptInfo] = {c.id: c for c in concepts};

    edges = [];
    for (i, l) in enumerate(links) {
        a = pos.get(l.source);
        b = pos.get(l.target);
        ca = by_id.get(l.source);
        cb = by_id.get(l.target);
        if a is not None and b is not None and ca is not None and cb is not None {
            seg = edge_line(a, b, radius_of(ca), radius_of(cb));
            hot = selected != "" and (l.source == selected or l.target == selected);
            dim = selected != "" and not hot;
            edges.append(
                <line
                    key={"e" + str(i)}
                    className={"map-edge " + l.kind + (" hot" if hot else "") + (" dim" if dim else "")}
                    x1={seg[0]}
                    y1={seg[1]}
                    x2={seg[2]}
                    y2={seg[3]}
                    markerEnd={"url(#arrow-hot)" if hot and l.kind != "related_to" else ("url(#arrow)" if l.kind != "related_to" else None)}
                ><title>{ca.name + " — " + kind_short(l.kind) + " — " + cb.name}</title></line>,
            );
        }
    }

    nodes = [];
    for c in concepts {
        p = pos.get(c.id);
        if p is None {
            continue;
        }
        r = radius_of(c);
        matched = q != "" and q in c.name.lower();
        dim = (selected != "" and c.id != selected and c.id not in near)
            or (q != "" and not matched);
        nodes.append(
            <g
                key={c.id}
                className={"map-node" + (" dim" if dim else "")}
                transform={"translate(" + str(p[0]) + "," + str(p[1]) + ")"}
                onPointerDown={lambda (e: any) { down(e, c.id); }}
            >
                {<circle className="ring" r={r + 6.0} /> if c.id == selected or matched else None}
                <circle
                    r={r}
                    style={{"fill": level_color(c.level), "stroke": "var(--panel)", "strokeWidth": "3"}}
                />
                <text y={r + 15.0} textAnchor="middle">{c.name}</text>
                <title>{c.name + " · mastery " + pct(c.mastery)}</title>
            </g>,
        );
    }

    side: JsxElement | None = None;
    if panel == "concept" {
        body: JsxElement = <Spinner label="Loading concept…" />;
        if detail_error != "" {
            body = <ErrorBox
                message={detail_error}
                onRetry={lambda { show(selected) }}
                title="Could not load the concept"
            />;
        } elif detail is not None and not detail_busy {
            d: ConceptDetail = detail;
            body = <div>
                <div className="row" style={{"marginBottom": "6px"}}>
                    <LevelBadge level={d.info.level} />
                    <span className="badge">{d.info.difficulty}</span>
                    <span className="spacer" />
                    <button
                        className="btn ghost icon"
                        title="Close"
                        onClick={lambda {
                            panel = "";
                            selected = "";
                        }}
                    >✕</button>
                </div>
                <h2>{d.info.name}</h2>
                <p style={{"margin": "6px 0 12px"}}>
                    {d.info.definition or "No definition was found in the notes."}
                </p>
                <div className="row small">
                    <span className="muted">Mastery</span>
                    <span className="spacer" />
                    <strong>{pct(d.info.mastery)}</strong>
                </div>
                <div style={{"margin": "6px 0"}}><MasteryBar value={d.info.mastery} /></div>
                <div className="muted tiny">
                    {(
                        "Not quizzed yet"
                            if d.info.reviews == 0
                            else "Reviewed "
                                + str(d.info.reviews)
                                + " times · "
                                + due_text(d.info.due)
                    )}
                </div>
                <h4>{"Linked concepts (" + str(len(d.linked)) + ")"}</h4>
                {<div className="rel-list">
                    {[
                        <button
                            key={x.id + x.kind + str(x.outgoing)}
                            className="rel"
                            onClick={lambda { jump(x.id) }}
                        >
                            <span className={"dot " + x.level} />
                            <span className="kind">{kind_text(x.kind, x.outgoing)}</span>
                            <strong>{x.name}</strong>
                        </button>
                        for x in d.linked
                    ]}
                </div>
                    if d.linked
                    else <div className="muted small">No links yet. Try “Suggest links”.</div>}
                <h4>{"Source notes (" + str(len(d.sources)) + ")"}</h4>
                <div className="chips">
                    {[<span key={s.id} className="chip">📄 {s.title}</span> for s in d.sources]}
                </div>
            </div>;
        }
        side = <aside className="side-panel">{body}</aside>;
    } elif panel == "suggest" {
        sbody: JsxElement = <Spinner label="Asking the AI for missing links…" />;
        if suggest_error != "" {
            sbody = <ErrorBox
                message={suggest_error}
                onRetry={ask_suggestions}
                title="Could not suggest links"
            />;
        } elif not suggesting and not suggestions {
            sbody = <div className="muted small">
                {"No more missing links to suggest. Your map looks well connected!"
                    if suggest_done
                    else ""}
            </div>;
        } elif not suggesting {
            sbody = <div className="stack">
                <div className="row">
                    <span className="muted small">{str(len(suggestions)) + " suggestions"}</span>
                    <span className="spacer" />
                    <button className="btn sm primary" onClick={accept_all}>Add all</button>
                </div>
                {[
                    <div key={s.source_id + s.target_id} className="suggestion">
                        <div><strong>{s.source}</strong> <span className="muted">
                                {kind_short(s.kind)}
                            </span> <strong>{s.target}</strong></div>
                        <div className="muted">{s.reason}</div>
                        <div className="row">
                            <button
                                className="btn sm primary"
                                disabled={accepting != ""}
                                onClick={lambda { accept(s) }}
                            >
                                {"Adding…"
                                    if accepting == s.source_id + s.target_id
                                    else "Add link"}
                            </button>
                            <button
                                className="btn sm ghost"
                                onClick={lambda { suggestions = [x for x in suggestions if x != s]; }}
                            >Dismiss</button>
                        </div>
                    </div>
                    for s in suggestions
                ]}
            </div>;
        }
        side = <aside className="side-panel">
            <div className="row" style={{"marginBottom": "10px"}}>
                <h2 style={{"margin": "0"}}>✨ Suggested links</h2>
                <span className="spacer" />
                <button
                    className="btn ghost icon"
                    title="Close"
                    onClick={lambda { panel = ""; }}
                >✕</button>
            </div>
            {sbody}
        </aside>;
    }

    vb = " ".join([str(v) for v in view]);
    return <div className="map-wrap">
        <div className="map-canvas">
            <svg
                ref={canvas}
                viewBox={vb}
                className={"dragging" if dragging else ""}
                onPointerDown={lambda (e: any) { down(e, ""); }}
                onPointerMove={move}
                onPointerUp={up}
                onPointerCancel={up}
                onWheel={wheel}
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
                    ><path d="M0,0 L10,5 L0,10 z" style={{"fill": "var(--edge)"}} /></marker>
                    <marker
                        id="arrow-hot"
                        viewBox="0 0 10 10"
                        refX="9"
                        refY="5"
                        markerWidth="7"
                        markerHeight="7"
                        orient="auto-start-reverse"
                    ><path d="M0,0 L10,5 L0,10 z" style={{"fill": "var(--accent)"}} /></marker>
                </defs>
                {edges}
                {nodes}
            </svg>
            <div className="map-tools">
                <input
                    className="input map-search"
                    placeholder="🔍 Find a concept…"
                    value={query}
                    onInput={lambda (e: any) { query = e.target.value; }}
                    onKeyDown={search_enter}
                />
                <span className="spacer" />
                <button
                    className="btn primary"
                    style={{"boxShadow": "var(--shadow)"}}
                    onClick={ask_suggestions}
                    disabled={suggesting}
                >{"✨ Thinking…" if suggesting else "✨ Suggest links"}</button>
            </div>
            <div className="legend">
                <div className="row"><span className="dot weak" />Weak<span
                        className="dot learning"
                        style={{"marginLeft": "8px"}}
                    />Learning<span
                        className="dot strong"
                        style={{"marginLeft": "8px"}}
                    />Strong</div>
                <div className="row"><svg viewBox="0 0 34 10">
                        <line x1="0" y1="5" x2="34" y2="5" className="map-edge" />
                    </svg>prerequisite of</div>
                <div className="row"><svg viewBox="0 0 34 10">
                        <line x1="0" y1="5" x2="34" y2="5" className="map-edge part_of" />
                    </svg>part of</div>
                <div className="row"><svg viewBox="0 0 34 10">
                        <line x1="0" y1="5" x2="34" y2="5" className="map-edge related_to" />
                    </svg>related to</div>
                <div className="tiny">
                    {str(len(concepts)) + " concepts · " + str(len(links)) + " links"}
                </div>
            </div>
            <div className="zoom">
                <button
                    className="btn icon"
                    title="Zoom in"
                    onClick={lambda { zoom(1.0 / 1.25); }}
                >＋</button>
                <button
                    className="btn icon"
                    title="Zoom out"
                    onClick={lambda { zoom(1.25); }}
                >－</button>
                <button
                    className="btn icon"
                    title="Fit to screen"
                    onClick={lambda { view = fit_view(pos); }}
                >⤢</button>
            </div>
        </div>
        {side}
    </div>;
}
