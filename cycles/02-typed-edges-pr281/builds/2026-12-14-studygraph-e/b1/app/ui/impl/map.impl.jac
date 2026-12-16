impl kind_phrase(kind: str, outgoing: bool) -> str {
    if outgoing {
        return KIND_LABEL.get(kind, kind);
    }
    if kind == "prerequisite_of" {
        return "builds on";
    }
    if kind == "part_of" {
        return "contains";
    }
    return "related to";
}

impl force_layout(
    ids: list[str], pairs: list[list[int]], width: float, height: float
) -> dict[str, list[float]] {
    n = len(ids);
    out: dict[str, list[float]] = {};
    if n == 0 {
        return out;
    }
    xs: list[float] = [];
    ys: list[float] = [];
    cx = width / 2.0;
    cy = height / 2.0;
    for i in range(n) {
        angle = i * 2.39996;
        radius = 30.0 * math.sqrt(i + 1.0);
        xs.append(cx + radius * math.cos(angle));
        ys.append(cy + radius * math.sin(angle));
    }
    k = math.sqrt(width * height / (n + 1.0)) * 0.42;
    temp = width / 8.0;
    rounds = 260 if n < 90 else 140;
    for step in range(rounds) {
        dx: list[float] = [0.0] * n;
        dy: list[float] = [0.0] * n;
        for i in range(n) {
            for j in range(i + 1, n) {
                ddx = xs[i] - xs[j];
                ddy = ys[i] - ys[j];
                dist2 = ddx * ddx + ddy * ddy + 0.01;
                force = k * k / dist2;
                dx[i] += ddx * force;
                dy[i] += ddy * force;
                dx[j] -= ddx * force;
                dy[j] -= ddy * force;
            }
        }
        for p in pairs {
            a = p[0];
            b = p[1];
            ddx = xs[a] - xs[b];
            ddy = ys[a] - ys[b];
            dist = math.sqrt(ddx * ddx + ddy * ddy) + 0.01;
            force = dist / k;
            dx[a] -= ddx * force;
            dy[a] -= ddy * force;
            dx[b] += ddx * force;
            dy[b] += ddy * force;
        }
        for i in range(n) {
            dx[i] += (cx - xs[i]) * 0.07;
            dy[i] += (cy - ys[i]) * 0.22;
            length = math.sqrt(dx[i] * dx[i] + dy[i] * dy[i]) + 0.01;
            moved = min(length, temp);
            xs[i] += dx[i] / length * moved;
            ys[i] += dy[i] / length * moved;
        }
        temp = max(temp * 0.975, 1.5);
    }
    for i in range(n) {
        out[ids[i]] = [xs[i], ys[i]];
    }
    return out;
}

impl degree_of(data: MapData) -> dict[str, int] {
    deg: dict[str, int] = {};
    for l in data.links {
        deg[l.source] = deg.get(l.source, 0) + 1;
        deg[l.target] = deg.get(l.target, 0) + 1;
    }
    return deg;
}

impl neighbours_of(data: MapData, id: str) -> set[str] {
    near: set[str] = set();
    for l in data.links {
        if l.source == id {
            near.add(l.target);
        } elif l.target == id {
            near.add(l.source);
        }
    }
    return near;
}

impl Detail(
    courseId: str,
    conceptId: str,
    detail: ConceptDetail | None,
    loading: bool,
    problem: str,
    onPick: any,
    onRetry: any,
) -> JsxElement {
    if loading and detail is None {
        return <div className="card"><Spinner label="Loading concept..." /></div>;
    }
    if problem != "" {
        return <div className="card"><ErrorBox message={problem} onRetry={onRetry} /></div>;
    }
    if detail is None {
        return <div className="card detail">
            <h2>Explore your map</h2>
            <p
                className="muted"
            >Click a concept to see its definition, linked concepts, the notes it came from and how well you know it.</p>
            <p
                className="muted small"
            >Drag to pan, scroll or use the buttons to zoom, and drag a concept to move it.</p>
        </div>;
    }
    k = detail.concept;
    band = mastery_band(k.mastery, k.reviews);
    due_text = "Due for review now" if k.reviews == 0 or k.due == "" else f"Next review: {k.due}";
    return <div className="card detail">
        <div className="row wrap">
            <h2 style={{"flex": "1"}}>{k.name}</h2>
            <span className="badge">{k.difficulty}</span>
        </div>
        <p>{k.definition}</p>
        <div className="section">
            <h3>Mastery</h3>
            <div className="row">
                <div className="meter" style={{"flex": "1"}}>
                    <div
                        style={{"width": percent(k.mastery), "background": band_color(band)}}
                    ></div>
                </div>
                <strong>{percent(k.mastery)}</strong>
            </div>
            <p className="small muted" style={{"marginTop": "0.3rem"}}>{band_label(
                    band
                )} · {k.reviews} reviews · {due_text}</p>
        </div>
        <div className="section">
            <h3>Linked concepts ({len(detail.linked)})</h3>
            {<p className="small muted">No links yet. Try “Suggest links”.</p>
                if len(detail.linked) == 0
                else None}
            <div>
                {[
                    <button
                        key={f"{l.id}-{l.kind}-{l.outgoing}"}
                        className="chip"
                        onClick={lambda { onPick(l.id) }}
                    >
                        <span className="muted">{kind_phrase(l.kind, l.outgoing)}</span>
                        {l.name}
                    </button>
                    for l in detail.linked
                ]}
            </div>
        </div>
        <div className="section">
            <h3>Source notes</h3>
            {[
                <div key={s.id} style={{"marginBottom": "0.6rem"}}>
                    <Link to={f"/course/{courseId}/notes"}><strong>{s.title}</strong></Link>
                    {<p className="small muted" style={{"margin": "0.2rem 0 0"}}>“{s.excerpt}”</p>
                        if s.excerpt != ""
                        else None}
                </div>
                for s in detail.sources
            ]}
        </div>
    </div>;
}

impl draw_map(
    data: MapData, pos: dict[str, list[float]], zoom: float, selected: str, query: str, onDown: any
) -> list[JsxElement] {
    deg = degree_of(data);
    near = neighbours_of(data, selected) if selected != "" else set();
    q = query.strip().lower();
    matches = set([c.id for c in data.concepts if q != "" and q in c.name.lower()]);
    focus = selected != "" or len(matches) > 0;
    def lit(id: str) -> bool {
        if selected != "" {
            return id == selected or id in near;
        }
        if len(matches) > 0 {
            return id in matches;
        }
        return True;
    }
    def radius(id: str) -> float {
        return (7.0 + min(deg.get(id, 0) * 1.4, 9.0)) / zoom;
    }
    out: list[JsxElement] = [];
    for l in data.links {
        if l.source in pos and l.target in pos {
            a = pos[l.source];
            b = pos[l.target];
            ddx = b[0] - a[0];
            ddy = b[1] - a[1];
            dist = math.sqrt(ddx * ddx + ddy * ddy) + 0.01;
            r = radius(l.target) + 3.0 / zoom;
            ex = b[0] - ddx / dist * r;
            ey = b[1] - ddy / dist * r;
            hl = selected != "" and (l.source == selected or l.target == selected);
            out.append(
                <line
                    key={l.id}
                    className={f"map-link {l.kind}" + (" hl" if hl else "")}
                    x1={a[0]}
                    y1={a[1]}
                    x2={ex}
                    y2={ey}
                    vectorEffect="non-scaling-stroke"
                    markerEnd={"url(#arrow-hl)" if hl else "url(#arrow)"}
                    opacity={1.0 if not focus or hl or (selected == "" and l.source in matches) else 0.25}
                ><title>{KIND_LABEL.get(l.kind, l.kind)}</title></line>,
            );
        }
    }
    for c in data.concepts {
        if c.id in pos {
            xy = pos[c.id];
            band = mastery_band(c.mastery, c.reviews);
            show_label = len(data.concepts) <= 45
                or zoom > 0.9
                or (lit(c.id) and focus)
                or deg.get(c.id, 0) >= 4;
            cls = "map-node"
                + (" selected" if c.id == selected else "")
                + (" dim" if focus and not lit(c.id) else "");
            cid = c.id;
            out.append(
                <g
                    key={cid}
                    className={cls}
                    transform={f"translate({xy[0]},{xy[1]})"}
                    onPointerDown={lambda (e: any) { onDown(e, cid); }}
                >
                    <circle
                        r={radius(cid)}
                        fill={band_color(band)}
                        vectorEffect="non-scaling-stroke"
                    ><title>{c.name} · {band_label(band)} · {percent(c.mastery)}</title></circle>
                    {<text
                        y={radius(cid) + 13.0 / zoom}
                        textAnchor="middle"
                        style={{"fontSize": f"{12.0 / zoom}px", "strokeWidth": f"{4.0 / zoom}px"}}
                    >{c.name}</text>
                        if show_label
                        else None}
                </g>,
            );
        }
    }
    return out;
}

impl MapTab(courseId: str) -> JsxElement {
    has data: MapData | None = None;
    has loading: bool = True;
    has problem: str = "";
    has tries: int = 0;
    has pos: dict[str, list[float]] = {};
    has view: list[float] = [0.0, 0.0, 1.0];
    has selected: str = "";
    has detail: ConceptDetail | None = None;
    has detailLoading: bool = False;
    has detailProblem: str = "";
    has detailTries: int = 0;
    has query: str = "";
    has suggestions: list[LinkSuggestion] = [];
    has suggesting: bool = False;
    has suggestProblem: str = "";
    has suggestDone: bool = False;
    has panning: bool = False;
    has svgRef: Ref[any] = Ref(None);
    has drag: Ref[any] = Ref(None);
    has viewRef: Ref[list[float]] = Ref([0.0, 0.0, 1.0]);
    has posRef: Ref[dict[str, list[float]]] = Ref(None);
    has wheelFn: Ref[any] = Ref(None);

    def set_view(v: list[float]) {
        viewRef.current = v;
        view = v;
    }

    def set_pos(p: dict[str, list[float]]) {
        posRef.current = p;
        pos = p;
    }

    def fit(p: dict[str, list[float]]) {
        el = svgRef.current;
        if el is None or el is JsNull or len(p) == 0 {
            return;
        }
        w: float = el.clientWidth;
        h: float = el.clientHeight;
        xs = [v[0] for v in p.values()];
        ys = [v[1] for v in p.values()];
        bw = max(xs) - min(xs) + 160.0;
        bh = max(ys) - min(ys) + 120.0;
        scale = min(w / bw, h / bh, 1.6);
        mx = (max(xs) + min(xs)) / 2.0;
        my = (max(ys) + min(ys)) / 2.0;
        set_view([w / 2.0 - mx * scale, h / 2.0 - my * scale + 10.0, scale]);
    }

    async def load {
        try {
            got: MapData = await concept_map(courseId);
            index: dict[str, int] = {};
            ids: list[str] = [];
            for (i, c) in enumerate(got.concepts) {
                index[c.id] = i;
                ids.append(c.id);
            }
            pairs = [
                [index[l.source], index[l.target]]
                for l in got.links
                if l.source in index and l.target in index
            ];
            side = 150.0 * math.sqrt(len(ids) + 1.0);
            laid = force_layout(ids, pairs, side * 1.5, side);
            data = got;
            set_pos(laid);
            problem = "";
            setTimeout(lambda { fit(laid); }, 30);
        } except RemoteError as err {
            problem = error_text(err);
        }
        loading = False;
    }

    async can with [courseId, tries] entry {
        loading = True;
        await load();
    }

    async can with [selected, detailTries] entry {
        if selected == "" {
            detail = None;
            return;
        }
        detailLoading = True;
        detailProblem = "";
        try {
            got: ConceptDetail = await concept_detail(courseId, selected);
            detail = got;
        } except RemoteError as err {
            detailProblem = error_text(err);
        }
        detailLoading = False;
    }

    ready = data is not None and len(data.concepts) > 0;

    can with [ready] entry {
        el = svgRef.current;
        if not ready or el is None or el is JsNull {
            return;
        }
        def on_wheel(e: any) {
            e.preventDefault();
            v = viewRef.current;
            if v is None {
                return;
            }
            rect = el.getBoundingClientRect();
            px: float = e.clientX - rect.left;
            py: float = e.clientY - rect.top;
            factor = math.exp(-e.deltaY * 0.0015);
            nk = min(max(v[2] * factor, 0.15), 4.0);
            ratio = nk / v[2];
            set_view([px - (px - v[0]) * ratio, py - (py - v[1]) * ratio, nk]);
        }
        wheelFn.current = on_wheel;
        el.addEventListener("wheel", on_wheel, {"passive": False});
    }

    can with [ready] exit {
        el = svgRef.current;
        if el is not None and el is not JsNull and wheelFn.current is not None {
            el.removeEventListener("wheel", wheelFn.current);
        }
    }

    def zoom_by(factor: float) {
        el = svgRef.current;
        v = viewRef.current;
        if el is None or el is JsNull or v is None {
            return;
        }
        w: float = el.clientWidth;
        h: float = el.clientHeight;
        nk = min(max(v[2] * factor, 0.15), 4.0);
        ratio = nk / v[2];
        set_view([w / 2.0 - (w / 2.0 - v[0]) * ratio, h / 2.0 - (h / 2.0 - v[1]) * ratio, nk]);
    }

    def down_on_node(e: any, id: str) {
        e.stopPropagation();
        p = posRef.current;
        if p is None or id not in p {
            return;
        }
        drag.current = {
            "mode": "node",
            "id": id,
            "sx": e.clientX,
            "sy": e.clientY,
            "ox": p[id][0],
            "oy": p[id][1],
            "moved": False,
        };
        svgRef.current.setPointerCapture(e.pointerId);
    }

    def down_on_canvas(e: any) {
        v = viewRef.current;
        if v is None {
            return;
        }
        drag.current = {
            "mode": "pan",
            "id": "",
            "sx": e.clientX,
            "sy": e.clientY,
            "ox": v[0],
            "oy": v[1],
            "moved": False,
        };
        panning = True;
        svgRef.current.setPointerCapture(e.pointerId);
    }

    def move(e: any) {
        d = drag.current;
        if d is None or d is JsNull {
            return;
        }
        ddx: float = e.clientX - d["sx"];
        ddy: float = e.clientY - d["sy"];
        if abs(ddx) + abs(ddy) > 3.0 {
            d["moved"] = True;
        }
        v = viewRef.current;
        if v is None {
            return;
        }
        if d["mode"] == "pan" {
            set_view([d["ox"] + ddx, d["oy"] + ddy, v[2]]);
        } elif d["moved"] {
            cur = posRef.current;
            if cur is None {
                return;
            }
            nxt: dict[str, list[float]] = {};
            for (key, val) in cur.items() {
                nxt[key] = val;
            }
            nxt[d["id"]] = [d["ox"] + ddx / v[2], d["oy"] + ddy / v[2]];
            set_pos(nxt);
        }
    }

    def up(e: any) {
        d = drag.current;
        drag.current = None;
        panning = False;
        if d is None or d is JsNull {
            return;
        }
        if d["mode"] == "node" and not d["moved"] {
            selected = "" if selected == d["id"] else d["id"];
        } elif d["mode"] == "pan" and not d["moved"] {
            selected = "";
        }
    }

    async def suggest {
        suggesting = True;
        suggestProblem = "";
        try {
            got = await suggest_missing_links(courseId);
            suggestions = got;
            suggestDone = True;
        } except RemoteError as err {
            suggestProblem = error_text(err);
        }
        suggesting = False;
    }

    async def accept(s: LinkSuggestion) {
        try {
            await add_link(courseId, s.source_id, s.target_id, s.kind, s.reason);
            suggestions = [
                x
                for x in suggestions
                if not (x.source_id == s.source_id and x.target_id == s.target_id)
            ];
            await load();
            if selected != "" {
                detailTries = detailTries + 1;
            }
        } except RemoteError as err {
            suggestProblem = error_text(err);
        }
    }

    async def accept_all {
        for s in suggestions {
            try {
                await add_link(courseId, s.source_id, s.target_id, s.kind, s.reason);
            } except RemoteError as err {
                suggestProblem = error_text(err);
            }
        }
        suggestions = [];
        await load();
    }

    def search(e: any) {
        e.preventDefault();
        if data is None {
            return;
        }
        q = query.strip().lower();
        hits = [c for c in data.concepts if q != "" and q in c.name.lower()];
        if len(hits) > 0 {
            selected = hits[0].id;
            p = posRef.current;
            el = svgRef.current;
            v = viewRef.current;
            if p is not None
                and el is not None
                and el is not JsNull
                and v is not None
                and hits[0].id in p
            {
                w: float = el.clientWidth;
                h: float = el.clientHeight;
                xy = p[hits[0].id];
                set_view([w / 2.0 - xy[0] * v[2], h / 2.0 - xy[1] * v[2], v[2]]);
            }
        }
    }

    if loading and data is None {
        return <Spinner label="Building your concept map..." />;
    }
    if problem != "" and data is None {
        return <ErrorBox message={problem} onRetry={lambda { tries = tries + 1; }} />;
    }
    if data is None or len(data.concepts) == 0 {
        return <EmptyState
            icon="🕸️"
            title="No concepts yet"
            text="Upload notes in the Notes tab. StudyGraph pulls out the key concepts and links them into a map here."
        >
            <Link className="btn primary" to={f"/course/{courseId}/notes"}>Go to Notes</Link>
        </EmptyState>;
    }

    drawn = draw_map(data, pos, view[2], selected, query, down_on_node);

    return <div className="map-wrap">
        <div className="card map-canvas">
            <svg
                ref={svgRef}
                className={"panning" if panning else ""}
                onPointerDown={down_on_canvas}
                onPointerMove={move}
                onPointerUp={up}
                onPointerCancel={up}
            >
                <defs>
                    <marker
                        id="arrow"
                        viewBox="0 0 10 10"
                        refX="9"
                        refY="5"
                        markerUnits="userSpaceOnUse"
                        markerWidth={9.0 / view[2]}
                        markerHeight={9.0 / view[2]}
                        orient="auto-start-reverse"
                    ><path d="M 0 0 L 10 5 L 0 10 z" fill="var(--muted)" opacity="0.6" /></marker>
                    <marker
                        id="arrow-hl"
                        viewBox="0 0 10 10"
                        refX="9"
                        refY="5"
                        markerUnits="userSpaceOnUse"
                        markerWidth={11.0 / view[2]}
                        markerHeight={11.0 / view[2]}
                        orient="auto-start-reverse"
                    ><path d="M 0 0 L 10 5 L 0 10 z" fill="var(--accent)" /></marker>
                </defs>
                <g transform={f"translate({view[0]},{view[1]}) scale({view[2]})"}>{drawn}</g>
            </svg>
            <div className="map-tools">
                <form onSubmit={search} style={{"flex": "1", "maxWidth": "260px"}}>
                    <input
                        className="input"
                        placeholder="Find a concept..."
                        value={query}
                        onInput={lambda (e: any) { query = e.target.value; }}
                    />
                </form>
                <span className="spacer"></span>
                <button
                    className="btn small"
                    title="Zoom in"
                    onClick={lambda { zoom_by(1.25); }}
                >＋</button>
                <button
                    className="btn small"
                    title="Zoom out"
                    onClick={lambda { zoom_by(0.8); }}
                >－</button>
                <button className="btn small" onClick={lambda { fit(pos); }}>Fit</button>
            </div>
            <div className="legend">
                <span><i className="swatch" style={{"background": "var(--weak)"}}></i>Weak</span>
                <span><i
                        className="swatch"
                        style={{"background": "var(--learning)"}}
                    ></i>Learning</span>
                <span><i
                        className="swatch"
                        style={{"background": "var(--strong)"}}
                    ></i>Strong</span>
                <span><i
                        className="swatch"
                        style={{"background": "var(--new)"}}
                    ></i>Not quizzed</span>
                <span className="muted">{len(data.concepts)} concepts · {len(
                        data.links
                    )} links</span>
            </div>
        </div>
        <div className="stack">
            <Detail
                courseId={courseId}
                conceptId={selected}
                detail={detail if selected != "" else None}
                loading={detailLoading}
                problem={detailProblem}
                onPick={lambda (id: str) { selected = id; }}
                onRetry={lambda { detailTries = detailTries + 1; }}
            />
            <div className="card">
                <div className="row">
                    <h3 style={{"flex": "1", "margin": "0"}}>Missing links</h3>
                    <button className="btn small primary" disabled={suggesting} onClick={suggest}>
                        {<span className="spinner"></span> if suggesting else None}
                        {"Thinking..." if suggesting else "✨ Suggest links"}
                    </button>
                </div>
                <p
                    className="small muted"
                    style={{"marginTop": "0.4rem"}}
                >Ask the AI which relationships your notes support but the map is missing.</p>
                <ErrorBox message={suggestProblem} onRetry={suggest} />
                {<p className="small muted">No missing links found. Your map looks complete.</p>
                    if suggestDone and len(suggestions) == 0 and suggestProblem == ""
                    else None}
                {[
                    <div key={f"{s.source_id}-{s.target_id}"} className="suggestion">
                        <div><strong>{s.source}</strong> <span className="muted">
                                {KIND_LABEL.get(s.kind, s.kind)}
                            </span> <strong>{s.target}</strong></div>
                        {<div className="small muted">{s.reason}</div> if s.reason != "" else None}
                        <div className="row" style={{"marginTop": "0.4rem"}}>
                            <button
                                className="btn small primary"
                                onClick={lambda { accept(s) }}
                            >Add link</button>
                            <button
                                className="btn small ghost"
                                onClick={lambda { suggestions = [x for x in suggestions if x != s]; }}
                            >Dismiss</button>
                        </div>
                    </div>
                    for s in suggestions
                ]}
                {<button className="btn small" onClick={accept_all}>Add all {len(
                        suggestions
                    )}</button>
                    if len(suggestions) > 1
                    else None}
            </div>
        </div>
    </div>;
}
