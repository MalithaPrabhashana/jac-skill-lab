impl MapTab(course: str) -> JsxElement {
    has web: GraphView | None = None;
    has error: str = "";
    has asking: bool = False;
    has trouble: str = "";
    has told: str = "";
    has chosen: str = "";
    has opened: str = "";

    async def load {
        error = "";
        try {
            web = await course_graph(course);
        } except RemoteError as e {
            error = said(e);
        }
    }

    async can with [course] entry {
        await load();
    }

    async def suggest {
        asking = True;
        trouble = "";
        told = "";
        try {
            fresh: GraphView = await suggest_missing(course);
            web = fresh;
            if len(fresh.ideas) == 0 {
                told = "The AI found no useful links missing from this map.";
            }
        } except RemoteError as e {
            trouble = said(e);
        } finally {
            asking = False;
        }
    }

    async def settle(idea: str, keep: bool) {
        trouble = "";
        try {
            web = await settle_idea(course, idea, keep);
        } except RemoteError as e {
            trouble = said(e);
        }
    }

    if web is None {
        return <Problem text={error} again={load} />
            if error != ""
            else <Spinner label="Drawing your concept map" />;
    }
    if len(web.concepts) == 0 {
        return <Empty
            title="Your concept map starts with a note"
            text="Upload a note and StudyGraph will pull out its key concepts and link them here."
        ><Link className="btn primary" to={f"/course/{course}/notes"}>Go to notes</Link></Empty>;
    }
    picked = [k for k in web.concepts if k.id == chosen];
    names = {k.id: k.name for k in web.concepts};
    return <div className="stack">
        <div className="row between wrap">
            <ul className="legend" aria-label="Mastery colors">
                <li><i className="dot WEAK" />Weak</li>
                <li><i className="dot LEARNING" />Learning</li>
                <li><i className="dot STRONG" />Strong</li>
            </ul>
            <button className="btn" onClick={suggest} disabled={asking}>
                <Icon name="spark" />
                {"Looking for links…" if asking else "Suggest missing links"}
            </button>
        </div>
        {<Problem text={trouble} again={suggest} /> if trouble != "" else None}
        {<p className="hint" role="status">{told}</p> if told != "" else None}
        {<section className="card pad stack tight" aria-label="Suggested links">
            <h2>Suggested links</h2>
            <ul className="ideas">
                {[
                    <li key={i.id}>
                        <div>
                            <strong>{names.get(i.source, "")}</strong>
                            {f" {relation_text(i.relation, True)} "}
                            <strong>{names.get(i.target, "")}</strong>
                            <p className="hint">{i.reason}</p>
                        </div>
                        <div className="row">
                            <button
                                className="btn small primary"
                                onClick={lambda { settle(i.id, True) }}
                            >Add link</button>
                            <button
                                className="btn small"
                                onClick={lambda { settle(i.id, False) }}
                            >Dismiss</button>
                        </div>
                    </li>
                    for i in web.ideas
                ]}
            </ul>
        </section>
            if len(web.ideas) > 0
            else None}
        <div className={"map-area" + (" split" if len(picked) > 0 else "")}>
            <MapView web={web} chosen={chosen} on_choose={lambda (id: str) { chosen = id; }} />
            {<ConceptPanel
                concept={picked[0]}
                web={web}
                on_choose={lambda (id: str) { chosen = id; }}
                on_close={lambda { chosen = ""; }}
                on_note={lambda (id: str) { opened = id; }}
            />
                if len(picked) > 0
                else None}
        </div>
        {<NoteDialog course={course} id={opened} on_close={lambda { opened = ""; }} />
            if opened != ""
            else None}
    </div>;
}

impl relation_text(r: Relation, forward: bool) -> str {
    if r == Relation.PREREQUISITE_OF {
        return "is a prerequisite of" if forward else "needs";
    }
    if r == Relation.PART_OF {
        return "is part of" if forward else "includes";
    }
    return "is related to";
}

impl ConceptPanel(
    concept: ConceptView,
    web: GraphView,
    on_choose: Callable[[str], None],
    on_close: Callable[[], None],
    on_note: Callable[[str], None],
) -> JsxElement {
    has box: Ref[any] = Ref(None);

    can with [concept] entry {
        box.current.scrollIntoView({"block": "nearest", "behavior": "smooth"});
    }

    names = {k.id: k for k in web.concepts};
    out = [
        (l.id, relation_text(l.relation, True), names[l.target], l.reason)
        for l in web.links
        if l.source == concept.id
    ];
    back = [
        (l.id, relation_text(l.relation, False), names[l.source], l.reason)
        for l in web.links
        if l.target == concept.id
    ];
    return <aside ref={box} className="card pad panel" aria-label={concept.name}>
        <div className="row between top">
            <h2>{concept.name}</h2>
            <button
                className="icon-btn"
                aria-label="Close concept"
                onClick={lambda { on_close(); }}
            ><Icon name="close" /></button>
        </div>
        <p>{concept.definition}</p>
        <div>
            <div className="row between">
                <span className="hint">Mastery</span>
                <span className={"tag " + concept.band.name}>
                    {f"{BAND_NAMES[concept.band.name]}, {percent(concept.mastery)}"}
                </span>
            </div>
            <div className="progress">
                <span
                    className={"fill " + concept.band.name}
                    style={{"width": percent(concept.mastery)}}
                />
            </div>
            <p className="hint">
                {"Not quizzed yet"
                    if concept.attempts == 0
                    else f"Quizzed {concept.attempts} "
                        f"{'time' if concept.attempts == 1 else 'times'}. Next review "
                        f"{day_text(concept.due)}."}
            </p>
        </div>
        <p className="hint">{f"Difficulty: {LEVELS[concept.difficulty.name]}"}</p>
        <h3>Linked concepts</h3>
        {<p className="hint">No links yet.</p> if len(out) + len(back) == 0 else None}
        <ul className="plain">
            {[
                <li key={id}>
                    <span className="hint">{words}</span>
                    {" "}
                    <button className="link" onClick={lambda { on_choose(k.id); }}>{k.name}</button>
                    <p className="hint">{why}</p>
                </li>
                for (id, words, k, why) in out + back
            ]}
        </ul>
        <h3>From your notes</h3>
        <ul className="plain">
            {[
                <li key={s.id}>
                    <button className="link" onClick={lambda { on_note(s.id); }}>{s.title}</button>
                    {<blockquote>{s.quote}</blockquote> if s.quote != "" else None}
                </li>
                for s in concept.sources
            ]}
        </ul>
    </aside>;
}

impl whole(spots: list[Spot]) -> Frame {
    left = min([s.x for s in spots]) - 90.0;
    right = max([s.x for s in spots]) + 90.0;
    top = min([s.y for s in spots]) - 50.0;
    bottom = max([s.y for s in spots]) + 70.0;
    w = max(right - left, 420.0);
    h = max(bottom - top, 320.0);
    return Frame(x=(left + right - w) / 2, y=(top + bottom - h) / 2, w=w, h=h);
}

impl zoomed(f: Frame, ratio: float, px: float, py: float) -> Frame {
    w = max(160.0, min(8000.0, f.w * ratio));
    k = w / f.w;
    return Frame(x=f.x + (f.w - w) * px, y=f.y + (f.h - f.h * k) * py, w=w, h=f.h * k);
}

impl lines_of(name: str) -> list[str] {
    if len(name) <= 16 or " " not in name {
        return [name];
    }
    made: list[str] = [""];
    for w in name.split() {
        if len(made[-1]) + len(w) > 15 and made[-1] != "" and len(made) < 3 {
            made.append(w);
        } else {
            made[-1] = (made[-1] + " " + w).strip();
        }
    }
    return made;
}

impl MapView(web: GraphView, chosen: str, on_choose: Callable[[str], None]) -> JsxElement {
    has spots: dict[str, Spot] = {};
    has frame: Frame = Frame(x=-300.0, y=-200.0, w=600.0, h=400.0);
    has board: Ref[any] = Ref(None);
    has surface: Ref[any] = Ref(None);
    has wheel: Ref[any] = Ref(None);
    has held: Ref[Held] = Ref(None);
    has moved: Ref[bool] = Ref(False);

    can with [web, spots] entry {
        ids = [k.id for k in web.concepts];
        if sorted(ids) != sorted(spots.keys()) {
            at = {id: n for (n, id) in enumerate(ids)};
            found = place(len(ids), [(at[l.source], at[l.target]) for l in web.links]);
            spots = {ids[n]: found[n] for n in range(len(ids))};
            all = whole(found);
            box: any = board.current.getBoundingClientRect();
            widest: float = box.width / 0.65;
            frame = zoomed(all, widest / all.w, 0.5, 0.5)
                if box.width < 600 and all.w > widest
                else all;
        }
    }

    can with entry {
        wheel.current = lambda (e: any) {
            e.preventDefault();
            box: any = board.current.getBoundingClientRect();
            ratio = 1.0 + max(-0.25, min(0.25, e.deltaY * 0.002));
            frame = zoomed(
                frame, ratio, (e.clientX - box.left) / box.width, (e.clientY - box.top) / box.height
            );
        };
        surface.current = board.current;
        board.current.addEventListener("wheel", wheel.current, {"passive": False});
    }

    can with exit {
        surface.current.removeEventListener("wheel", wheel.current);
    }

    def scale -> float {
        box: any = board.current.getBoundingClientRect();
        return max(frame.w / box.width, frame.h / box.height);
    }

    def grab(e: any, id: str) {
        e.stopPropagation();
        moved.current = False;
        held.current = Held(id=id, x=e.clientX, y=e.clientY);
        board.current.setPointerCapture(e.pointerId);
    }

    def drag(e: any) {
        h = held.current;
        if h is None {
            return;
        }
        dx: float = e.clientX - h.x;
        dy: float = e.clientY - h.y;
        if not moved.current and abs(dx) + abs(dy) < 5 {
            return;
        }
        moved.current = True;
        k = scale();
        id = h.id;
        held.current = Held(id=id, x=e.clientX, y=e.clientY);
        if id == "" {
            frame = Frame(x=frame.x - dx * k, y=frame.y - dy * k, w=frame.w, h=frame.h);
        } else {
            s = spots[id];
            spots = {**spots, id: Spot(x=s.x + dx * k, y=s.y + dy * k)};
        }
    }

    def release {
        h = held.current;
        held.current = None;
        if h is not None and not moved.current {
            on_choose(h.id);
        }
    }

    near = {chosen}
        | {l.target for l in web.links if l.source == chosen}
        | {l.source for l in web.links if l.target == chosen};
    degree: dict[str, int] = {
        k.id: len([l for l in web.links if k.id in [l.source, l.target]])
        for k in web.concepts
    };

    return <div className="map card">
        <svg
            ref={board}
            viewBox={f"{frame.x} {frame.y} {frame.w} {frame.h}"}
            role="group"
            aria-label="Concept map"
            onPointerDown={lambda (e: any) { grab(e, ""); }}
            onPointerMove={drag}
            onPointerUp={release}
            onPointerCancel={lambda { held.current = None; }}
        >
            <defs>
                <marker
                    id="tip"
                    viewBox="0 0 10 10"
                    refX="9"
                    refY="5"
                    markerWidth="7"
                    markerHeight="7"
                    orient="auto-start-reverse"
                ><path d="M0 0 10 5 0 10Z" /></marker>
            </defs>
            {[
                <MapLine
                    key={l.id}
                    link={l}
                    a={spots[l.source]}
                    b={spots[l.target]}
                    ra={size_of(degree[l.source])}
                    rb={size_of(degree[l.target])}
                    look={("" if chosen == "" else (" lit" if chosen in [l.source, l.target] else " dim"))}
                />
                for l in web.links
                if l.source in spots and l.target in spots
            ]}
            {[
                <MapLine
                    key={l.id}
                    link={l}
                    a={spots[l.source]}
                    b={spots[l.target]}
                    ra={size_of(degree[l.source])}
                    rb={size_of(degree[l.target])}
                    look=" idea"
                />
                for l in web.ideas
                if l.source in spots and l.target in spots
            ]}
            {[
                <g
                    key={k.id}
                    className={"knot " + k.band.name + (" picked" if k.id == chosen else "") + (" dim" if chosen != "" and k.id not in near else "")}
                    transform={f"translate({spots[k.id].x} {spots[k.id].y})"}
                    role="button"
                    tabIndex={0}
                    aria-label={f"{k.name}, {BAND_NAMES[k.band.name].lower()}, {percent(k.mastery)} mastery"}
                    onPointerDown={lambda (e: any) { grab(e, k.id); }}
                    onKeyDown={lambda (e: any) {
                        if e.key == "Enter" or e.key == " " {
                            e.preventDefault();
                            on_choose(k.id);
                        }
                    }}
                >
                    <circle r={size_of(degree[k.id])} />
                    <text y={size_of(degree[k.id]) + 15}>
                        {[
                            <tspan key={n} x="0" dy={0 if n == 0 else 14}>{t}</tspan>
                            for (n, t) in enumerate(lines_of(k.name))
                        ]}
                    </text>
                </g>
                for k in web.concepts
                if k.id in spots
            ]}
        </svg>
        <div className="map-tools">
            <button
                className="icon-btn"
                aria-label="Zoom in"
                onClick={lambda { frame = zoomed(frame, 0.8, 0.5, 0.5); }}
            ><Icon name="plus" /></button>
            <button
                className="icon-btn"
                aria-label="Zoom out"
                onClick={lambda { frame = zoomed(frame, 1.25, 0.5, 0.5); }}
            ><Icon name="minus" /></button>
            <button
                className="icon-btn"
                aria-label="Show the whole map"
                onClick={lambda { frame = whole([s for s in spots.values()]); }}
            ><Icon name="fit" /></button>
        </div>
        <ul className="line-key" aria-label="Link types">
            <li><svg viewBox="0 0 28 8">
                    <path className="link-line PREREQUISITE_OF" d="M0 4h26" />
                </svg>prerequisite</li>
            <li><svg viewBox="0 0 28 8">
                    <path className="link-line PART_OF" d="M0 4h26" />
                </svg>part of</li>
            <li><svg viewBox="0 0 28 8">
                    <path className="link-line RELATED_TO" d="M0 4h26" />
                </svg>related</li>
        </ul>
    </div>;
}

impl size_of(degree: int) -> float {
    return 13.0 + min(degree, 8) * 1.6;
}

impl MapLine(link: LinkView, a: Spot, b: Spot, ra: float, rb: float, look: str) -> JsxElement {
    dx = b.x - a.x;
    dy = b.y - a.y;
    far = max(math.sqrt(dx * dx + dy * dy), 1.0);
    start = (a.x + dx / far * ra, a.y + dy / far * ra);
    stop = (b.x - dx / far * (rb + 2), b.y - dy / far * (rb + 2));
    return <path
        className={f"link-line {link.relation.name}{look}"}
        d={f"M{start[0]} {start[1]}L{stop[0]} {stop[1]}"}
        markerEnd={"url(#tip)" if link.relation != Relation.RELATED_TO else None}
    ><title>{link.reason}</title></path>;
}
