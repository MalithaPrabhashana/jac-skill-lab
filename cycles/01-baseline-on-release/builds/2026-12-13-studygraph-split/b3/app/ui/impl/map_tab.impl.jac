impl node_radius(difficulty: str) -> float {
    if difficulty == "hard" {
        return 15.0;
    }
    if difficulty == "medium" {
        return 12.0;
    }
    return 9.0;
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

impl kind_name(kind: str) -> str {
    if kind == "prerequisite_of" {
        return "prerequisite of";
    }
    if kind == "part_of" {
        return "part of";
    }
    return "related to";
}

impl layout_positions(
    ids: list[str], pairs: list[list[str]], width: float, height: float
) -> dict[str, list[float]] {
    n = len(ids);
    out: dict[str, list[float]] = {};
    if n == 0 {
        return out;
    }
    index: dict[str, int] = {};
    for (i, nid) in enumerate(ids) {
        index[nid] = i;
    }
    xs: list[float] = [];
    ys: list[float] = [];
    ring = min(width, height) * 0.35;
    for i in range(n) {
        angle = 2.0 * math.pi * i / n;
        xs.append(width / 2.0 + ring * math.cos(angle) + (i % 7) * 3.0);
        ys.append(height / 2.0 + ring * math.sin(angle) + (i % 5) * 3.0);
    }
    links: list[list[int]] = [];
    for p in pairs {
        if p[0] in index and p[1] in index {
            links.append([index[p[0]], index[p[1]]]);
        }
    }
    area = width * height;
    kk = math.sqrt(area / n) * 0.55;
    temp = width / 8.0;
    steps = 260;
    for step in range(steps) {
        dx = [0.0] * n;
        dy = [0.0] * n;
        for i in range(n) {
            for j in range(i + 1, n) {
                ddx = xs[i] - xs[j];
                ddy = ys[i] - ys[j];
                dist = math.sqrt(ddx * ddx + ddy * ddy);
                if dist < 0.01 {
                    dist = 0.01;
                    ddx = 0.01 * ((i % 3) - 1);
                    ddy = 0.01;
                }
                force = kk * kk / dist;
                fx = ddx / dist * force;
                fy = ddy / dist * force;
                dx[i] += fx;
                dy[i] += fy;
                dx[j] -= fx;
                dy[j] -= fy;
            }
        }
        for l in links {
            a = l[0];
            b = l[1];
            ddx = xs[a] - xs[b];
            ddy = ys[a] - ys[b];
            dist = math.sqrt(ddx * ddx + ddy * ddy);
            if dist < 0.01 {
                dist = 0.01;
            }
            force = dist * dist / kk;
            fx = ddx / dist * force;
            fy = ddy / dist * force;
            dx[a] -= fx;
            dy[a] -= fy;
            dx[b] += fx;
            dy[b] += fy;
        }
        for i in range(n) {
            dx[i] += (width / 2.0 - xs[i]) * 0.08;
            dy[i] += (height / 2.0 - ys[i]) * 0.08;
            disp = math.sqrt(dx[i] * dx[i] + dy[i] * dy[i]);
            if disp > 0.0 {
                lim = min(disp, temp);
                xs[i] += dx[i] / disp * lim;
                ys[i] += dy[i] / disp * lim;
            }
        }
        temp = max(temp * 0.975, 1.0);
    }
    for (i, nid) in enumerate(ids) {
        out[nid] = [xs[i], ys[i]];
    }
    return out;
}

impl fit_view(pos: dict[str, list[float]], width: float, height: float) -> list[float] {
    if len(pos) == 0 {
        return [0.0, 0.0, 1.0];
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
    pad = 70.0;
    bw = max(max_x - min_x, 1.0) + pad * 2.0;
    bh = max(max_y - min_y, 1.0) + pad * 2.0;
    k = min(width / bw, height / bh);
    k = max(min(k, 1.6), 0.2);
    tx = width / 2.0 - (min_x + max_x) / 2.0 * k;
    ty = height / 2.0 - (min_y + max_y) / 2.0 * k;
    return [tx, ty, k];
}

impl MapTab(course_id: str) -> JsxElement {
    has data: ConceptMap | None = None;
    has loading: bool = True;
    has error: str = "";
    has pos: dict[str, list[float]] = {};
    has view: list[float] = [0.0, 0.0, 1.0];
    has selected: str = "";
    has detail: ConceptDetail | None = None;
    has detail_loading: bool = False;
    has detail_error: str = "";
    has dragging: str = "";
    has panning: bool = False;
    has pan_start: list[float] = [];
    has suggestions: list[LinkSuggestion] = [];
    has suggesting: bool = False;
    has suggest_error: str = "";
    has suggest_done: bool = False;
    has search: str = "";
    has box: Ref[any] = Ref(None);
    has view_ref: Ref[any] = Ref(None);
    has wheel_fn: Ref[any] = Ref(None);
    has fitted: Ref[bool] = Ref(False);

    def size_of -> list[float] {
        el: any = box.current;
        if el is None {
            return [800.0, 600.0];
        }
        r: any = el.getBoundingClientRect();
        w: float = r.width;
        h: float = r.height;
        return [max(w, 200.0), max(h, 200.0)];
    }

    def set_view(v: list[float]) {
        view_ref.current = v;
        view = v;
    }

    async def load {
        error = "";
        try {
            got = await concept_map(course_id);
            ids = [c.id for c in got.concepts];
            same = len(ids) == len(pos) and all([i in pos for i in ids]);
            if not same {
                size = size_of();
                pairs = [[l.source, l.target] for l in got.links];
                fresh = layout_positions(ids, pairs, size[0], size[1]);
                pos = fresh;
                set_view(fit_view(fresh, size[0], size[1]));
            }
            data = got;
        } except RemoteError as e {
            error = e.detail;
        }
        loading = False;
    }

    async can with entry {
        view_ref.current = [0.0, 0.0, 1.0];
        await load();
    }

    can with [loading, data, pos] entry {
        el: any = box.current;
        if el is not None
            and not fitted.current
            and not loading
            and data is not None
            and len(pos) > 0
        {
            fitted.current = True;
            size = size_of();
            fresh = layout_positions(
                [c.id for c in data.concepts],
                [[l.source, l.target] for l in data.links],
                size[0],
                size[1],
            );
            pos = fresh;
            set_view(fit_view(fresh, size[0], size[1]));
        }
    }

    can with [loading] entry {
        el: any = box.current;
        if el is not None and wheel_fn.current is None {
            def on_wheel(e: any) {
                e.preventDefault();
                v: list[float] = view_ref.current;
                r: any = el.getBoundingClientRect();
                cx: float = e.clientX - r.left;
                cy: float = e.clientY - r.top;
                dy: float = e.deltaY;
                factor = 0.9 if dy > 0 else 1.1;
                nk = max(min(v[2] * factor, 4.0), 0.15);
                ratio = nk / v[2];
                set_view([cx - (cx - v[0]) * ratio, cy - (cy - v[1]) * ratio, nk]);
            }
            wheel_fn.current = on_wheel;
            el.addEventListener("wheel", on_wheel, {"passive": False});
        }
    }

    can with exit {
        el: any = box.current;
        if el is not None and wheel_fn.current is not None {
            el.removeEventListener("wheel", wheel_fn.current);
        }
    }

    async def select(cid: str) {
        selected = cid;
        detail_error = "";
        if cid == "" {
            detail = None;
            return;
        }
        detail_loading = True;
        try {
            detail = await concept_detail(course_id, cid);
        } except RemoteError as e {
            detail_error = e.detail;
            detail = None;
        }
        detail_loading = False;
    }

    def world_of(e: any) -> list[float] {
        el: any = box.current;
        r: any = el.getBoundingClientRect();
        sx: float = e.clientX - r.left;
        sy: float = e.clientY - r.top;
        return [(sx - view[0]) / view[2], (sy - view[1]) / view[2]];
    }

    def node_down(e: any, cid: str) {
        e.stopPropagation();
        dragging = cid;
        if cid != selected {
            asyncio.create_task(select(cid));
        }
    }

    def bg_down(e: any) {
        cx: float = e.clientX;
        cy: float = e.clientY;
        panning = True;
        pan_start = [cx, cy, view[0], view[1]];
    }

    def move(e: any) {
        if dragging != "" {
            w = world_of(e);
            np = dict(pos);
            np[dragging] = w;
            pos = np;
        } elif panning and len(pan_start) == 4 {
            cx: float = e.clientX;
            cy: float = e.clientY;
            set_view([pan_start[2] + cx - pan_start[0], pan_start[3] + cy - pan_start[1], view[2]]);
        }
    }

    def up(e: any) {
        dragging = "";
        panning = False;
    }

    def zoom(factor: float) {
        size = size_of();
        cx = size[0] / 2.0;
        cy = size[1] / 2.0;
        nk = max(min(view[2] * factor, 4.0), 0.15);
        ratio = nk / view[2];
        set_view([cx - (cx - view[0]) * ratio, cy - (cy - view[1]) * ratio, nk]);
    }

    def fit {
        size = size_of();
        set_view(fit_view(pos, size[0], size[1]));
    }

    def relayout {
        if data is None {
            return;
        }
        size = size_of();
        fresh = layout_positions(
            [c.id for c in data.concepts],
            [[l.source, l.target] for l in data.links],
            size[0],
            size[1],
        );
        pos = fresh;
        set_view(fit_view(fresh, size[0], size[1]));
    }

    async def ask_suggestions {
        suggesting = True;
        suggest_error = "";
        suggest_done = False;
        suggestions = [];
        try {
            suggestions = await suggest_links(course_id);
            suggest_done = True;
        } except RemoteError as e {
            suggest_error = e.detail;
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
            await load();
            if selected != "" {
                await select(selected);
            }
        } except RemoteError as e {
            suggest_error = e.detail;
        }
    }

    async def accept_all {
        for s in suggestions {
            try {
                await add_link(course_id, s.source_id, s.target_id, s.kind);
            } except RemoteError as e {
                suggest_error = e.detail;
            }
        }
        suggestions = [];
        await load();
    }

    async def unlink(other: LinkedConcept) {
        if detail is None {
            return;
        }
        me = detail.concept.id;
        try {
            if other.outgoing {
                await delete_link(course_id, me, other.id);
            } else {
                await delete_link(course_id, other.id, me);
            }
            await load();
            await select(me);
        } except RemoteError as e {
            detail_error = e.detail;
        }
    }

    async def find(e: any) {
        e.preventDefault();
        if data is None or search.strip() == "" {
            return;
        }
        q = search.strip().lower();
        for c in data.concepts {
            if q in c.name.lower() {
                p = pos.get(c.id);
                if p is not None {
                    size = size_of();
                    set_view([
                        size[0] / 2.0 - p[0] * view[2],
                        size[1] / 2.0 - p[1] * view[2],
                        view[2],
                    ]);
                }
                await select(c.id);
                return;
            }
        }
    }

    neighbors: set[str] = set();
    if data is not None and selected != "" {
        for l in data.links {
            if l.source == selected {
                neighbors.add(l.target);
            }
            if l.target == selected {
                neighbors.add(l.source);
            }
        }
    }
    radius: dict[str, float] = {};
    if data is not None {
        for c in data.concepts {
            radius[c.id] = node_radius(c.difficulty);
        }
    }

    if loading {
        return <Spinner label="Loading concept map..." />;
    }
    if error != "" {
        return <ErrorBox message={error} retry={load} />;
    }
    if data is None or len(data.concepts) == 0 {
        return <EmptyState
            icon="🕸️"
            title="No concepts yet"
            text="Upload your first notes in the Notes tab. StudyGraph will pull out the key concepts and draw them here."
        >
            <Link className="btn primary" to={f"/course/{course_id}/notes"}>Go to Notes</Link>
        </EmptyState>;
    }

    return <div className="stack">
        <div className="row spread">
            <form className="row" onSubmit={find} style={{"flex": "1", "minWidth": "220px"}}>
                <input
                    className="input"
                    style={{"maxWidth": "260px"}}
                    placeholder="Find a concept..."
                    value={search}
                    onInput={lambda (e: any) { search = e.target.value; }}
                    aria-label="Find a concept"
                />
                <span className="muted small">{len(data.concepts)} concepts · {len(
                        data.links
                    )} links</span>
            </form>
            <button className="btn primary" onClick={ask_suggestions} disabled={suggesting}>
                {<span className="spinner"></span> if suggesting else "✨"}
                {"Looking for missing links..." if suggesting else "Suggest missing links"}
            </button>
        </div>
        {<ErrorBox message={suggest_error} retry={ask_suggestions} />
            if suggest_error != ""
            else None}
        {<div className="card stack" style={{"gap": "8px"}}>
            <div className="row spread">
                <strong>
                    {f"{len(suggestions)} suggested links"
                        if len(suggestions) > 0
                        else "No missing links found"}
                </strong>
                <div className="row">
                    {<button className="btn small primary" onClick={accept_all}>Add all</button>
                        if len(suggestions) > 0
                        else None}
                    <button
                        className="btn small ghost"
                        onClick={lambda {
                            suggest_done = False;
                            suggestions = [];
                        }}
                    >Dismiss</button>
                </div>
            </div>
            {<p
                className="muted small"
                style={{"margin": "0"}}
            >The AI thinks your map already covers the clear relationships in your notes.</p>
                if len(suggestions) == 0
                else None}
            {[
                <div key={s.source_id + s.target_id} className="suggestion">
                    <div>
                        <div><strong>{s.source}</strong> <span className="muted">
                                {kind_name(s.kind)}
                            </span> <strong>{s.target}</strong></div>
                        <div className="muted small">{s.reason}</div>
                    </div>
                    <button className="btn small" onClick={lambda { accept(s) }}>Add</button>
                </div>
                for s in suggestions
            ]}
        </div>
            if suggest_done
            else None}
        <div className="map-layout">
            <div className="card map-canvas" ref={box}>
                <svg
                    className={"dragging" if dragging != "" or panning else ""}
                    onPointerDown={bg_down}
                    onPointerMove={move}
                    onPointerUp={up}
                    onPointerLeave={up}
                    onDoubleClick={fit}
                >
                    <defs>
                        <marker
                            id="arr-pre"
                            viewBox="0 0 10 10"
                            refX="10"
                            refY="5"
                            markerWidth="7"
                            markerHeight="7"
                            orient="auto-start-reverse"
                        >
                            <path d="M 0 0 L 10 5 L 0 10 z" style={{"fill": "var(--accent)"}} />
                        </marker>
                        <marker
                            id="arr-part"
                            viewBox="0 0 10 10"
                            refX="10"
                            refY="5"
                            markerWidth="7"
                            markerHeight="7"
                            orient="auto-start-reverse"
                        >
                            <path d="M 0 0 L 10 5 L 0 10 z" style={{"fill": "var(--learning)"}} />
                        </marker>
                    </defs>
                    <g transform={f"translate({view[0]},{view[1]}) scale({view[2]})"}>
                        {[
                            <line
                                key={l.id or (l.source + l.target)}
                                className={"edge " + l.kind + (" suggested" if l.suggested else "") + (" hl" if selected != "" and (l.source == selected or l.target == selected) else "")}
                                x1={pos[l.source][0]}
                                y1={pos[l.source][1]}
                                x2={pos[l.target][0] - (pos[l.target][0] - pos[l.source][0]) * (radius.get(l.target, 10.0) + 3.0) / max(math.sqrt((pos[l.target][0] - pos[l.source][0]) ** 2 + (pos[l.target][1] - pos[l.source][1]) ** 2), 1.0)}
                                y2={pos[l.target][1] - (pos[l.target][1] - pos[l.source][1]) * (radius.get(l.target, 10.0) + 3.0) / max(math.sqrt((pos[l.target][0] - pos[l.source][0]) ** 2 + (pos[l.target][1] - pos[l.source][1]) ** 2), 1.0)}
                                markerEnd={"url(#arr-pre)" if l.kind == "prerequisite_of" else ("url(#arr-part)" if l.kind == "part_of" else None)}
                                style={{"opacity": "1" if selected == "" or l.source == selected or l.target == selected else "0.25"}}
                            />
                            for l in data.links
                            if l.source in pos and l.target in pos
                        ]}
                        {[
                            <g
                                key={c.id}
                                transform={f"translate({pos[c.id][0]},{pos[c.id][1]})"}
                                style={{"cursor": "pointer", "opacity": "1" if selected == "" or c.id == selected or c.id in neighbors else "0.35"}}
                                onPointerDown={lambda (e: any) { node_down(e, c.id); }}
                            >
                                <circle
                                    r={radius[c.id]}
                                    style={{"fill": mastery_color(mastery_level(c.mastery, c.reviews)), "stroke": "var(--text)" if c.id == selected else "var(--panel)", "strokeWidth": "3" if c.id == selected else "2"}}
                                ><title>{c.name}</title></circle>
                                <text
                                    className="node-label"
                                    y={radius[c.id] + 14.0}
                                    textAnchor="middle"
                                >{c.name}</text>
                            </g>
                            for c in data.concepts
                            if c.id in pos
                        ]}
                    </g>
                </svg>
                <div className="map-tools">
                    <button
                        className="btn small"
                        onClick={lambda { zoom(1.2); }}
                        aria-label="Zoom in"
                    >+</button>
                    <button
                        className="btn small"
                        onClick={lambda { zoom(0.83); }}
                        aria-label="Zoom out"
                    >−</button>
                    <button className="btn small" onClick={fit}>Fit</button>
                    <button className="btn small" onClick={relayout}>Re-arrange</button>
                </div>
                <div className="map-legend">
                    <span><span
                            className="dot"
                            style={{"background": "var(--weak)"}}
                        ></span>Weak / not reviewed</span>
                    <span><span
                            className="dot"
                            style={{"background": "var(--learning)"}}
                        ></span>Learning</span>
                    <span><span
                            className="dot"
                            style={{"background": "var(--strong)"}}
                        ></span>Strong</span>
                    <span><span
                            className="line-key"
                            style={{"borderColor": "var(--accent)"}}
                        ></span>prerequisite of</span>
                    <span><span
                            className="line-key"
                            style={{"borderColor": "var(--learning)"}}
                        ></span>part of</span>
                    <span><span className="line-key"></span>related to</span>
                </div>
            </div>
            <div className="card detail stack">
                {<div className="muted">
                    <h3 style={{"color": "var(--text)"}}>Explore your map</h3>
                    <p
                    >Click a concept to see its definition, linked concepts, source notes and mastery. Drag concepts to move them, drag the background to pan, and scroll or use the buttons to zoom.</p>
                </div>
                    if selected == ""
                    else None}
                {<Spinner label="Loading concept..." />
                    if detail_loading and detail is None
                    else None}
                {<ErrorBox message={detail_error} retry={lambda { select(selected) }} />
                    if detail_error != ""
                    else None}
                {<ConceptPanel detail={detail} pick={select} unlink={unlink} />
                    if detail is not None and selected != ""
                    else None}
            </div>
        </div>
    </div>;
}

impl ConceptPanel(
    detail: ConceptDetail,
    pick: Callable[[str], Coroutine[any, any, None]],
    unlink: Callable[[LinkedConcept], Coroutine[any, any, None]],
) -> JsxElement {
    c = detail.concept;
    level = mastery_level(c.mastery, c.reviews);
    level_text = {
        "new": "Not reviewed yet",
        "weak": "Weak",
        "learning": "Learning",
        "strong": "Strong",
    }[level];
    return <div className="stack">
        <div>
            <h2>{c.name}</h2>
            <div className="row" style={{"gap": "6px"}}>
                <span
                    className={"badge " + ("ok" if c.difficulty == "easy" else ("warn" if c.difficulty == "medium" else "bad"))}
                >{c.difficulty}</span>
                <span className="badge info">{level_text}</span>
            </div>
        </div>
        <p style={{"margin": "0"}}>{c.definition}</p>
        <div>
            <div className="row spread small">
                <strong>Mastery</strong>
                <span>{pct(c.mastery)}</span>
            </div>
            <div className="meter">
                <div style={{"width": pct(c.mastery), "background": mastery_color(level)}}></div>
            </div>
            <p className="muted small" style={{"margin": "6px 0 0"}}>
                {f"Reviewed {c.reviews} times · next review {c.due}"
                    if c.reviews > 0
                    else f"Not quizzed yet · due {c.due or 'now'}"}
            </p>
        </div>
        <div>
            <div className="side-label" style={{"padding": "0 0 6px"}}>Linked concepts</div>
            {<p className="muted small">No links yet.</p> if len(detail.linked) == 0 else None}
            <div className="stack" style={{"gap": "6px"}}>
                {[
                    <div
                        key={l.link_id + l.id}
                        className="row spread"
                        style={{"flexWrap": "nowrap"}}
                    >
                        <span className="small">
                            <span className="muted">{kind_label(l.kind, l.outgoing)} </span>
                            <button className="chip" onClick={lambda { pick(l.id) }}>
                                {l.name}
                            </button>
                        </span>
                        <button
                            className="btn ghost small"
                            title="Remove this link"
                            aria-label="Remove link"
                            onClick={lambda { unlink(l) }}
                        >✕</button>
                    </div>
                    for l in detail.linked
                ]}
            </div>
        </div>
        <div>
            <div className="side-label" style={{"padding": "0 0 6px"}}>Source notes</div>
            <div className="chip-list">
                {[<span key={n.id} className="chip">📄 {n.title}</span> for n in detail.notes]}
            </div>
        </div>
    </div>;
}
