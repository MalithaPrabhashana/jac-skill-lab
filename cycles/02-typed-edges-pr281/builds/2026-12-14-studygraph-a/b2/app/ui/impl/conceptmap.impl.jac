impl band_label(band: str) -> str {
    return {"weak": "Weak", "learning": "Learning", "strong": "Strong"}.get(band, band);
}

impl css_var(name: str, fallback: str) -> str {
    got = str(getComputedStyle(document.documentElement).getPropertyValue(name)).strip();
    return got if got != "" else fallback;
}

impl graph_elements(cmap: ConceptGraph) -> list[dict[str, any]] {
    out: list[dict[str, any]] = [];
    for c in cmap.concepts {
        size = 26 + min(len(c.sources), 4) * 6;
        out.append({
            "group": "nodes",
            "data": {
                "id": c.id,
                "label": c.name,
                "color": BAND_COLORS.get(c.band, "#e5484d"),
                "size": size,
                "fresh": "yes" if c.reviews == 0 else "no",
            },
        });
    }
    for l in cmap.links {
        out.append({
            "group": "edges",
            "data": {"id": l.id, "source": l.source, "target": l.target, "kind": l.kind},
        });
    }
    return out;
}

impl graph_style -> list[dict[str, any]] {
    text = css_var("--text", "#1c2030");
    bg = css_var("--bg", "#f6f7fb");
    line = css_var("--muted", "#646b82");
    accent = css_var("--primary", "#4f5bd5");
    return [
        {
            "selector": "node",
            "style": {
                "background-color": "data(color)",
                "width": "data(size)",
                "height": "data(size)",
                "label": "data(label)",
                "color": text,
                "font-size": 11,
                "font-weight": 600,
                "text-valign": "bottom",
                "text-margin-y": 5,
                "text-wrap": "wrap",
                "text-max-width": 110,
                "text-background-color": bg,
                "text-background-opacity": 0.75,
                "text-background-padding": 2,
                "border-width": 2,
                "border-color": bg,
            },
        },
        {
            "selector": "node[fresh = 'yes']",
            "style": {"border-style": "dashed", "border-color": line},
        },
        {
            "selector": "node:selected",
            "style": {"border-width": 4, "border-color": accent, "border-style": "solid"},
        },
        {"selector": "node.faded", "style": {"opacity": 0.25}},
        {
            "selector": "edge",
            "style": {
                "width": 1.6,
                "line-color": line,
                "target-arrow-color": line,
                "curve-style": "bezier",
                "opacity": 0.65,
            },
        },
        {"selector": "edge[kind = 'prerequisite_of']", "style": {"target-arrow-shape": "triangle"}},
        {
            "selector": "edge[kind = 'part_of']",
            "style": {"line-style": "dashed", "target-arrow-shape": "diamond"},
        },
        {"selector": "edge[kind = 'related_to']", "style": {"line-style": "dotted"}},
        {
            "selector": "edge.near",
            "style": {
                "line-color": accent,
                "target-arrow-color": accent,
                "opacity": 1,
                "width": 2.4,
            },
        },
        {"selector": "edge.faded", "style": {"opacity": 0.12}},
    ];
}

impl MasteryBar(mastery: float, band: str) -> JsxElement {
    pct = int(round(mastery * 100.0));
    return <div className="mastery">
        <div className="mastery-track">
            <div className={"mastery-fill band-" + band} style={{"width": f"{pct}%"}}></div>
        </div>
        <span className={"mastery-label band-text-" + band}>{pct}% · {band_label(band)}</span>
    </div>;
}

impl ConceptMapTab(courseId: str) -> JsxElement {
    has cmap: ConceptGraph | None = None;
    has loading: bool = True;
    has error: str = "";
    has selectedId: str = "";
    has query: str = "";
    has suggesting: bool = False;
    has suggestError: str = "";
    has suggestions: list[LinkSuggestion] = [];
    has suggestedOnce: bool = False;
    has adding: str = "";
    has box: Ref[any] = Ref(None);
    has cy: Ref[any] = Ref(None);

    async def load {
        error = "";
        try {
            cmap = await get_graph(courseId);
        } except RemoteError as e {
            error = error_text(e);
        }
        loading = False;
    }

    async can with [courseId] entry {
        loading = True;
        selectedId = "";
        suggestions = [];
        suggestedOnce = False;
        await load();
    }

    can with [cmap] entry {
        if box.current is None or cmap is None {
            return;
        }
        if cy.current is not None {
            cy.current.destroy();
            cy.current = None;
        }
        make: any = cytoscape;
        made: any = make({
            "container": box.current,
            "elements": graph_elements(cmap),
            "style": graph_style(),
            "layout": {
                "name": "cose",
                "animate": False,
                "padding": 30,
                "nodeRepulsion": 22000,
                "nodeOverlap": 24,
                "componentSpacing": 80,
                "idealEdgeLength": 110,
            },
            "minZoom": 0.2,
            "maxZoom": 3,
            "wheelSensitivity": 0.3,
        });
        made.on("tap", "node", lambda (evt: any) { selectedId = str(evt.target.id()); });
        made.on(
            "tap",
            lambda (evt: any) {
                if evt.target is made {
                    selectedId = "";
                }
            },
        );
        cy.current = made;
    }

    has restyle: Ref[any] = Ref(None);

    can with entry {
        restyle.current = lambda {
            if cy.current is not None {
                cy.current.style(graph_style());
            }
        };
        window.addEventListener("studygraph:theme", restyle.current);
    }

    can with exit {
        window.removeEventListener("studygraph:theme", restyle.current);
    }

    can with exit {
        if cy.current is not None {
            cy.current.destroy();
            cy.current = None;
        }
    }

    can with [selectedId, cmap] entry {
        if cy.current is None {
            return;
        }
        c: any = cy.current;
        c.elements().removeClass("faded near");
        c.nodes().unselect();
        if selectedId == "" {
            return;
        }
        picked: any = c.getElementById(selectedId);
        if picked.length == 0 {
            return;
        }
        picked.select();
        around: any = picked.closedNeighborhood();
        c.elements().difference(around).addClass("faded");
        picked.connectedEdges().addClass("near");
        c.animate({"center": {"eles": picked}, "duration": 250});
    }

    can with [query, cmap] entry {
        if cy.current is None {
            return;
        }
        c: any = cy.current;
        needle = query.strip().lower();
        if needle == "" {
            return;
        }
        hits = [k for k in (cmap.concepts if cmap is not None else []) if needle in k.name.lower()];
        if len(hits) > 0 {
            selectedId = hits[0].id;
        }
    }

    def fit {
        if cy.current is not None {
            cy.current.fit(None, 30);
        }
    }

    async def ask_suggestions {
        suggesting = True;
        suggestError = "";
        try {
            suggestions = await suggest_missing_links(courseId);
            suggestedOnce = True;
        } except RemoteError as e {
            suggestError = error_text(e);
        }
        suggesting = False;
    }

    async def accept(s: LinkSuggestion) {
        adding = s.source + s.target;
        try {
            await add_link(courseId, s.source, s.target, s.kind, s.reason);
            suggestions = [
                x
                for x in suggestions
                if not (x.source == s.source and x.target == s.target)
            ];
            await load();
        } except RemoteError as e {
            suggestError = error_text(e);
        }
        adding = "";
    }

    async def accept_all {
        adding = "all";
        for s in suggestions {
            try {
                await add_link(courseId, s.source, s.target, s.kind, s.reason);
            } except RemoteError as e {
                suggestError = error_text(e);
            }
        }
        suggestions = [];
        adding = "";
        await load();
    }

    def dismiss(s: LinkSuggestion) {
        suggestions = [
            x
            for x in suggestions
            if not (x.source == s.source and x.target == s.target)
        ];
    }

    async def unlink(link_id: str) {
        try {
            await remove_link(courseId, link_id);
            await load();
        } except RemoteError as e {
            error = error_text(e);
        }
    }

    if loading {
        return <div className="center pad"><Spinner label="Loading the concept map" /></div>;
    }
    if cmap is None {
        return <ErrorBox message={error or "Could not load the concept map."} onRetry={load} />;
    }
    concepts = cmap.concepts;
    if len(concepts) == 0 {
        return <EmptyState
            icon="🕸"
            title="No concepts yet"
            text="Upload your first notes to get started. Concepts are pulled out of your notes automatically and linked into a map here."
        >
            <Link className="btn btn-primary" to={f"/course/{courseId}/notes"}>Go to Notes</Link>
        </EmptyState>;
    }
    names = {k.id: k.name for k in concepts};
    chosen = [k for k in concepts if k.id == selectedId];
    detail: ConceptInfo | None = chosen[0] if len(chosen) > 0 else None;
    related = [
        l
        for l in cmap.links
        if detail is not None and (l.source == detail.id or l.target == detail.id)
    ];
    weak = len([k for k in concepts if k.band == "weak"]);
    learning = len([k for k in concepts if k.band == "learning"]);
    strong = len([k for k in concepts if k.band == "strong"]);

    return <div className="map-tab">
        <ErrorBox message={error} onRetry={load} />
        <div className="map-toolbar">
            <input
                className="map-search"
                type="search"
                value={query}
                placeholder="Find a concept..."
                onInput={lambda (e: any) { query = e.target.value; }}
            />
            <div className="legend">
                <span className="legend-item"><i className="dot band-weak"></i>Weak {weak}</span>
                <span className="legend-item"><i
                        className="dot band-learning"
                    ></i>Learning {learning}</span>
                <span className="legend-item"><i
                        className="dot band-strong"
                    ></i>Strong {strong}</span>
            </div>
            <div className="row gap-s">
                <button className="btn btn-small" onClick={fit}>Fit</button>
                <button
                    className="btn btn-primary btn-small"
                    disabled={suggesting}
                    onClick={ask_suggestions}
                >
                    {<Spinner label="Thinking..." /> if suggesting else "✦ Suggest missing links"}
                </button>
            </div>
        </div>
        <ErrorBox message={suggestError} onRetry={ask_suggestions} />
        {<div className="card suggestions">
            <div className="row space-between">
                <strong>Suggested links</strong>
                {<button
                    className="btn btn-small"
                    disabled={adding != ""}
                    onClick={accept_all}
                >Add all</button>
                    if len(suggestions) > 1
                    else None}
            </div>
            {<p
                className="muted small"
            >No missing links found: your map already connects these concepts well.</p>
                if len(suggestions) == 0
                else None}
            <ul>
                {[
                    <li key={s.source + s.target} className="suggestion">
                        <div>
                            <strong>{s.source_name}</strong>
                            <span className={"kind-pill kind-" + s.kind}>
                                {KIND_LABELS.get(s.kind, s.kind)}
                            </span>
                            <strong>{s.target_name}</strong>
                            <div className="muted small">{s.reason}</div>
                        </div>
                        <div className="row gap-s">
                            <button
                                className="btn btn-small btn-primary"
                                disabled={adding != ""}
                                onClick={lambda { accept(s) }}
                            >Add</button>
                            <button
                                className="btn btn-small btn-ghost"
                                onClick={lambda { dismiss(s); }}
                            >Dismiss</button>
                        </div>
                    </li>
                    for s in suggestions
                ]}
            </ul>
        </div>
            if suggestedOnce
            else None}
        <div className="map-layout">
            <div className="card map-canvas-wrap">
                <div className="map-canvas" ref={box}></div>
                <div className="map-hint muted small">
                    Click a concept for details · scroll to zoom · drag to move · dashed ring = not quizzed yet
                    <span
                        className="edge-legend"
                    >→ prerequisite · ⇢ part of · ⋯ related</span></div>
            </div>
            <aside className="card concept-panel">
                {<div className="concept-detail">
                    <div className="row space-between">
                        <h3>{detail.name}</h3>
                        <button
                            className="icon-btn"
                            aria-label="Close"
                            onClick={lambda { selectedId = ""; }}
                        >✕</button>
                    </div>
                    <div className="row gap-s wrap">
                        <span className={"badge diff-" + detail.difficulty}>
                            {detail.difficulty.capitalize()}
                        </span>
                        {<span className="badge">Not quizzed yet</span>
                            if detail.reviews == 0
                            else <span className="badge">{f"Reviewed {detail.reviews}×"}</span>}
                        {<span className="badge">Next review {fmt_date(detail.next_review)}</span>
                            if detail.next_review > 0.0
                            else None}
                    </div>
                    <p>{detail.definition}</p>
                    <MasteryBar mastery={detail.mastery} band={detail.band} />
                    <h4>Linked concepts</h4>
                    {<p className="muted small">No links yet.</p> if len(related) == 0 else None}
                    <ul className="link-list">
                        {[
                            <li key={l.id}>
                                {<span className="muted small">this is</span>
                                    if l.source == detail.id
                                    else None}
                                {<span className={"kind-pill kind-" + l.kind}>
                                    {KIND_LABELS.get(l.kind, l.kind)}
                                </span>
                                    if l.source == detail.id
                                    else None}
                                <button
                                    className="link-btn"
                                    onClick={lambda { selectedId = l.target if l.source == detail.id else l.source; }}
                                >
                                    {names.get(
                                        l.target if l.source == detail.id else l.source, "?"
                                    )}
                                </button>
                                {<span className="muted small">is</span>
                                    if l.target == detail.id
                                    else None}
                                {<span className={"kind-pill kind-" + l.kind}>
                                    {KIND_LABELS.get(l.kind, l.kind) + " this"}
                                </span>
                                    if l.target == detail.id
                                    else None}
                                <button
                                    className="icon-btn small-x"
                                    title="Remove link"
                                    aria-label="Remove link"
                                    onClick={lambda { unlink(l.id) }}
                                >✕</button>
                            </li>
                            for l in related
                        ]}
                    </ul>
                    <h4>Source notes</h4>
                    <ul className="source-list">
                        {[<li key={n.id}>📄 {n.title}</li> for n in detail.sources]}
                    </ul>
                </div>
                    if detail is not None
                    else <div className="concept-detail muted">
                        <h3>{len(concepts)} concepts · {len(cmap.links)} links</h3>
                        <p
                        >Select a concept in the map to see its definition, linked concepts, source notes and mastery.</p>
                        <div className="concept-chips">
                            {[
                                <button
                                    key={k.id}
                                    className={"chip chip-" + k.band}
                                    onClick={lambda { selectedId = k.id; }}
                                >{k.name}</button>
                                for k in sorted(
                                    concepts, key=lambda (x: ConceptInfo) -> float { x.mastery }
                                )
                            ]}
                        </div>
                    </div>}
            </aside>
        </div>
    </div>;
}
