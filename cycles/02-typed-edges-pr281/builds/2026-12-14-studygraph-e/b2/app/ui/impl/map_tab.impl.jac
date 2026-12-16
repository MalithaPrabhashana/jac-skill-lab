impl kind_label(kind: str) -> str {
    return KIND_LABEL.get(kind, kind.replace("_", " "));
}

impl level_label(level: str) -> str {
    if level == "new" {
        return "Not quizzed yet";
    }
    if level == "weak" {
        return "Weak";
    }
    if level == "learning" {
        return "Learning";
    }
    return "Strong";
}

impl tone_of(c: ConceptView) -> str {
    if c.reviews == 0 or c.mastery < 0.4 {
        return "weak";
    }
    if c.mastery < 0.75 {
        return "learning";
    }
    return "strong";
}

impl due_label(due: float, reviews: int) -> str {
    if reviews == 0 {
        return "Due now (never reviewed)";
    }
    secs = due - Date.now() / 1000.0;
    if secs <= 0.0 {
        return "Due now";
    }
    if secs < 3600.0 {
        return "In " + str(int(secs / 60.0) + 1) + " min";
    }
    if secs < 86400.0 {
        return "In " + str(int(secs / 3600.0) + 1) + " h";
    }
    return "In " + str(int(secs / 86400.0 + 0.5)) + " days";
}

impl css_var(name: str) -> str {
    v: str = window.getComputedStyle(document.documentElement).getPropertyValue(name);
    return v.strip();
}

impl graph_style -> list[dict[str, any]] {
    text = css_var("--text");
    bg = css_var("--bg");
    muted = css_var("--muted");
    primary = css_var("--primary");
    return [
        {
            "selector": "node",
            "style": {
                "label": "data(label)",
                "color": text,
                "font-size": 11,
                "font-weight": 600,
                "text-valign": "bottom",
                "text-margin-y": 5,
                "text-wrap": "wrap",
                "text-max-width": 110,
                "text-outline-color": bg,
                "text-outline-width": 2,
                "width": "data(size)",
                "height": "data(size)",
                "border-width": 2,
                "border-color": bg,
            },
        },
        {"selector": "node.weak", "style": {"background-color": css_var("--weak")}},
        {"selector": "node.learning", "style": {"background-color": css_var("--learning")}},
        {"selector": "node.strong", "style": {"background-color": css_var("--strong")}},
        {
            "selector": "node.new",
            "style": {
                "border-style": "dashed",
                "border-color": css_var("--weak"),
                "border-width": 3,
                "background-opacity": 0.55,
            },
        },
        {
            "selector": "node.sel",
            "style": {"border-color": primary, "border-width": 5, "border-style": "solid"},
        },
        {"selector": "node.dim", "style": {"opacity": 0.25}},
        {
            "selector": "edge",
            "style": {
                "width": 1.6,
                "curve-style": "bezier",
                "line-color": muted,
                "target-arrow-color": muted,
                "arrow-scale": 0.9,
                "opacity": 0.75,
            },
        },
        {
            "selector": "edge.prerequisite_of",
            "style": {
                "target-arrow-shape": "triangle",
                "line-color": primary,
                "target-arrow-color": primary,
            },
        },
        {
            "selector": "edge.part_of",
            "style": {"target-arrow-shape": "triangle-backcurve", "line-style": "dashed"},
        },
        {"selector": "edge.related_to", "style": {"line-style": "dotted"}},
        {"selector": "edge.near", "style": {"width": 3, "opacity": 1}},
        {"selector": "edge.dim", "style": {"opacity": 0.12}},
    ];
}

impl elements_of(m: MapView) -> list[dict[str, any]] {
    degree: dict[str, int] = {};
    for l in m.links {
        degree[l.source] = degree.get(l.source, 0) + 1;
        degree[l.target] = degree.get(l.target, 0) + 1;
    }
    out: list[dict[str, any]] = [];
    for c in m.concepts {
        size = 22 + 5 * min(degree.get(c.id, 0), 7);
        cls = tone_of(c) + (" new" if c.reviews == 0 else "");
        out.append({"data": {"id": c.id, "label": c.name, "size": size}, "classes": cls});
    }
    i = 0;
    for l in m.links {
        i += 1;
        out.append({
            "data": {"id": "e" + str(i), "source": l.source, "target": l.target},
            "classes": l.kind,
        });
    }
    return out;
}

impl MapTab(course_id: str, onChanged: Callable[[], any]) -> JsxElement {
    has data: MapView | None = None;
    has loading: bool = True;
    has error: str = "";
    has selected: str = "";
    has detail: ConceptDetail | None = None;
    has detailError: str = "";
    has detailLoading: bool = False;
    has suggestions: list[LinkSuggestion] = [];
    has suggesting: bool = False;
    has suggestError: str = "";
    has suggestedOnce: bool = False;
    has query: str = "";
    has box: Ref[any] = Ref(None);
    has cyRef: Ref[any] = Ref(None);
    has observer: Ref[any] = Ref(None);

    async def load {
        error = "";
        try {
            got: MapView = await concept_map(course_id);
            data = got;
        } except Exception as e {
            error = message_of(e);
        }
        loading = False;
    }

    async can with [course_id] entry {
        loading = True;
        await load();
    }

    async def pick(cid: str) {
        selected = cid;
        if cid == "" {
            detail = None;
            return;
        }
        detailLoading = True;
        detailError = "";
        try {
            got: ConceptDetail = await concept_detail(course_id, cid);
            detail = got;
        } except Exception as e {
            detailError = message_of(e);
        }
        detailLoading = False;
    }

    def focus_node(cid: str) {
        cy: any = cyRef.current;
        if cy {
            n: any = cy.getElementById(cid);
            if n.length > 0 {
                cy.animate({"center": {"eles": n}, "zoom": max(cy.zoom(), 1.1)}, {"duration": 300});
            }
        }
    }

    can with [data] entry {
        if data is None or box.current is None or len(data.concepts) == 0 {
            return;
        }
        make: any = cytoscape;
        old: any = cyRef.current;
        if old {
            old.destroy();
        }
        cy: any = make({
            "container": box.current,
            "elements": elements_of(data),
            "style": graph_style(),
            "layout": {
                "name": "cose",
                "animate": False,
                "nodeRepulsion": 9000,
                "idealEdgeLength": 90,
                "padding": 30,
                "randomize": True,
            },
            "minZoom": 0.2,
            "maxZoom": 3,
            "wheelSensitivity": 0.3,
        });
        cy.on("tap", "node", lambda (evt: any) -> any { pick(str(evt.target.id())) });
        cy.on("tap", lambda (evt: any) -> any { pick("") if evt.target == cy else None });
        cyRef.current = cy;
        if observer.current {
            observer.current.disconnect();
        }
        obs: any = new(MutationObserver, lambda { cy.style(graph_style()); });
        obs.observe(
            document.documentElement, {"attributes": True, "attributeFilter": ["data-theme"]}
        );
        observer.current = obs;
    }

    can with exit {
        cy: any = cyRef.current;
        if cy {
            cy.destroy();
        }
        if observer.current {
            observer.current.disconnect();
        }
    }

    can with [selected] entry {
        cy: any = cyRef.current;
        if not cy {
            return;
        }
        cy.elements().removeClass("sel dim near");
        if selected != "" {
            n: any = cy.getElementById(selected);
            if n.length > 0 {
                n.addClass("sel");
                hood: any = n.closedNeighborhood();
                cy.elements().difference(hood).addClass("dim");
                n.connectedEdges().addClass("near");
            }
        }
    }

    can with [query] entry {
        cy: any = cyRef.current;
        if not cy or query.strip() == "" {
            return;
        }
        q = query.strip().lower();
        hit: any = cy.nodes().filter(lambda (n: any) -> bool { q in str(n.data("label")).lower() });
        if hit.length > 0 {
            cy.animate({"fit": {"eles": hit, "padding": 80}}, {"duration": 300});
        }
    }

    async def suggest {
        suggesting = True;
        suggestError = "";
        try {
            got: list[LinkSuggestion] = await suggest_links(course_id);
            suggestions = got;
            suggestedOnce = True;
        } except Exception as e {
            suggestError = message_of(e);
        }
        suggesting = False;
    }

    async def accept(s: LinkSuggestion) {
        try {
            got: MapView = await add_link(course_id, s.source_id, s.target_id, s.kind);
            suggestions = [
                x
                for x in suggestions
                if not (x.source_id == s.source_id and x.target_id == s.target_id)
            ];
            data = got;
        } except Exception as e {
            suggestError = message_of(e);
        }
    }

    async def accept_all {
        latest: MapView | None = None;
        try {
            for s in suggestions {
                got: MapView = await add_link(course_id, s.source_id, s.target_id, s.kind);
                latest = got;
            }
            suggestions = [];
            if latest is not None {
                data = latest;
            }
        } except Exception as e {
            suggestError = message_of(e);
        }
    }

    def fit {
        cy: any = cyRef.current;
        if cy {
            cy.animate({"fit": {"padding": 30}}, {"duration": 300});
        }
    }

    if loading {
        return <Spinner label="Loading the concept map…" />;
    }
    if error != "" {
        return <ErrorBox message={error} onRetry={lambda { load() }} />;
    }
    if data is None or len(data.concepts) == 0 {
        return <EmptyState
            icon="🕸"
            title="No concepts yet"
            text="Upload your first notes in the Notes tab. StudyGraph extracts the key concepts and links them into a map here."
        />;
    }

    concept_count = len(data.concepts);
    link_count = len(data.links);

    return <div className="map-tab">
        <div className="map-toolbar">
            <input
                className="map-search"
                placeholder="Find a concept…"
                value={query}
                onInput={lambda (e: any) { query = e.target.value; }}
                aria-label="Find a concept"
            />
            <span className="muted small">{count(concept_count, "concept")} · {count(
                    link_count, "link"
                )}</span>
            <div className="toolbar-right">
                <button className="btn btn-small" onClick={lambda { fit(); }}>Fit</button>
                <button
                    className="btn btn-primary btn-small"
                    onClick={suggest}
                    disabled={suggesting}
                >{"Thinking…" if suggesting else "✨ Suggest missing links"}</button>
            </div>
        </div>
        <div className="legend small">
            <span><i className="sw weak" /> Weak</span>
            <span><i className="sw learning" /> Learning</span>
            <span><i className="sw strong" /> Strong</span>
            <span><i className="sw new" /> Not quizzed yet</span>
            <span className="legend-line prereq">→ prerequisite of</span>
            <span className="legend-line partof">⇢ part of</span>
            <span className="legend-line related">··· related to</span>
        </div>
        {<ErrorBox message={suggestError} onRetry={lambda { suggest() }} />
            if suggestError != ""
            else None}
        {<div className="suggest-card card">
            <div className="row-between">
                <strong>Suggested links</strong>
                <div className="row-end">
                    <button
                        className="btn btn-small btn-primary"
                        onClick={accept_all}
                    >Add all</button>
                    <button
                        className="btn btn-small btn-ghost"
                        onClick={lambda { suggestions = []; }}
                    >Dismiss</button>
                </div>
            </div>
            <ul className="suggest-list">
                {[
                    <li key={s.source_id + s.target_id}>
                        <div><strong>{s.source}</strong> <span className="kind">
                                {kind_label(s.kind)}
                            </span> <strong>{s.target}</strong><div className="muted small">
                                {s.reason}
                            </div></div>
                        <button
                            className="btn btn-small"
                            onClick={lambda { accept(s) }}
                        >Add</button>
                    </li>
                    for s in suggestions
                ]}
            </ul>
        </div>
            if len(suggestions) > 0
            else None}
        {<div
            className="muted small suggest-none"
        >No new links to suggest: the map already covers the relationships in your notes.</div>
            if suggestedOnce and len(suggestions) == 0 and not suggesting and suggestError == ""
            else None}
        <div className="map-layout">
            <div className="map-canvas card" ref={box} role="img" aria-label="Concept map" />
            <aside className="concept-panel card">
                {<div className="panel-empty muted"><div className="empty-icon">👆</div>
                    Click a concept to see its definition, linked concepts, source notes and mastery.
                </div>
                    if selected == ""
                    else None}
                {<Spinner label="Loading concept…" /> if selected != "" and detailLoading else None}
                {<ErrorBox message={detailError} onRetry={lambda { pick(selected) }} />
                    if selected != "" and detailError != ""
                    else None}
                {<ConceptPanel
                    detail={detail}
                    onPick={lambda (cid: str) -> any {
                        focus_node(cid);
                        return pick(cid);
                    }}
                />
                    if selected != ""
                        and not detailLoading
                        and detail is not None
                        and detailError == ""
                    else None}
            </aside>
        </div>
    </div>;
}

impl ConceptPanel(detail: ConceptDetail, onPick: Callable[[str], any]) -> JsxElement {
    c = detail.concept;
    pct = int(c.mastery * 100);
    return <div className="concept-detail">
        <div className={"level-chip " + tone_of(c)}>{level_label(c.level)}</div>
        <h2>{c.name}</h2>
        <p>{c.definition}</p>
        <dl className="facts">
            <div><dt>Mastery</dt><dd>{pct}%</dd></div>
            <div><dt>Difficulty</dt><dd className="cap">{c.difficulty}</dd></div>
            <div><dt>Reviews</dt><dd>{c.reviews}</dd></div>
            <div><dt>Next review</dt><dd>{due_label(c.due, c.reviews)}</dd></div>
        </dl>
        <div className="bar">
            <div
                className={"bar-fill tone-" + tone_of(c)}
                style={{"width": str(max(pct, 2)) + "%"}}
            />
        </div>
        <h3>Linked concepts</h3>
        {<p className="muted small">No links yet. Try “Suggest missing links”.</p>
            if len(detail.linked) == 0
            else None}
        <ul className="linked">
            {[
                <li key={l.id + l.kind + str(l.outgoing)}>
                    {<span className="muted small">{"→ " + kind_label(l.kind)}</span>
                        if l.outgoing
                        else None}
                    <button className="link-btn" onClick={lambda { onPick(l.id); }}>
                        {l.name}
                    </button>
                    {<span className="muted small">{"is " + kind_label(l.kind) + " this"}</span>
                        if not l.outgoing
                        else None}
                </li>
                for l in detail.linked
            ]}
        </ul>
        <h3>Source notes</h3>
        <ul className="sources">{[<li key={n.id}>📝 {n.title}</li> for n in detail.notes]}</ul>
    </div>;
}
