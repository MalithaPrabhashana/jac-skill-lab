impl layout_graph(
    nodes: list[MapNode], links: list[MapLink], w: float, h: float
) -> dict[str, list[float]] {
    n = len(nodes);
    placed: dict[str, list[float]] = {};
    if n == 0 {
        return placed;
    }
    index: dict[str, int] = {};
    xs: list[float] = [];
    ys: list[float] = [];
    for (i, nd) in enumerate(nodes) {
        index[nd.id] = i;
        angle = i * 2.399963;
        r = 38.0 * math.sqrt(i + 1.0);
        xs.append(w / 2.0 + r * math.cos(angle));
        ys.append(h / 2.0 + r * math.sin(angle));
    }
    pairs: list[list[int]] = [];
    for l in links {
        if l.source in index and l.target in index {
            pairs.append([index[l.source], index[l.target]]);
        }
    }
    spread = math.sqrt(w * h / n) * 0.78;
    rounds = 320 if n < 60 else (200 if n < 150 else 110);
    temp = w / 9.0;
    for it in range(rounds) {
        fx = [0.0 for _ in range(n)];
        fy = [0.0 for _ in range(n)];
        for i in range(n) {
            for j in range(i + 1, n) {
                ddx = xs[i] - xs[j];
                ddy = ys[i] - ys[j];
                d2 = ddx * ddx + ddy * ddy + 0.01;
                f = spread * spread / d2;
                fx[i] += ddx * f;
                fy[i] += ddy * f;
                fx[j] -= ddx * f;
                fy[j] -= ddy * f;
            }
        }
        for p in pairs {
            a = p[0];
            b = p[1];
            ddx = xs[a] - xs[b];
            ddy = ys[a] - ys[b];
            d = math.sqrt(ddx * ddx + ddy * ddy) + 0.01;
            f = d / spread;
            fx[a] -= ddx * f;
            fy[a] -= ddy * f;
            fx[b] += ddx * f;
            fy[b] += ddy * f;
        }
        for i in range(n) {
            fx[i] += (w / 2.0 - xs[i]) * 0.5;
            fy[i] += (h / 2.0 - ys[i]) * 0.85;
            size = math.sqrt(fx[i] * fx[i] + fy[i] * fy[i]) + 0.01;
            step = min(size, temp);
            xs[i] += fx[i] / size * step;
            ys[i] += fy[i] / size * step;
        }
        temp = max(temp * 0.975, 0.6);
    }
    for sweep in range(120) {
        moved = False;
        for i in range(n) {
            for j in range(i + 1, n) {
                ddx = xs[j] - xs[i];
                ddy = ys[j] - ys[i];
                if abs(ddx) < 170.0 and abs(ddy) < 50.0 {
                    moved = True;
                    push = (50.0 - abs(ddy)) / 2.0 + 0.5;
                    side = 1.0 if ddy >= 0.0 else -1.0;
                    ys[i] -= push * side;
                    ys[j] += push * side;
                    nudge = (170.0 - abs(ddx)) / 8.0;
                    xside = 1.0 if ddx >= 0.0 else -1.0;
                    xs[i] -= nudge * xside;
                    xs[j] += nudge * xside;
                }
            }
        }
        if not moved {
            break;
        }
    }
    for (i, nd) in enumerate(nodes) {
        placed[nd.id] = [xs[i], ys[i]];
    }
    return placed;
}

impl radius_of(nd: MapNode) -> float {
    return 11.0 + min(nd.degree, 8) * 1.6;
}

impl short_label(name: str) -> str {
    return name if len(name) <= 24 else name[:22] + "…";
}

impl ConceptMapTab(courseId: str) -> JsxElement {
    has data: MapData | None = None;
    has loading: bool = True;
    has error: str = "";
    has selected: str = "";
    has detail: ConceptDetail | None = None;
    has detailError: str = "";
    has suggestions: list[LinkSuggestion] = [];
    has suggesting: bool = False;
    has suggestError: str = "";
    has suggestShown: bool = False;
    has suggestNote: str = "";
    has adding: str = "";
    has query: str = "";
    has tick: int = 0;
    has positions: Ref[any] = Ref(None);
    has view: Ref[any] = Ref(None);
    has counter: Ref[int] = Ref(0);
    has gesture: Ref[any] = Ref(None);
    has svgBox: Ref[any] = Ref(None);
    has wheelFn: Ref[any] = Ref(None);

    def redraw {
        counter.current = (counter.current or 0) + 1;
        tick = counter.current;
    }

    def fit {
        placed: any = positions.current;
        if placed is None or len(placed) == 0 {
            view.current = [0.0, 0.0, 1.0];
            return;
        }
        minx = 1000000.0;
        miny = 1000000.0;
        maxx = -1000000.0;
        maxy = -1000000.0;
        for key in placed {
            pt = placed[key];
            minx = min(minx, pt[0]);
            miny = min(miny, pt[1]);
            maxx = max(maxx, pt[0]);
            maxy = max(maxy, pt[1]);
        }
        bw = maxx - minx + 160.0;
        bh = maxy - miny + 110.0;
        scale = min(VIEW_W / bw, VIEW_H / bh, 1.6);
        cx = (minx + maxx) / 2.0;
        cy = (miny + maxy) / 2.0;
        view.current = [VIEW_W / 2.0 - cx * scale, VIEW_H / 2.0 - cy * scale, scale];
    }

    async def load {
        error = "";
        try {
            found: MapData = await concept_map(courseId);
            positions.current = layout_graph(found.concepts, found.links, VIEW_W, VIEW_H);
            fit();
            data = found;
        } except RemoteError as e {
            error = error_text(e);
        }
        loading = False;
        redraw();
    }

    async can with [courseId] entry {
        loading = True;
        data = None;
        selected = "";
        detail = None;
        suggestions = [];
        suggestShown = False;
        await load();
    }

    async def load_detail(cid: str) {
        detailError = "";
        try {
            found: ConceptDetail = await concept_detail(courseId, cid);
            if found.id == cid {
                detail = found;
            }
        } except RemoteError as e {
            detailError = error_text(e);
        }
    }

    async def retry_detail {
        await load_detail(selected);
    }

    async can with [selected] entry {
        detail = None;
        if selected != "" {
            await load_detail(selected);
        }
    }

    def zoom_by(factor: float, px: float, py: float) {
        v: any = view.current;
        if v is None {
            return;
        }
        k2 = max(0.25, min(4.0, v[2] * factor));
        real = k2 / v[2];
        view.current = [px - (px - v[0]) * real, py - (py - v[1]) * real, k2];
        redraw();
    }

    def to_view(e: any) -> list[float] {
        el: any = svgBox.current;
        rect: any = el.getBoundingClientRect();
        s = min(rect.width / VIEW_W, rect.height / VIEW_H);
        ox = (rect.width - VIEW_W * s) / 2.0;
        oy = (rect.height - VIEW_H * s) / 2.0;
        return [(e.clientX - rect.left - ox) / s, (e.clientY - rect.top - oy) / s];
    }

    can with entry {
        wheelFn.current = lambda (e: any) {
            e.preventDefault();
            p = to_view(e);
            zoom_by(0.9 if e.deltaY > 0 else 1.1, p[0], p[1]);
        };
    }

    can with [loading] entry {
        el: any = svgBox.current;
        if el is not None {
            el.addEventListener("wheel", wheelFn.current, {"passive": False});
        }
    }

    can with [loading] exit {
        el: any = svgBox.current;
        if el is not None {
            el.removeEventListener("wheel", wheelFn.current);
        }
    }

    def down(e: any, nid: str) {
        p = to_view(e);
        v: any = view.current;
        start: any = None;
        if nid != "" {
            e.stopPropagation();
            placed: any = positions.current;
            start = placed[nid];
        }
        gesture.current = {
            "id": nid,
            "sx": p[0],
            "sy": p[1],
            "vx": v[0],
            "vy": v[1],
            "nx": start[0] if start is not None else 0.0,
            "ny": start[1] if start is not None else 0.0,
            "moved": False,
        };
        el: any = svgBox.current;
        el.setPointerCapture(e.pointerId);
    }

    def move(e: any) {
        g: any = gesture.current;
        if g is None {
            return;
        }
        p = to_view(e);
        ddx = p[0] - g["sx"];
        ddy = p[1] - g["sy"];
        if abs(ddx) + abs(ddy) > 4.0 {
            g["moved"] = True;
        }
        if not g["moved"] {
            return;
        }
        v: any = view.current;
        if g["id"] != "" {
            placed: any = positions.current;
            placed[g["id"]] = [g["nx"] + ddx / v[2], g["ny"] + ddy / v[2]];
        } else {
            view.current = [g["vx"] + ddx, g["vy"] + ddy, v[2]];
        }
        redraw();
    }

    def up(e: any) {
        g: any = gesture.current;
        gesture.current = None;
        if g is None {
            return;
        }
        if not g["moved"] {
            picked = str(g["id"]);
            selected = "" if picked == selected else picked;
        }
    }

    def find(e: any) {
        e.preventDefault();
        q = query.strip().lower();
        d: MapData | None = data;
        if q == "" or d is None {
            return;
        }
        for nd in d.concepts {
            if q in nd.name.lower() {
                selected = nd.id;
                return;
            }
        }
    }

    async def suggest {
        suggesting = True;
        suggestShown = True;
        suggestError = "";
        suggestNote = "";
        suggestions = [];
        try {
            found: list[LinkSuggestion] = await suggest_missing_links(courseId);
            suggestions = found;
            if len(found) == 0 {
                suggestNote = "No missing links found: your map already connects these concepts "
                    "well.";
            }
        } except RemoteError as e {
            suggestError = error_text(e);
        }
        suggesting = False;
    }

    async def accept(s: LinkSuggestion) {
        adding = s.source_id + s.target_id;
        try {
            made: MapLink = await add_link(courseId, s.source_id, s.target_id, s.kind);
            d: MapData | None = data;
            if d is not None {
                data = MapData(concepts=d.concepts, links=d.links + [made]);
            }
            suggestions = [x for x in suggestions if x.source_id + x.target_id != adding];
            if selected != "" {
                await load_detail(selected);
            }
        } except RemoteError as e {
            suggestError = error_text(e);
        }
        adding = "";
    }

    async def accept_all {
        for s in suggestions {
            await accept(s);
        }
    }

    if loading {
        return <Spinner label="Building your concept map" />;
    }
    if error != "" {
        return <ErrorBox message={error} onRetry={load} />;
    }
    shown: MapData | None = data;
    if shown is None or len(shown.concepts) == 0 {
        return <EmptyState
            icon="🕸"
            title="No concepts yet"
            text="Upload your first notes to get started: StudyGraph pulls out the key concepts and links them into a map here."
        >
            <Link className="btn btn-primary" to={f"/course/{courseId}/notes"}>Upload notes</Link>
        </EmptyState>;
    }
    g: MapData = shown;
    placed: any = positions.current;
    v: any = view.current;
    names: dict[str, str] = {nd.id: nd.name for nd in g.concepts};
    near: list[str] = [];
    if selected != "" {
        near = [selected];
        for l in g.links {
            if l.source == selected {
                near.append(l.target);
            } elif l.target == selected {
                near.append(l.source);
            }
        }
    }
    edges: list[JsxElement] = [];
    for (i, l) in enumerate(g.links) {
        if l.source in placed and l.target in placed {
            a = placed[l.source];
            b = placed[l.target];
            ddx = b[0] - a[0];
            ddy = b[1] - a[1];
            d = math.sqrt(ddx * ddx + ddy * ddy) + 0.01;
            cut = 20.0;
            kind_class = "prerequisite"
                if l.kind == "prerequisite of"
                else ("part" if l.kind == "part of" else "related");
            hot = selected != "" and (l.source == selected or l.target == selected);
            dim = selected != "" and not hot;
            edges.append(
                <line
                    key={f"e{i}"}
                    className={"map-edge " + kind_class + (" hot" if hot else "") + (" dim" if dim else "")}
                    x1={a[0]}
                    y1={a[1]}
                    x2={b[0] - ddx / d * cut}
                    y2={b[1] - ddy / d * cut}
                    strokeDasharray={"5 4" if l.kind == "related to" else None}
                    markerEnd={None if l.kind == "related to" else ("url(#arrow-" + kind_class + ")")}
                >
                    <title>
                        {names.get(l.source, "") + " " + l.kind + " " + names.get(l.target, "")}
                    </title>
                </line>,
            );
        }
    }
    circles: list[JsxElement] = [];
    label_px = max(12.0, min(30.0, 18.0 / v[2]));
    for nd in g.concepts {
        if nd.id in placed {
            pt = placed[nd.id];
            rad = radius_of(nd);
            isSel = nd.id == selected;
            dim = selected != "" and nd.id not in near;
            circles.append(
                <g
                    key={nd.id}
                    className={"map-node" + (" selected" if isSel else "") + (" dim" if dim else "")}
                    transform={f"translate({pt[0]},{pt[1]})"}
                    onPointerDown={lambda (e: any) { down(e, nd.id); }}
                >
                    <circle
                        r={rad}
                        fill={mastery_color(nd.mastery)}
                        stroke="var(--surface)"
                        strokeWidth={2}
                    />
                    <text
                        y={rad + label_px}
                        textAnchor="middle"
                        style={{"fontSize": f"{label_px}px"}}
                    >{short_label(nd.name)}</text>
                    <title>{nd.name + " · mastery " + pct(nd.mastery)}</title>
                </g>,
            );
        }
    }
    det: ConceptDetail | None = detail;
    panel = <div className="side-panel">
        <h3>Concepts</h3>
        <p
            className="muted"
        >Click a concept to see its definition, links, source notes and mastery. Drag to move, scroll or use + and − to zoom.</p>
        <ul className="mini-list">
            {[
                <li key={nd.id}>
                    <button className="link-btn" onClick={lambda { selected = nd.id; }}>
                        <span
                            className="dot"
                            style={{"background": mastery_color(nd.mastery), "display": "inline-block", "marginRight": "6px"}}
                        />
                        {nd.name}
                    </button>
                </li>
                for nd in sorted(g.concepts, key=lambda (x: MapNode) -> float { x.mastery })[:12]
            ]}
        </ul>
    </div>;
    if selected != "" {
        if det is None {
            panel = <div className="side-panel">
                {<ErrorBox message={detailError} onRetry={retry_detail} />
                    if detailError != ""
                    else <Spinner label="Loading the concept" />}
            </div>;
        } else {
            dd: ConceptDetail = det;
            panel = <div className="side-panel">
                <div className="section-title">
                    <h3>{dd.name}</h3>
                    <button
                        className="icon-btn"
                        aria-label="Close"
                        onClick={lambda { selected = ""; }}
                    >✕</button>
                </div>
                <div className="row-gap">
                    <span
                        className={"chip " + ("chip-bad" if dd.mastery < 0.4 else ("chip-warn" if dd.mastery < 0.75 else "chip-ok"))}
                    >Mastery {pct(dd.mastery)}</span>
                    <span className="chip">{dd.difficulty}</span>
                    <span className="chip">
                        {f"{dd.reviews} reviews" if dd.reviews > 0 else "Not quizzed yet"}
                    </span>
                </div>
                <div className="meter" style={{"marginTop": "0.6rem"}}>
                    <span
                        style={{"width": pct(dd.mastery), "background": mastery_color(dd.mastery)}}
                    />
                </div>
                <h4>Definition</h4>
                <p>{dd.definition}</p>
                <h4>Linked concepts</h4>
                {<p className="muted">No links yet. Try “Suggest missing links”.</p>
                    if len(dd.links) == 0
                    else None}
                <ul className="mini-list">
                    {[
                        <li key={r.id + str(r.outgoing)}>
                            <span className="rel-kind">
                                {("→ " + r.kind) if r.outgoing else ("← " + r.kind)}
                            </span>
                            {" "}
                            <button className="link-btn" onClick={lambda { selected = r.id; }}>
                                <span
                                    className="dot"
                                    style={{"background": mastery_color(r.mastery), "display": "inline-block", "marginRight": "6px"}}
                                />
                                {r.name}
                            </button>
                        </li>
                        for r in dd.links
                    ]}
                </ul>
                <h4>From notes</h4>
                <ul className="mini-list">
                    {[<li key={s.id}>📄 {s.title}</li> for s in dd.sources]}
                </ul>
                <h4>Next review</h4>
                <p className="muted">
                    {(
                        "Due now"
                            if dd.next_review == ""
                            else new(Date, dd.next_review).toLocaleDateString()
                    )
                        if dd.reviews > 0
                        else "Due now: take a quiz to start tracking it."}
                </p>
            </div>;
        }
    }
    suggestBlock: JsxElement | None = None;
    if suggestShown {
        suggestBlock = <div className="panel">
            <div className="section-title">
                <h3>Suggested links</h3>
                <div className="row-gap">
                    {<button
                        className="btn btn-primary btn-small"
                        disabled={adding != ""}
                        onClick={accept_all}
                    >Add all</button>
                        if len(suggestions) > 1
                        else None}
                    <button
                        className="btn btn-ghost btn-small"
                        onClick={lambda { suggestShown = False; }}
                    >Close</button>
                </div>
            </div>
            {<Spinner label="Asking the AI for missing links" /> if suggesting else None}
            {<ErrorBox message={suggestError} onRetry={suggest} /> if suggestError != "" else None}
            {<p className="muted">{suggestNote}</p> if suggestNote != "" else None}
            <ul className="suggest-list">
                {[
                    <li key={s.source_id + s.target_id}>
                        <div>
                            <div><b>{s.source}</b> <span className="rel-kind">{s.kind}</span> <b>
                                    {s.target}
                                </b></div>
                            <div className="suggest-why">{s.reason}</div>
                        </div>
                        <button
                            className="btn btn-small"
                            disabled={adding != ""}
                            onClick={lambda { accept(s) }}
                        >{"Adding..." if adding == s.source_id + s.target_id else "Add"}</button>
                    </li>
                    for s in suggestions
                ]}
            </ul>
        </div>;
    }
    return <div className="map-tab">
        <div className="map-toolbar">
            <div className="legend">
                <span><span
                        className="dot"
                        style={{"background": "#e5484d"}}
                    />Weak (&lt;40%)</span>
                <span><span className="dot" style={{"background": "#f5a524"}} />Learning</span>
                <span><span className="dot" style={{"background": "#30a46c"}} />Strong (75%+)</span>
                <span>→ prerequisite / part of</span>
                <span>┄ related</span>
            </div>
            <div className="row-gap">
                <form onSubmit={find} className="row-gap">
                    <input
                        value={query}
                        placeholder="Find a concept"
                        aria-label="Find a concept"
                        style={{"width": "170px"}}
                        onInput={lambda (e: any) { query = e.target.value; }}
                    />
                </form>
                <button
                    className="btn btn-primary btn-small"
                    disabled={suggesting}
                    onClick={suggest}
                >{"Thinking..." if suggesting else "✨ Suggest missing links"}</button>
            </div>
        </div>
        {suggestBlock}
        <div className="map-layout" style={{"marginTop": "0.8rem"}}>
            <div className="map-canvas">
                <svg
                    ref={svgBox}
                    viewBox={f"0 0 {VIEW_W} {VIEW_H}"}
                    preserveAspectRatio="xMidYMid meet"
                    onPointerDown={lambda (e: any) { down(e, ""); }}
                    onPointerMove={move}
                    onPointerUp={up}
                    onPointerCancel={up}
                    data-tick={tick}
                    role="img"
                    aria-label={f"Concept map of {len(g.concepts)} concepts"}
                >
                    <defs>
                        <marker
                            id="arrow-prerequisite"
                            viewBox="0 0 10 10"
                            refX="9"
                            refY="5"
                            markerWidth="7"
                            markerHeight="7"
                            orient="auto-start-reverse"
                        ><path d="M0,0 L10,5 L0,10 z" fill="#8e4ec6" /></marker>
                        <marker
                            id="arrow-part"
                            viewBox="0 0 10 10"
                            refX="9"
                            refY="5"
                            markerWidth="7"
                            markerHeight="7"
                            orient="auto-start-reverse"
                        ><path d="M0,0 L10,5 L0,10 z" fill="#0090ff" /></marker>
                    </defs>
                    <g transform={f"translate({v[0]},{v[1]}) scale({v[2]})"}>{edges}{circles}</g>
                </svg>
                <div className="map-zoom">
                    <button
                        className="icon-btn"
                        aria-label="Zoom in"
                        onClick={lambda { zoom_by(1.2, VIEW_W / 2.0, VIEW_H / 2.0); }}
                    >+</button>
                    <button
                        className="icon-btn"
                        aria-label="Zoom out"
                        onClick={lambda { zoom_by(0.83, VIEW_W / 2.0, VIEW_H / 2.0); }}
                    >−</button>
                    <button
                        className="icon-btn"
                        aria-label="Fit the map"
                        onClick={lambda {
                            fit();
                            redraw();
                        }}
                    >⤢</button>
                </div>
            </div>
            {panel}
        </div>
    </div>;
}
