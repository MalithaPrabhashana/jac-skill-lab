impl layout_graph(
    ids: list[str], links: list[LinkInfo], w: float, h: float
) -> dict[str, list[float]] {
    pos: dict[str, list[float]] = {};
    n = len(ids);
    if n == 0 {
        return pos;
    }
    index: dict[str, int] = {};
    xs: list[float] = [];
    ys: list[float] = [];
    for (i, cid) in enumerate(ids) {
        index[cid] = i;
        angle = 2.0 * math.pi * i / n;
        r = min(w, h) * 0.38 * (0.45 + 0.55 * ((i * 7) % 11) / 10.0);
        xs.append(w / 2 + r * math.cos(angle));
        ys.append(h / 2 + r * math.sin(angle));
    }
    pairs: list[list[int]] = [];
    for l in links {
        if l.source in index and l.target in index {
            pairs.append([index[l.source], index[l.target]]);
        }
    }
    k = math.sqrt(w * h / n) * 0.95;
    iters = 280 if n < 60 else (160 if n < 150 else 90);
    temp = w / 10.0;
    for step in range(iters) {
        fx: list[float] = [0.0] * n;
        fy: list[float] = [0.0] * n;
        for i in range(n) {
            for j in range(i + 1, n) {
                ddx = xs[i] - xs[j];
                ddy = ys[i] - ys[j];
                d2 = ddx * ddx + ddy * ddy + 0.01;
                f = k * k / d2;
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
            f = d / k;
            fx[a] -= ddx * f;
            fy[a] -= ddy * f;
            fx[b] += ddx * f;
            fy[b] += ddy * f;
        }
        for i in range(n) {
            fx[i] += (w / 2 - xs[i]) * 0.012;
            fy[i] += (h / 2 - ys[i]) * 0.02;
            d = math.sqrt(fx[i] * fx[i] + fy[i] * fy[i]) + 0.01;
            lim = min(d, temp);
            xs[i] += fx[i] / d * lim;
            ys[i] += fy[i] / d * lim;
        }
        temp = max(temp * 0.975, 0.8);
    }
    mx = sum(xs) / n;
    my = sum(ys) / n;
    sxx = 0.0;
    syy = 0.0;
    sxy = 0.0;
    for i in range(n) {
        sxx += (xs[i] - mx) * (xs[i] - mx);
        syy += (ys[i] - my) * (ys[i] - my);
        sxy += (xs[i] - mx) * (ys[i] - my);
    }
    turn = -0.5 * math.atan2(2 * sxy, sxx - syy);
    ct = math.cos(turn);
    st = math.sin(turn);
    for i in range(n) {
        rx = xs[i] - mx;
        ry = ys[i] - my;
        xs[i] = mx + rx * ct - ry * st;
        ys[i] = my + rx * st + ry * ct;
    }
    minx = min(xs);
    maxx = max(xs);
    miny = min(ys);
    maxy = max(ys);
    margin = 70.0;
    spanx = max(maxx - minx, 1.0);
    spany = max(maxy - miny, 1.0);
    scale = min((w - 2 * margin) / spanx, (h - 2 * margin) / spany, 1.6);
    scalex = min((w - 2 * margin) / spanx, scale * 1.8, 2.2);
    scaley = min((h - 2 * margin) / spany, scale * 1.8, 2.2);
    offx = (w - spanx * scalex) / 2;
    offy = (h - spany * scaley) / 2;
    for (i, cid) in enumerate(ids) {
        pos[cid] = [offx + (xs[i] - minx) * scalex, offy + (ys[i] - miny) * scaley];
    }
    return pos;
}

impl kind_color(kind: str) -> str {
    if kind == "prerequisite of" {
        return "#5b5bf0";
    }
    if kind == "part of" {
        return "#2f9e6a";
    }
    return "#8a90a8";
}

impl ConceptMapTab(courseId: str) -> JsxElement {
    has data: ConceptMap | None = None;
    has loading: bool = True;
    has error: str = "";
    has pos: dict[str, list[float]] = {};
    has selected: str = "";
    has vx: float = 0.0;
    has vy: float = 0.0;
    has vk: float = 1.0;
    has view: str = "graph";
    has query: str = "";
    has suggestions: list[SuggestedLink] = [];
    has suggesting: bool = False;
    has suggestError: str = "";
    has suggestDone: bool = False;
    has actionError: str = "";
    has drag: Ref[Drag] = Ref(Drag());
    has svgRef: Ref[any] = Ref(None);
    has wheelFn: Ref[any] = Ref(None);

    async def load {
        try {
            found: ConceptMap = await concept_map(courseId);
            data = found;
            error = "";
            ids = [c.id for c in found.concepts];
            same = len(ids) == len(pos) and all([cid in pos for cid in ids]);
            if not same {
                pos = layout_graph(ids, found.links, MAP_W, MAP_H);
            }
        } except Exception as e {
            error = error_text(e);
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    can with [loading, view] entry {
        el = svgRef.current;
        if el is not None and wheelFn.current is None {
            def on_wheel(e: any) {
                e.preventDefault();
                rect = el.getBoundingClientRect();
                sx: float = (e.clientX - rect.left) * MAP_W / rect.width;
                sy: float = (e.clientY - rect.top) * MAP_H / rect.height;
                factor = 0.9 if e.deltaY > 0 else 1.1;
                nk = min(max(vk * factor, 0.3), 4.0);
                vx = sx - (sx - vx) * nk / vk;
                vy = sy - (sy - vy) * nk / vk;
                vk = nk;
            }
            wheelFn.current = on_wheel;
            el.addEventListener("wheel", on_wheel, {"passive": False});
        }
    }

    can with exit {
        if svgRef.current is not None and wheelFn.current is not None {
            svgRef.current.removeEventListener("wheel", wheelFn.current);
        }
    }

    def to_svg(e: any) -> list[float] {
        rect = svgRef.current.getBoundingClientRect();
        return [
            (e.clientX - rect.left) * MAP_W / rect.width,
            (e.clientY - rect.top) * MAP_H / rect.height,
        ];
    }

    def down_bg(e: any) {
        p = to_svg(e);
        drag.current = Drag(mode="pan", sx=p[0], sy=p[1], ox=vx, oy=vy);
        svgRef.current.setPointerCapture(e.pointerId);
    }

    def down_node(e: any, cid: str) {
        e.stopPropagation();
        p = to_svg(e);
        at = pos.get(cid, [0.0, 0.0]);
        drag.current = Drag(mode="node", id=cid, sx=p[0], sy=p[1], ox=at[0], oy=at[1]);
        svgRef.current.setPointerCapture(e.pointerId);
    }

    def move(e: any) {
        d = drag.current;
        if d is None or d.mode == "" {
            return;
        }
        p = to_svg(e);
        ddx = p[0] - d.sx;
        ddy = p[1] - d.sy;
        if abs(ddx) + abs(ddy) > 4 {
            d.moved = True;
        }
        if d.mode == "pan" {
            vx = d.ox + ddx;
            vy = d.oy + ddy;
        } elif d.moved {
            nxt = dict(pos);
            nxt[d.id] = [d.ox + ddx / vk, d.oy + ddy / vk];
            pos = nxt;
        }
    }

    def up(e: any) {
        d = drag.current;
        if d is not None and d.mode == "node" and not d.moved {
            selected = "" if selected == d.id else d.id;
        } elif d is not None and d.mode == "pan" and not d.moved {
            selected = "";
        }
        drag.current = Drag();
    }

    def zoom(factor: float) {
        nk = min(max(vk * factor, 0.3), 4.0);
        vx = MAP_W / 2 - (MAP_W / 2 - vx) * nk / vk;
        vy = MAP_H / 2 - (MAP_H / 2 - vy) * nk / vk;
        vk = nk;
    }

    def reset_view {
        vx = 0.0;
        vy = 0.0;
        vk = 1.0;
        if data is not None {
            pos = layout_graph([c.id for c in data.concepts], data.links, MAP_W, MAP_H);
        }
    }

    def focus(cid: str) {
        selected = cid;
        at = pos.get(cid, None);
        if at is not None {
            vx = MAP_W / 2 - at[0] * vk;
            vy = MAP_H / 2 - at[1] * vk;
        }
    }

    async def suggest {
        suggesting = True;
        suggestError = "";
        suggestDone = False;
        try {
            got: Suggestions = await suggest_links(courseId);
            suggestions = got.links;
            suggestError = got.error;
            suggestDone = got.error == "";
        } except Exception as e {
            suggestError = error_text(e);
        }
        suggesting = False;
    }

    async def accept(s: SuggestedLink) {
        actionError = "";
        try {
            await add_link(courseId, s.source, s.target, s.kind);
            suggestions = [
                x
                for x in suggestions
                if not (x.source == s.source and x.target == s.target)
            ];
            await load();
        } except Exception as e {
            actionError = error_text(e);
        }
    }

    async def accept_all {
        for s in suggestions {
            try {
                await add_link(courseId, s.source, s.target, s.kind);
            } except Exception as e {
                actionError = error_text(e);
            }
        }
        suggestions = [];
        await load();
    }

    async def unlink(a: str, b: str) {
        actionError = "";
        try {
            await remove_link(courseId, a, b);
            await load();
        } except Exception as e {
            actionError = error_text(e);
        }
    }

    if loading {
        return <Spinner label="Loading the concept map…" />;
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
            <Link className="btn btn-primary" to={f"/course/{courseId}/notes"}>Go to Notes</Link>
        </EmptyState>;
    }

    concepts = data.concepts;
    links = data.links;
    by_id: dict[str, ConceptInfo] = {};
    degree: dict[str, int] = {};
    for c in concepts {
        by_id[c.id] = c;
        degree[c.id] = 0;
    }
    for l in links {
        degree[l.source] = degree.get(l.source, 0) + 1;
        degree[l.target] = degree.get(l.target, 0) + 1;
    }
    note_titles: dict[str, str] = {};
    for n in data.notes {
        note_titles[n.id] = n.title;
    }
    near: set[str] = set();
    if selected != "" {
        near.add(selected);
        for l in links {
            if l.source == selected {
                near.add(l.target);
            }
            if l.target == selected {
                near.add(l.source);
            }
        }
    }
    q = query.strip().lower();
    matches = [c for c in concepts if q != "" and q in c.name.lower()][:8];
    sel = by_id.get(selected, None);
    counts = [0, 0, 0];
    for c in concepts {
        bd = band(c.mastery, c.reviews);
        if bd == "weak" {
            counts[0] += 1;
        } elif bd == "learning" {
            counts[1] += 1;
        } else {
            counts[2] += 1;
        }
    }

    def edge_el(l: LinkInfo) -> JsxElement | None {
        a = pos.get(l.source, None);
        b = pos.get(l.target, None);
        if a is None or b is None {
            return None;
        }
        ddx = b[0] - a[0];
        ddy = b[1] - a[1];
        d = math.sqrt(ddx * ddx + ddy * ddy) + 0.01;
        rb = 9.0 + 2.2 * math.sqrt(degree.get(l.target, 0));
        ex = b[0] - ddx / d * (rb + 3);
        ey = b[1] - ddy / d * (rb + 3);
        dim = selected != "" and not (l.source == selected or l.target == selected);
        return <line
            key={l.source + l.target + l.kind}
            x1={a[0]}
            y1={a[1]}
            x2={ex}
            y2={ey}
            stroke={kind_color(l.kind)}
            strokeWidth={2.2 if not dim and selected != "" else 1.4}
            strokeDasharray={"5 4" if l.kind == "related to" else None}
            markerEnd={"url(#arrow-" + l.kind.replace(" ", "-") + ")"}
            opacity={0.15 if dim else 0.8}
        >
            <title>{by_id[l.source].name
                    if l.source in by_id
                    else ""} {l.kind} {by_id[l.target].name if l.target in by_id else ""}</title>
        </line>;
    }

    def node_el(c: ConceptInfo) -> JsxElement | None {
        at = pos.get(c.id, None);
        if at is None {
            return None;
        }
        r = 9.0 + 2.2 * math.sqrt(degree.get(c.id, 0));
        dim = selected != "" and c.id not in near;
        label = c.name if len(c.name) <= 24 else c.name[:22] + "…";
        return <g
            key={c.id}
            className={"map-node" + (" selected" if c.id == selected else "")}
            transform={f"translate({at[0]},{at[1]})"}
            opacity={0.25 if dim else 1}
            onPointerDown={lambda (e: any) { down_node(e, c.id); }}
        >
            <circle r={r + 5} className="halo" />
            <circle
                r={r}
                fill={band_color(c.mastery, c.reviews)}
                stroke="var(--panel)"
                strokeWidth={2}
            />
            <text y={r + 14} textAnchor="middle" className="map-label">{label}</text>
            <title>{c.name} · {int(c.mastery * 100)}% mastery</title>
        </g>;
    }

    def related_rows(c: ConceptInfo) -> list[JsxElement] {
        rows: list[JsxElement] = [];
        for l in links {
            if l.source == c.id and l.target in by_id {
                other = by_id[l.target];
                rows.append(
                    <li key={"o" + l.target + l.kind} className="rel-row">
                        <span className="rel-kind" style={{"color": kind_color(l.kind)}}>
                            {l.kind}
                        </span>
                        <button className="link-btn" onClick={lambda { focus(other.id); }}>
                            {other.name}
                        </button>
                        <button
                            className="icon-btn small-x"
                            title="Remove this link"
                            aria-label="Remove this link"
                            onClick={lambda { unlink(c.id, other.id) }}
                        >×</button>
                    </li>,
                );
            } elif l.target == c.id and l.source in by_id {
                other = by_id[l.source];
                rows.append(
                    <li key={"i" + l.source + l.kind} className="rel-row">
                        <button className="link-btn" onClick={lambda { focus(other.id); }}>
                            {other.name}
                        </button>
                        <span
                            className="rel-kind"
                            style={{"color": kind_color(l.kind)}}
                        >is {l.kind} this</span>
                        <button
                            className="icon-btn small-x"
                            title="Remove this link"
                            aria-label="Remove this link"
                            onClick={lambda { unlink(other.id, c.id) }}
                        >×</button>
                    </li>,
                );
            }
        }
        return rows;
    }

    detail: JsxElement | None = None;
    if sel is not None {
        rel = related_rows(sel);
        detail = <aside className="card concept-detail">
            <div className="detail-head">
                <h3>{sel.name}</h3>
                <button
                    className="icon-btn"
                    aria-label="Close details"
                    onClick={lambda { selected = ""; }}
                >✕</button>
            </div>
            <div className="row">
                <span className={"badge badge-" + band_tone(sel.mastery, sel.reviews)}>
                    {band_label(sel.mastery, sel.reviews)}
                </span>
                <span className="badge">{sel.difficulty}</span>
            </div>
            <div className="mastery-line">
                <div className="meter">
                    <div
                        className="meter-fill"
                        style={{"width": f"{int(sel.mastery * 100)}%", "background": band_color(sel.mastery, sel.reviews)}}
                    ></div>
                </div>
                <span className="small"><strong>{int(sel.mastery * 100)}%</strong> mastery</span>
            </div>
            <p className="small muted">
                {f"Quizzed {sel.reviews} time{'s' if sel.reviews != 1 else ''} · next review "
                    f"{due_text(sel.next_review)}"
                    if sel.reviews > 0
                    else "Not quizzed yet: due for review now."}
            </p>
            <p className="definition">{sel.definition or "No definition yet."}</p>
            <h4>Linked concepts</h4>
            {<ul className="rel-list">{rel}</ul>
                if len(rel) > 0
                else <p className="small muted">No links yet. Try “Suggest missing links”.</p>}
            <h4>Source notes</h4>
            <ul className="src-list">
                {[
                    <li key={s}>
                        <Link to={f"/course/{courseId}/notes"}>
                            {note_titles.get(s, "A deleted note")}
                        </Link>
                    </li>
                    for s in sel.sources
                ]}
            </ul>
        </aside>;
    }

    drawing = <div className="map-wrap">
        <svg
            ref={svgRef}
            className="map-svg"
            viewBox={f"0 0 {MAP_W} {MAP_H}"}
            onPointerDown={down_bg}
            onPointerMove={move}
            onPointerUp={up}
            onPointerLeave={up}
            role="img"
            aria-label="Concept map"
        >
            <defs>
                {[
                    <marker
                        key={k}
                        id={"arrow-" + k.replace(" ", "-")}
                        viewBox="0 0 10 10"
                        refX="9"
                        refY="5"
                        markerWidth="7"
                        markerHeight="7"
                        orient="auto-start-reverse"
                    ><path d="M 0 0 L 10 5 L 0 10 z" fill={kind_color(k)} /></marker>
                    for k in ["prerequisite of", "part of", "related to"]
                ]}
            </defs>
            <g transform={f"translate({vx},{vy}) scale({vk})"}>
                <g>{[edge_el(l) for l in links]}</g>
                <g>{[node_el(c) for c in concepts]}</g>
            </g>
        </svg>
        <div className="map-tools">
            <button
                className="icon-btn"
                title="Zoom in"
                aria-label="Zoom in"
                onClick={lambda { zoom(1.25); }}
            >+</button>
            <button
                className="icon-btn"
                title="Zoom out"
                aria-label="Zoom out"
                onClick={lambda { zoom(0.8); }}
            >−</button>
            <button
                className="icon-btn"
                title="Reset layout"
                aria-label="Reset layout"
                onClick={reset_view}
            >⟲</button>
        </div>
    </div>;

    listing = <div className="card concept-table">
        {[
            <button
                key={c.id}
                className={"concept-row" + (" active" if c.id == selected else "")}
                onClick={lambda { selected = c.id; }}
            >
                <span
                    className="dot"
                    style={{"background": band_color(c.mastery, c.reviews)}}
                ></span>
                <span className="concept-row-name">{c.name}</span>
                <span className="badge">{c.difficulty}</span>
                <span className="small muted">{int(c.mastery * 100)}%</span>
            </button>
            for c in sorted(concepts, key=lambda (x: ConceptInfo) -> float { x.mastery })
        ]}
    </div>;

    return <div className="map-tab">
        <div className="map-bar">
            <div className="seg">
                <button
                    className={"seg-btn" + (" active" if view == "graph" else "")}
                    onClick={lambda { view = "graph"; }}
                >Graph</button>
                <button
                    className={"seg-btn" + (" active" if view == "list" else "")}
                    onClick={lambda { view = "list"; }}
                >List</button>
            </div>
            <div className="search">
                <input
                    value={query}
                    placeholder="Find a concept…"
                    onInput={lambda (e: any) { query = e.target.value; }}
                />
                {<div className="search-pop">
                    {[
                        <button
                            key={m.id}
                            onClick={lambda {
                                focus(m.id);
                                query = "";
                            }}
                        >{m.name}</button>
                        for m in matches
                    ]}
                </div>
                    if len(matches) > 0
                    else None}
            </div>
            <button className="btn" disabled={suggesting} onClick={suggest}>{<Spinner />
                    if suggesting
                    else "✦"} {"Thinking…" if suggesting else "Suggest missing links"}</button>
        </div>
        <div className="legend small">
            <span><i
                    className="dot"
                    style={{"background": "var(--red)"}}
                ></i>Weak or new ({counts[0]})</span>
            <span><i
                    className="dot"
                    style={{"background": "var(--yellow)"}}
                ></i>Learning ({counts[1]})</span>
            <span><i
                    className="dot"
                    style={{"background": "var(--green)"}}
                ></i>Strong ({counts[2]})</span>
            <span><i
                    className="line-key"
                    style={{"background": kind_color("prerequisite of")}}
                ></i>prerequisite of</span>
            <span><i
                    className="line-key"
                    style={{"background": kind_color("part of")}}
                ></i>part of</span>
            <span><i className="line-key dashed"></i>related to</span>
            <span className="muted">{len(concepts)} concepts · {len(links)} links</span>
        </div>
        {<ErrorBox message={suggestError} onRetry={suggest} /> if suggestError != "" else None}
        {<ErrorBox message={actionError} /> if actionError != "" else None}
        {<div className="card suggest-card">
            <div className="row suggest-head">
                <strong>Suggested links</strong>
                <span className="muted small">Review each one before adding it.</span>
                <button className="btn btn-primary btn-small" onClick={accept_all}>Add all</button>
                <button
                    className="btn btn-ghost btn-small"
                    onClick={lambda {
                        suggestions = [];
                        suggestDone = False;
                    }}
                >Dismiss</button>
            </div>
            <ul className="suggest-list">
                {[
                    <li key={s.source + s.target}>
                        <div><strong>{s.source_name}</strong> <span
                                style={{"color": kind_color(s.kind)}}
                            >{s.kind}</span> <strong>{s.target_name}</strong></div>
                        <div className="small muted">{s.reason}</div>
                        <div className="row">
                            <button
                                className="btn btn-small"
                                onClick={lambda { accept(s) }}
                            >Add link</button>
                            <button
                                className="btn btn-ghost btn-small"
                                onClick={lambda { suggestions = [x for x in suggestions if x != s]; }}
                            >Skip</button>
                        </div>
                    </li>
                    for s in suggestions
                ]}
            </ul>
        </div>
            if len(suggestions) > 0
            else None}
        {<div
            className="info-box"
        >No missing links found: your map already connects these concepts well.</div>
            if suggestDone and len(suggestions) == 0
            else None}
        <div className={"map-layout" + (" has-detail" if detail is not None else "")}>
            {drawing if view == "graph" else listing}
            {detail}
        </div>
        {<p
            className="small muted"
        >Drag to pan, scroll or use + and − to zoom, drag a concept to move it, click a concept for details.</p>
            if view == "graph"
            else None}
    </div>;
}
