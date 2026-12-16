impl css_var(name: str) -> str {
    v: any = window.getComputedStyle(document.documentElement).getPropertyValue(name);
    return str(v).strip();
}

impl map_style -> list[dict[str, any]] {
    text = css_var("--text");
    surface = css_var("--surface");
    muted = css_var("--muted");
    accent = css_var("--accent");
    return [
        {
            "selector": "node",
            "style": {
                "background-color": "data(color)",
                "label": "data(label)",
                "color": text,
                "font-size": "11px",
                "font-weight": "600",
                "text-valign": "bottom",
                "text-margin-y": "5px",
                "text-wrap": "wrap",
                "text-max-width": "110px",
                "text-outline-color": surface,
                "text-outline-width": "2px",
                "width": "data(size)",
                "height": "data(size)",
                "border-width": "3px",
                "border-color": surface,
                "transition-property": "border-color, border-width",
                "transition-duration": "0.15s",
            },
        },
        {"selector": "node:selected", "style": {"border-color": accent, "border-width": "5px"}},
        {"selector": "node.faded", "style": {"opacity": 0.25}},
        {"selector": "edge.faded", "style": {"opacity": 0.12}},
        {
            "selector": "edge",
            "style": {
                "width": 1.6,
                "line-color": muted,
                "target-arrow-color": muted,
                "curve-style": "bezier",
                "opacity": 0.65,
                "arrow-scale": 0.9,
            },
        },
        {
            "selector": "edge[kind = 'prerequisite_of']",
            "style": {"target-arrow-shape": "triangle", "line-style": "solid"},
        },
        {
            "selector": "edge[kind = 'part_of']",
            "style": {"target-arrow-shape": "triangle-tee", "line-style": "dashed"},
        },
        {
            "selector": "edge[kind = 'related_to']",
            "style": {"target-arrow-shape": "none", "line-style": "dotted"},
        },
        {
            "selector": "edge.near",
            "style": {
                "label": "data(label)",
                "font-size": "9px",
                "color": muted,
                "text-rotation": "autorotate",
                "text-background-color": surface,
                "text-background-opacity": 1,
                "text-background-padding": "2px",
                "opacity": 1,
                "width": 2.4,
                "line-color": accent,
                "target-arrow-color": accent,
            },
        },
    ];
}

impl map_elements(g: GraphData) -> list[dict[str, any]] {
    deg: dict[str, int] = {};
    for l in g.links {
        deg[l.source] = deg.get(l.source, 0) + 1;
        deg[l.target] = deg.get(l.target, 0) + 1;
    }
    out: list[dict[str, any]] = [];
    for c in g.concepts {
        d = deg.get(c.id, 0);
        out.append({
            "group": "nodes",
            "data": {
                "id": c.id,
                "label": c.name,
                "color": band_color_hex(band(c.mastery, c.reviews)),
                "size": 26 + min(d, 8) * 4,
            },
        });
    }
    for (i, l) in enumerate(g.links) {
        out.append({
            "group": "edges",
            "data": {
                "id": "e" + str(i),
                "source": l.source,
                "target": l.target,
                "kind": l.kind,
                "label": KIND_LABEL.get(l.kind, l.kind),
            },
        });
    }
    return out;
}

impl band_color_hex(b: str) -> str {
    return css_var("--" + b);
}

impl ConceptPanel(courseId: str, detail: ConceptDetail, onPick: any, onClose: any) -> JsxElement {
    c = detail.concept;
    b = band(c.mastery, c.reviews);
    return <div className="card side-panel">
        <div className="row">
            <MasteryBadge mastery={c.mastery} reviews={c.reviews} />
            <span className="badge">{c.difficulty.capitalize()}</span>
            <span className="spacer" />
            <button
                className="btn ghost icon"
                aria-label="Close concept"
                onClick={lambda { onClose(); }}
            ><Icon name="x" size={16} /></button>
        </div>
        <h2 className="concept-title">{c.name}</h2>
        <p style={{"margin": "0 0 12px"}}>
            {c.definition if c.definition != "" else "No definition yet."}
        </p>
        <Meter value={c.mastery} color={band_color(b)} />
        <div className="row small muted" style={{"marginTop": "6px"}}>
            <span>Mastery {pct(c.mastery)}</span>
            <span className="spacer" />
            <span>{due_text(c.due)}</span>
        </div>
        <div className="muted small" style={{"marginTop": "4px"}}>
            {"Reviewed " + str(c.reviews) + (" time" if c.reviews == 1 else " times")
                if c.reviews > 0
                else "Not quizzed yet"}
        </div>
        <div className="section-label">Linked concepts ({len(detail.linked)})</div>
        {<p className="muted small">No links yet. Try “Suggest missing links”.</p>
            if len(detail.linked) == 0
            else None}
        {[
            <div
                key={l.id + l.kind + str(l.outgoing)}
                className="linked-row"
                role="button"
                tabIndex={0}
                onClick={lambda { onPick(l.id); }}
                onKeyDown={lambda (e: any) {
                    if e.key == "Enter" {
                        onPick(l.id);
                    }
                }}
            >
                <span
                    className="course-dot"
                    style={{"background": band_color(band(l.mastery, 1 if l.mastery > 0 else 0))}}
                />
                <span style={{"flex": "1", "minWidth": "0"}}>
                    <span className="muted small">
                        {(c.name + " is " + KIND_LABEL.get(l.kind, l.kind))
                            if l.outgoing
                            else ("is " + KIND_LABEL.get(l.kind, l.kind) + " " + c.name)}
                    </span>
                    <br />
                    <strong>{l.name}</strong>
                </span>
                <Icon name="arrow" size={14} />
            </div>
            for l in detail.linked
        ]}
        <div className="section-label">Source notes</div>
        <div className="chips">
            {[
                <span key={s.id} className="chip"><Icon name="notes" size={12} />{s.title}</span>
                for s in c.sources
            ]}
        </div>
        {<div>
            <div className="section-label">From your notes</div>
            <div className="quote">{"…" + detail.excerpt.strip() + "…"}</div>
        </div>
            if detail.excerpt != ""
            else None}
    </div>;
}

impl MapTab(courseId: str) -> JsxElement {
    has gdata: GraphData | None = None;
    has loading: bool = True;
    has problem: str = "";
    has selected: str = "";
    has detail: ConceptDetail | None = None;
    has detailProblem: str = "";
    has suggestions: list[LinkSuggestion] = [];
    has showSuggest: bool = False;
    has suggesting: bool = False;
    has suggestProblem: str = "";
    has search: str = "";
    has toast: str = "";
    has box: Ref[any] = Ref(None);
    has cy: Ref[any] = Ref(None);
    has onTheme: Ref[any] = Ref(None);

    async def load {
        problem = "";
        try {
            gdata = await get_graph(courseId);
        } except Exception as e {
            problem = err_text(e);
        }
        loading = False;
    }

    async def select(cid: str) {
        selected = cid;
        detailProblem = "";
        showSuggest = False;
        if cy.current is not None {
            cy.current.elements().removeClass("faded near");
            cy.current.nodes().unselect();
            picked: any = cy.current.getElementById(cid);
            if picked.length > 0 {
                picked.select();
                hood: any = picked.closedNeighborhood();
                cy.current.elements().not(hood).addClass("faded");
                picked.connectedEdges().addClass("near");
                cy.current.animate({"center": {"eles": picked}, "duration": 250});
            }
        }
        try {
            detail = await get_concept(courseId, cid);
        } except Exception as e {
            detailProblem = err_text(e);
        }
    }

    def clear_selection {
        selected = "";
        detail = None;
        if cy.current is not None {
            cy.current.elements().removeClass("faded near");
            cy.current.nodes().unselect();
        }
    }

    def pick(cid: str) {
        asyncio.create_task(select(cid));
    }

    async def suggest {
        showSuggest = True;
        suggesting = True;
        suggestProblem = "";
        clear_selection();
        try {
            suggestions = await suggest_missing_links(courseId);
        } except Exception as e {
            suggestProblem = err_text(e);
        }
        suggesting = False;
    }

    async def accept(s: LinkSuggestion) {
        try {
            await accept_link(courseId, s.source_id, s.target_id, s.kind);
            suggestions = [
                x
                for x in suggestions
                if not (x.source_id == s.source_id and x.target_id == s.target_id)
            ];
            if cy.current is not None {
                cy.current.add({
                    "group": "edges",
                    "data": {
                        "id": "n" + s.source_id + s.target_id,
                        "source": s.source_id,
                        "target": s.target_id,
                        "kind": s.kind,
                        "label": KIND_LABEL.get(s.kind, s.kind),
                    },
                });
            }
            toast = "Link added: " + s.source_name + " → " + s.target_name;
            setTimeout(lambda { toast = ""; }, 2500);
        } except Exception as e {
            suggestProblem = err_text(e);
        }
    }

    async def accept_all {
        for s in suggestions {
            try {
                await accept_link(courseId, s.source_id, s.target_id, s.kind);
            } except Exception as e {
                suggestProblem = err_text(e);
            }
        }
        suggestions = [];
        showSuggest = False;
        if cy.current is not None {
            cy.current.destroy();
            cy.current = None;
        }
        await load();
    }

    can with entry {
        onTheme.current = lambda (e: any) {
            if cy.current is not None {
                cy.current.style(map_style());
                cy.current.nodes().forEach(
                    lambda (n: any) { n.data("color", css_var("--" + n.data("band"))); }
                );
            }
        };
        window.addEventListener("sg:theme", onTheme.current);
        asyncio.create_task(load());
    }

    can with exit {
        window.removeEventListener("sg:theme", onTheme.current);
        if cy.current is not None {
            cy.current.destroy();
            cy.current = None;
        }
    }

    can with [gdata] entry {
        if gdata is not None and box.current is not None and len(gdata.concepts) > 0 {
            if cy.current is not None {
                cy.current.destroy();
            }
            els = map_elements(gdata);
            for el in els {
                if el["group"] == "nodes" {
                    for c in gdata.concepts {
                        if c.id == el["data"]["id"] {
                            el["data"]["band"] = band(c.mastery, c.reviews);
                        }
                    }
                }
            }
            make: any = cytoscape;
            inst: any = make({
                "container": box.current,
                "elements": els,
                "style": map_style(),
                "layout": {
                    "name": "cose",
                    "animate": False,
                    "padding": 40,
                    "nodeRepulsion": 9000,
                    "idealEdgeLength": 90,
                    "randomize": True,
                },
                "minZoom": 0.2,
                "maxZoom": 3,
                "wheelSensitivity": 0.3,
                "selectionType": "single",
            });
            inst.on("tap", "node", lambda (evt: any) { pick(str(evt.target.id())); });
            inst.on(
                "tap",
                lambda (evt: any) {
                    if evt.target == inst {
                        clear_selection();
                    }
                },
            );
            cy.current = inst;
        }
    }

    if loading {
        return <Spinner label="Building your concept map..." />;
    }
    if problem != "" and gdata is None {
        return <ErrorBox message={problem} onRetry={load} />;
    }
    if gdata is None or len(gdata.concepts) == 0 {
        return <EmptyState
            icon="gdata"
            title="Your concept map is empty"
            text="Upload your first notes to get started. Concepts are extracted automatically and linked into a map here."
        >
            <a className="btn primary" href={"/course/" + courseId + "/notes"}><Icon
                    name="upload"
                />Upload notes</a>
        </EmptyState>;
    }
    q = search.strip().lower();
    listed = sorted(
        [c for c in gdata.concepts if q == "" or q in c.name.lower()],
        key=lambda (c: ConceptInfo) -> float { c.mastery + (0 if c.reviews > 0 else -1) },
    );
    return <div className="map-layout">
        <div className="map-box">
            <div
                ref={box}
                className="map-canvas"
                aria-label="Concept map. Use the list beside it to browse concepts with a keyboard."
            />
            <div className="map-toolbar">
                <span
                    className="badge"
                    style={{"background": "var(--surface)", "border": "1px solid var(--border)"}}
                >{len(gdata.concepts)} concepts · {len(gdata.links)} links</span>
                <span className="spacer" />
                <button
                    className="btn small"
                    onClick={lambda {
                        if cy.current is not None {
                            cy.current.animate({"fit": {"padding": 40}, "duration": 250});
                        }
                    }}
                ><Icon name="fit" size={14} />Fit</button>
                <button className="btn small primary" onClick={suggest} disabled={suggesting}>
                    <Icon name="sparkles" size={14} />
                    {"Thinking..." if suggesting else "Suggest missing links"}
                </button>
            </div>
            <div className="legend" aria-hidden="true">
                <span><i style={{"background": "var(--weak)"}} />Weak</span>
                <span><i style={{"background": "var(--learning)"}} />Learning</span>
                <span><i style={{"background": "var(--strong)"}} />Strong</span>
                <span><i className="line" />prerequisite</span>
                <span><i className="line dashed" />part of</span>
                <span><i className="line dotted" />related</span>
            </div>
        </div>
        <div>
            {<div className="card side-panel">
                <div className="row">
                    <Icon name="sparkles" />
                    <strong style={{"flex": "1"}}>Suggested links</strong>
                    <button
                        className="btn ghost icon"
                        aria-label="Close suggestions"
                        onClick={lambda { showSuggest = False; }}
                    ><Icon name="x" size={16} /></button>
                </div>
                {<Spinner label="Asking the AI for missing links..." /> if suggesting else None}
                <ErrorBox message={suggestProblem} onRetry={suggest} />
                {<p
                    className="muted small"
                >No missing links found. Your map looks well connected!</p>
                    if not suggesting and suggestProblem == "" and len(suggestions) == 0
                    else None}
                {[
                    <div key={s.source_id + s.target_id} className="suggestion">
                        <div className="pair">{s.source_name} <span className="muted small">
                                {KIND_LABEL.get(s.kind, s.kind)}
                            </span> {s.target_name}</div>
                        <div className="muted small" style={{"margin": "4px 0 8px"}}>
                            {s.reason}
                        </div>
                        <div className="row">
                            <button
                                className="btn small primary"
                                onClick={lambda { asyncio.create_task(accept(s)); }}
                            ><Icon name="check" size={14} />Add link</button>
                            <button
                                className="btn small ghost"
                                onClick={lambda { suggestions = [x for x in suggestions if x != s]; }}
                            >Dismiss</button>
                        </div>
                    </div>
                    for s in suggestions
                ]}
                {<button
                    className="btn"
                    style={{"width": "100%", "marginTop": "6px"}}
                    onClick={accept_all}
                >Add all {len(suggestions)} links</button>
                    if len(suggestions) > 1
                    else None}
            </div>
                if showSuggest
                else None}
            {<div className="card side-panel">
                <ErrorBox message={detailProblem} onRetry={lambda { pick(selected); }} />
                {<Spinner label="Loading concept..." /> if detailProblem == "" else None}
            </div>
                if not showSuggest
                    and selected != ""
                    and (detail is None or detail.concept.id != selected)
                else None}
            {<ConceptPanel
                courseId={courseId}
                detail={detail}
                onPick={pick}
                onClose={clear_selection}
            />
                if not showSuggest and detail is not None and detail.concept.id == selected
                else None}
            {<div className="card side-panel">
                <strong>Concepts</strong>
                <p
                    className="muted small"
                    style={{"margin": "4px 0 10px"}}
                >Click a concept on the map or in this list to see its definition, links, source notes and mastery.</p>
                <input
                    className="input"
                    placeholder="Search concepts..."
                    aria-label="Search concepts"
                    value={search}
                    onInput={lambda (e: any) { search = e.target.value; }}
                />
                <div style={{"marginTop": "8px"}}>
                    {[
                        <div
                            key={c.id}
                            className="linked-row"
                            role="button"
                            tabIndex={0}
                            onClick={lambda { pick(c.id); }}
                            onKeyDown={lambda (e: any) {
                                if e.key == "Enter" {
                                    pick(c.id);
                                }
                            }}
                        >
                            <span
                                className="course-dot"
                                style={{"background": band_color(band(c.mastery, c.reviews))}}
                            />
                            <span
                                style={{"flex": "1", "minWidth": "0", "overflow": "hidden", "textOverflow": "ellipsis", "whiteSpace": "nowrap"}}
                            >{c.name}</span>
                            <span className="muted small">
                                {"new" if c.reviews == 0 else pct(c.mastery)}
                            </span>
                        </div>
                        for c in listed
                    ]}
                </div>
            </div>
                if not showSuggest and selected == ""
                else None}
        </div>
        {<div className="toast" role="status">{toast}</div> if toast != "" else None}
    </div>;
}
