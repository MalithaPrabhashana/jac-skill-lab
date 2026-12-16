impl kind_label(kind: str) -> str {
    for k in KINDS {
        if k[0] == kind {
            return k[1];
        }
    }
    return kind;
}

impl radius(difficulty: str) -> float {
    if difficulty == "easy" {
        return 10.0;
    }
    if difficulty == "hard" {
        return 16.0;
    }
    return 13.0;
}

impl short(name: str) -> str {
    return name if len(name) <= 24 else name[:22] + "…";
}

impl layout(count: int, pairs: list[list[int]]) -> list[list[float]] {
    xs: list[float] = [];
    ys: list[float] = [];
    for i in range(count) {
        angle = 2.0 * math.pi * i / max(count, 1);
        r = 160.0 + 45.0 * ((i * 7) % 5);
        xs.append(W / 2.0 + r * math.cos(angle));
        ys.append(H / 2.0 + r * math.sin(angle) * 0.75);
    }
    if count < 2 {
        return [[W / 2.0, H / 2.0] for i in range(count)];
    }
    k = math.sqrt(W * H / count) * 0.45;
    temp = W / 8.0;
    for it in range(300) {
        fx: list[float] = [0.0 for i in range(count)];
        fy: list[float] = [0.0 for i in range(count)];
        for i in range(count) {
            for j in range(i + 1, count) {
                ddx = xs[i] - xs[j];
                ddy = ys[i] - ys[j];
                d2 = ddx * ddx + ddy * ddy;
                if d2 < 0.01 {
                    ddx = 0.5 * (i - j);
                    ddy = 0.5;
                    d2 = ddx * ddx + ddy * ddy;
                }
                d = math.sqrt(d2);
                push = k * k / d;
                fx[i] += ddx / d * push;
                fy[i] += ddy / d * push;
                fx[j] -= ddx / d * push;
                fy[j] -= ddy / d * push;
            }
        }
        for p in pairs {
            a = p[0];
            b = p[1];
            ddx = xs[a] - xs[b];
            ddy = ys[a] - ys[b];
            d = math.sqrt(ddx * ddx + ddy * ddy) + 0.01;
            pull = d * d / k;
            fx[a] -= ddx / d * pull;
            fy[a] -= ddy / d * pull;
            fx[b] += ddx / d * pull;
            fy[b] += ddy / d * pull;
        }
        for i in range(count) {
            fx[i] += (W / 2.0 - xs[i]) * 0.1;
            fy[i] += (H / 2.0 - ys[i]) * 0.13;
            dl = math.sqrt(fx[i] * fx[i] + fy[i] * fy[i]) + 0.01;
            stepped = min(dl, temp);
            xs[i] += fx[i] / dl * stepped;
            ys[i] += fy[i] / dl * stepped;
        }
        temp = max(temp * 0.97, 1.5);
    }
    for rnd in range(3) {
        x0 = min(xs);
        x1 = max(xs);
        y0 = min(ys);
        y1 = max(ys);
        sx = (W - 160.0) / max(x1 - x0, 1.0);
        sy = (H - 110.0) / max(y1 - y0, 1.0);
        for i in range(count) {
            xs[i] = 80.0 + (xs[i] - x0) * sx;
            ys[i] = 45.0 + (ys[i] - y0) * sy;
        }
        for sweep in range(40) {
            for i in range(count) {
                for j in range(i + 1, count) {
                    ddx = xs[i] - xs[j];
                    ddy = ys[i] - ys[j];
                    if abs(ddx) < 125.0 and abs(ddy) < 42.0 {
                        if abs(ddx) * 42.0 > abs(ddy) * 125.0 {
                            shift = (125.0 - abs(ddx)) / 2.0 * (1.0 if ddx >= 0.0 else -1.0);
                            xs[i] += shift;
                            xs[j] -= shift;
                        } else {
                            shift = (42.0 - abs(ddy)) / 2.0 * (1.0 if ddy >= 0.0 else -1.0);
                            ys[i] += shift;
                            ys[j] -= shift;
                        }
                    }
                }
            }
        }
    }
    return [[xs[i], ys[i]] for i in range(count)];
}

impl ConceptMapTab(course_id: str, onChanged: any) -> JsxElement {
    has data: ConceptMap | None = None;
    has loading: bool = True;
    has error: str = "";
    has pos: dict[str, list[float]] = {};
    has selected: str = "";
    has detail: ConceptDetail | None = None;
    has detail_error: str = "";
    has detail_loading: bool = False;
    has view: list[float] = [0.0, 0.0, 1.0];
    has dragging: bool = False;
    has drag: Ref[any] = Ref(None);
    has box: Ref[any] = Ref(None);
    has suggesting: bool = False;
    has suggestions: Suggestions | None = None;
    has link_target: str = "";
    has link_kind: str = "related_to";
    has action_error: str = "";
    has query: str = "";

    async def load(keep: bool) {
        try {
            m: ConceptMap = await concept_map(course_id);
            index: dict[str, int] = {};
            for (i, k) in enumerate(m.concepts) {
                index[k.id] = i;
            }
            pairs = [
                [index[l.source], index[l.target]]
                for l in m.links
                if l.source in index and l.target in index
            ];
            placed = layout(len(m.concepts), pairs);
            fresh: dict[str, list[float]] = {};
            for (i, k) in enumerate(m.concepts) {
                fresh[k.id] = pos[k.id] if keep and k.id in pos else placed[i];
            }
            pos = fresh;
            data = m;
            error = "";
        } except RemoteError as ex {
            error = ex.detail;
        }
        loading = False;
    }

    async can with [course_id] entry {
        loading = True;
        selected = "";
        detail = None;
        suggestions = None;
        await load(False);
    }

    async def open_detail(cid: str) {
        selected = cid;
        detail_loading = True;
        detail_error = "";
        action_error = "";
        link_target = "";
        try {
            d: ConceptDetail = await concept_detail(course_id, cid);
            detail = d;
        } except RemoteError as ex {
            detail = None;
            detail_error = ex.detail;
        }
        detail_loading = False;
    }

    def fit -> list[float] {
        r = box.current.getBoundingClientRect();
        s = min(r.width / W, r.height / H);
        return [s, r.left + (r.width - W * s) / 2.0, r.top + (r.height - H * s) / 2.0];
    }

    def to_map(e: any) -> list[float] {
        f = fit();
        sx = (e.clientX - f[1]) / f[0];
        sy = (e.clientY - f[2]) / f[0];
        return [(sx - view[0]) / view[2], (sy - view[1]) / view[2]];
    }

    def down_node(e: any, cid: str) {
        e.stopPropagation();
        p = to_map(e);
        drag.current = {"mode": "node", "id": cid, "moved": False, "x": p[0], "y": p[1]};
        box.current.setPointerCapture(e.pointerId);
    }

    def down_bg(e: any) {
        drag.current = {
            "mode": "pan",
            "cx": e.clientX,
            "cy": e.clientY,
            "tx": view[0],
            "ty": view[1],
            "moved": False,
        };
        box.current.setPointerCapture(e.pointerId);
        dragging = True;
    }

    def move(e: any) {
        d = drag.current;
        if d is None {
            return;
        }
        if d["mode"] == "node" {
            p = to_map(e);
            if abs(p[0] - d["x"]) + abs(p[1] - d["y"]) > 4 {
                d["moved"] = True;
            }
            if d["moved"] {
                nxt = dict(pos);
                nxt[d["id"]] = [p[0], p[1]];
                pos = nxt;
            }
        } else {
            f = fit();
            dx = (e.clientX - d["cx"]) / f[0];
            dy = (e.clientY - d["cy"]) / f[0];
            if abs(dx) + abs(dy) > 3 {
                d["moved"] = True;
            }
            view = [d["tx"] + dx, d["ty"] + dy, view[2]];
        }
    }

    async def up(e: any) {
        d = drag.current;
        drag.current = None;
        dragging = False;
        if d is not None and d["mode"] == "node" and not d["moved"] {
            await open_detail(d["id"]);
        }
    }

    def zoom(factor: float) {
        s = max(0.35, min(3.0, view[2] * factor));
        cx = W / 2.0;
        cy = H / 2.0;
        view = [cx - (cx - view[0]) * s / view[2], cy - (cy - view[1]) * s / view[2], s];
    }

    async def focus(cid: str) {
        p = pos.get(cid, [W / 2.0, H / 2.0]);
        s = max(view[2], 1.2);
        view = [W / 2.0 - p[0] * s, H / 2.0 - p[1] * s, s];
        query = "";
        await open_detail(cid);
    }

    async def relayout {
        view = [0.0, 0.0, 1.0];
        await load(False);
    }

    async def suggest {
        suggesting = True;
        suggestions = None;
        action_error = "";
        try {
            s: Suggestions = await suggest_missing_links(course_id);
            suggestions = s;
        } except RemoteError as ex {
            suggestions = Suggestions(ok=False, error=ex.detail, items=[]);
        }
        suggesting = False;
    }

    async def accept(s: LinkSuggestion) {
        try {
            await add_link(course_id, s.source_id, s.target_id, s.kind);
            if suggestions is not None {
                suggestions = Suggestions(
                    ok=True,
                    error="",
                    items=[
                        x
                        for x in suggestions.items
                        if not (x.source_id == s.source_id and x.target_id == s.target_id)
                    ],
                );
            }
            await load(True);
            if selected != "" {
                await open_detail(selected);
            }
        } except RemoteError as ex {
            action_error = ex.detail;
        }
    }

    async def accept_all {
        items = suggestions.items if suggestions is not None else [];
        failed = 0;
        for s in items {
            try {
                await add_link(course_id, s.source_id, s.target_id, s.kind);
            } except RemoteError as ex {
                failed += 1;
            }
        }
        suggestions = None;
        if failed > 0 {
            action_error = str(failed) + " of the suggested links could not be added.";
        }
        await load(True);
        if selected != "" {
            await open_detail(selected);
        }
    }

    async def unlink(l: LinkedConcept) {
        try {
            if l.outgoing {
                await remove_link(course_id, selected, l.id);
            } else {
                await remove_link(course_id, l.id, selected);
            }
            await load(True);
            await open_detail(selected);
        } except RemoteError as ex {
            action_error = ex.detail;
        }
    }

    async def link_new(e: any) {
        e.preventDefault();
        if link_target == "" {
            action_error = "Choose a concept to link to.";
            return;
        }
        try {
            await add_link(course_id, selected, link_target, link_kind);
            await load(True);
            await open_detail(selected);
        } except RemoteError as ex {
            action_error = ex.detail;
        }
    }

    concepts = data.concepts if data is not None else [];
    links = data.links if data is not None else [];
    by_id = {k.id: k for k in concepts};
    matches = [
        k
        for k in concepts
        if query.strip() != "" and query.strip().lower() in k.name.lower()
    ][:6];
    near = {l.source for l in links if l.target == selected} | {
        l.target
        for l in links
        if l.source == selected
    };
    others = [k for k in concepts if k.id != selected];

    if loading {
        return <Spinner label="Loading your concept map…" />;
    }
    if error != "" {
        return <ErrorBox
            message={error}
            onRetry={lambda { load(False) }}
            title="Couldn't load the concept map"
        />;
    }
    if len(concepts) == 0 {
        return <EmptyState
            icon="🕸️"
            title="Your concept map is empty"
            text="Upload lecture notes and StudyGraph will pull out the key concepts and link them here."
        >
            <Link className="btn primary" to={"/course/" + course_id + "/notes"}>Upload notes</Link>
        </EmptyState>;
    }

    return <div className="map-wrap">
        <div className="card map-box">
            <svg
                ref={box}
                viewBox={"0 0 " + str(W) + " " + str(H)}
                className={"dragging" if dragging else ""}
                onPointerDown={down_bg}
                onPointerMove={move}
                onPointerUp={up}
                role="img"
                aria-label={"Concept map with " + str(len(concepts)) + " concepts"}
            >
                <defs>
                    <marker
                        id="arrow-prerequisite_of"
                        viewBox="0 0 10 10"
                        refX="9"
                        refY="5"
                        markerWidth="7"
                        markerHeight="7"
                        orient="auto"
                    ><path d="M0,0 L10,5 L0,10 z" fill="var(--accent)" /></marker>
                    <marker
                        id="arrow-part_of"
                        viewBox="0 0 10 10"
                        refX="9"
                        refY="5"
                        markerWidth="7"
                        markerHeight="7"
                        orient="auto"
                    ><path d="M0,0 L10,5 L0,10 z" fill="var(--learning)" /></marker>
                    <marker
                        id="arrow-related_to"
                        viewBox="0 0 10 10"
                        refX="9"
                        refY="5"
                        markerWidth="6"
                        markerHeight="6"
                        orient="auto"
                    ><path d="M0,0 L10,5 L0,10 z" fill="var(--muted)" /></marker>
                </defs>
                <g
                    transform={"translate(" + str(view[0]) + "," + str(view[1]) + ") scale(" + str(view[2]) + ")"}
                >
                    {[
                        <line
                            key={l.id}
                            className={"map-edge " + l.kind + (" hl" if l.source == selected or l.target == selected else "")}
                            x1={pos.get(l.source, [0.0, 0.0])[0]}
                            y1={pos.get(l.source, [0.0, 0.0])[1]}
                            x2={edge_end(pos.get(l.source, [0.0, 0.0]), pos.get(l.target, [0.0, 0.0]), radius(by_id[l.target].difficulty if l.target in by_id else "medium"))[0]}
                            y2={edge_end(pos.get(l.source, [0.0, 0.0]), pos.get(l.target, [0.0, 0.0]), radius(by_id[l.target].difficulty if l.target in by_id else "medium"))[1]}
                            markerEnd={"url(#arrow-" + l.kind + ")"}
                        />
                        for l in links
                        if l.source in pos and l.target in pos
                    ]}
                    {[
                        <g
                            key={k.id}
                            className={"map-node" + (" sel" if k.id == selected else "")}
                            transform={"translate(" + str(pos.get(k.id, [0.0, 0.0])[0]) + "," + str(pos.get(k.id, [0.0, 0.0])[1]) + ")"}
                            onPointerDown={lambda (e: any) { down_node(e, k.id); }}
                            opacity={1.0 if selected == "" or k.id == selected or k.id in near else 0.35}
                        >
                            <title>
                                {k.name
                                    + " · "
                                    + level_label(mastery_level(k.mastery, k.reviews))
                                    + " ("
                                    + pct(k.mastery)
                                    + ")"}
                            </title>
                            <circle
                                r={radius(k.difficulty)}
                                fill={level_color(mastery_level(k.mastery, k.reviews))}
                            />
                            <text y={radius(k.difficulty) + 14.0} textAnchor="middle">
                                {short(k.name)}
                            </text>
                        </g>
                        for k in concepts
                        if k.id in pos
                    ]}
                </g>
            </svg>
            <div className="map-tools">
                <div style={{"position": "relative"}}>
                    <input
                        className="input"
                        style={{"width": "190px", "padding": "0.35em 0.6em"}}
                        placeholder="Find a concept…"
                        value={query}
                        onInput={lambda (e: any) { query = e.target.value; }}
                        aria-label="Find a concept"
                    />
                    {<div
                        className="card"
                        style={{"position": "absolute", "top": "110%", "left": "0", "right": "0", "padding": "0.3rem", "zIndex": "5"}}
                    >
                        {[
                            <button
                                key={k.id}
                                className="btn ghost small block"
                                style={{"justifyContent": "flex-start"}}
                                onClick={lambda { focus(k.id) }}
                            >{k.name}</button>
                            for k in matches
                        ]}
                    </div>
                        if len(matches) > 0
                        else None}
                </div>
                <button
                    className="btn small"
                    onClick={lambda { zoom(1.25); }}
                    aria-label="Zoom in"
                >＋</button>
                <button
                    className="btn small"
                    onClick={lambda { zoom(0.8); }}
                    aria-label="Zoom out"
                >－</button>
                <button
                    className="btn small"
                    onClick={relayout}
                    title="Lay the map out again"
                >↺ Re-layout</button>
                <button className="btn small primary" onClick={suggest} disabled={suggesting}>{<span
                        className="spinner"
                    ></span>
                        if suggesting
                        else "✨"} Suggest missing links</button>
            </div>
            <div className="legend">
                <span><i style={{"background": "var(--weak)"}}></i>Weak</span>
                <span><i style={{"background": "var(--learning)"}}></i>Learning</span>
                <span><i style={{"background": "var(--strong)"}}></i>Strong</span>
                <span><i style={{"background": "var(--new)"}}></i>Not quizzed</span>
                <span className="muted">→ prerequisite · ⇢ part of · — related</span>
            </div>
        </div>
        <div className="stack">
            {<div className="card stack">
                <div className="row">
                    <b>✨ Suggested links</b>
                    <span className="spacer"></span>
                    {<button className="btn small" onClick={accept_all}>Add all</button>
                        if suggestions is not None and len(suggestions.items) > 1
                        else None}
                    <button
                        className="btn small ghost"
                        onClick={lambda { suggestions = None; }}
                        aria-label="Close suggestions"
                    >✕</button>
                </div>
                {<ErrorBox
                    message={suggestions.error if suggestions is not None else ""}
                    onRetry={suggest}
                    title="Couldn't suggest links"
                />
                    if suggestions is not None and not suggestions.ok
                    else None}
                {<p
                    className="muted small"
                >No missing links found: your map already covers the main connections.</p>
                    if suggestions is not None and suggestions.ok and len(suggestions.items) == 0
                    else None}
                {[
                    <div className="suggest" key={s.source_id + s.target_id}>
                        <div><b>{s.source}</b> <span className="kind">{kind_label(s.kind)}</span> <b
                            >{s.target}</b></div>
                        <div className="muted small">{s.why}</div>
                        <div className="row" style={{"marginTop": "0.4rem"}}>
                            <button
                                className="btn small primary"
                                onClick={lambda { accept(s) }}
                            >Add link</button>
                        </div>
                    </div>
                    for s in (suggestions.items if suggestions is not None else [])
                ]}
            </div>
                if suggestions is not None
                else None}
            {<Spinner label="Asking the AI for missing links…" /> if suggesting else None}
            {<ErrorBox message={action_error} title="That didn't work" />
                if action_error != ""
                else None}
            {<div className="card muted">
                <b style={{"color": "var(--text)"}}>
                    {str(len(concepts)) + " concepts · " + str(len(links)) + " links"}
                </b>
                <p
                    className="small"
                >Click a concept to see its definition, links, source notes and mastery. Drag concepts to rearrange them and drag the background to pan.</p>
            </div>
                if selected == ""
                else None}
            {<Spinner label="Loading concept…" /> if detail_loading and detail is None else None}
            {<ErrorBox
                message={detail_error}
                onRetry={lambda { open_detail(selected) }}
                title="Couldn't load this concept"
            />
                if detail_error != ""
                else None}
            {<ConceptPanel
                detail={detail}
                others={others}
                link_target={link_target}
                link_kind={link_kind}
                onPick={focus}
                onClose={lambda {
                    selected = "";
                    detail = None;
                }}
                onUnlink={unlink}
                onTarget={lambda (v: str) { link_target = v; }}
                onKind={lambda (v: str) { link_kind = v; }}
                onLink={link_new}
                course_id={course_id}
            />
                if detail is not None and selected != ""
                else None}
        </div>
    </div>;
}

impl edge_end(a: list[float], b: list[float], r: float) -> list[float] {
    dx = b[0] - a[0];
    dy = b[1] - a[1];
    d = math.sqrt(dx * dx + dy * dy);
    if d < 1.0 {
        return b;
    }
    return [b[0] - dx / d * (r + 3.0), b[1] - dy / d * (r + 3.0)];
}

impl ConceptPanel(
    detail: ConceptDetail | None,
    others: list[ConceptNode],
    link_target: str,
    link_kind: str,
    onPick: any,
    onClose: any,
    onUnlink: any,
    onTarget: any,
    onKind: any,
    onLink: any,
    course_id: str,
) -> JsxElement | None {
    if detail is None {
        return None;
    }
    k = detail.concept;
    level = mastery_level(k.mastery, k.reviews);
    return <div className="card detail stack">
        <div className="row">
            <h2 style={{"margin": "0"}}>{k.name}</h2>
            <span className="spacer"></span>
            <button
                className="btn small ghost"
                onClick={onClose}
                aria-label="Close details"
            >✕</button>
        </div>
        <div className="row wrap">
            <span className={level_badge(level)}>{level_label(level)}</span>
            <span className="badge">{k.difficulty}</span>
            <span className="muted small">
                {"Next review " + nice_date(k.due) if k.reviews > 0 else "Due for its first quiz"}
            </span>
        </div>
        <div className="mastery-row">
            <span className="small muted">Mastery</span>
            <div className="bar">
                <div style={{"width": pct(k.mastery), "background": level_color(level)}}></div>
            </div>
            <b className="small">{pct(k.mastery)}</b>
        </div>
        <p style={{"margin": "0"}}>
            {k.definition if k.definition != "" else "No definition was found in your notes."}
        </p>
        <div>
            <h4>Linked concepts</h4>
            {<p className="muted small">No links yet. Add one below or ask for suggestions.</p>
                if len(detail.linked) == 0
                else None}
            <ul className="link-list">
                {[
                    <li key={l.link_id}>
                        {<span className="kind">{"this is " + kind_label(l.kind)}</span>
                            if l.outgoing
                            else None}
                        <button
                            className="chip"
                            onClick={lambda { onPick(l.id) }}
                            style={{"borderColor": level_color(mastery_level(l.mastery, 1 if l.mastery > 0 else 0))}}
                        >{l.name}</button>
                        {<span className="kind">{"is " + kind_label(l.kind) + " this"}</span>
                            if not l.outgoing
                            else None}
                        <span className="spacer"></span>
                        <button
                            className="btn small ghost"
                            onClick={lambda { onUnlink(l) }}
                            aria-label={"Remove link to " + l.name}
                        >✕</button>
                    </li>
                    for l in detail.linked
                ]}
            </ul>
        </div>
        <form className="row wrap" onSubmit={onLink}>
            <select
                className="input"
                style={{"flex": "1", "minWidth": "120px"}}
                value={link_kind}
                onChange={lambda (e: any) { onKind(e.target.value); }}
                aria-label="Link type"
            >{[<option key={kk[0]} value={kk[0]}>{"is " + kk[1]}</option> for kk in KINDS]}</select>
            <select
                className="input"
                style={{"flex": "2", "minWidth": "140px"}}
                value={link_target}
                onChange={lambda (e: any) { onTarget(e.target.value); }}
                aria-label="Concept to link to"
            >
                <option value="">Choose a concept…</option>
                {[<option key={o.id} value={o.id}>{o.name}</option> for o in others]}
            </select>
            <button className="btn small" type="submit">Add link</button>
        </form>
        <div>
            <h4>Source notes</h4>
            <div className="chips">
                {[
                    <Link key={n.id} className="chip" to={"/course/" + course_id + "/notes"}>
                        {"📄 " + n.title}
                    </Link>
                    for n in detail.notes
                ]}
            </div>
        </div>
    </div>;
}
