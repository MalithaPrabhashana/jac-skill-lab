impl MapTab(course_id: str) -> JsxElement {
    has map: ConceptMap | None = None;
    has chosen: str = "";
    has problem: str = "";
    has asking: bool = False;

    async def load {
        problem = "";
        try {
            fresh: ConceptMap = await concept_map(course_id);
            map = fresh;
        } except RemoteError as e {
            problem = told(e);
        }
    }

    async can with entry {
        await load();
    }

    if map is None {
        return <section className="tab-body">
            {<Problem message={problem} onRetry={load} />
                if problem != ""
                else <Busy label="Drawing your concept map" />}
        </section>;
    }
    if not map.concepts {
        return <section className="tab-body">
            <Empty
                icon="map"
                title="No concepts yet"
                text="Upload notes and the ideas in them appear here, linked to each other and coloured by how well you know them."
            ><Link className="button" to={f"/course/{course_id}/notes"}>Upload notes</Link></Empty>
        </section>;
    }
    picked = [c for c in map.concepts if c.id == chosen];

    return <section className="map-tab">
        <ConceptGraph
            map={map}
            chosen={chosen}
            onChoose={lambda (id: str) { chosen = "" if id == chosen else id; }}
        />
        <div className="map-tools">
            <button onClick={lambda { asking = True; }}><Icon
                    name="spark"
                />Suggest missing links</button>
        </div>
        {(
            <ConceptPanel
                key={chosen}
                course_id={course_id}
                map={map}
                concept={picked[0]}
                onChoose={lambda (id: str) { chosen = id; }}
            />
                if picked
                else None
        )}
        {(
            <Suggestions
                course_id={course_id}
                map={map}
                onAdded={load}
                onClose={lambda { asking = False; }}
            />
                if asking
                else None
        )}
    </section>;
}

impl ConceptGraph(map: ConceptMap, chosen: str, onChoose: Callable[[str], None]) -> JsxElement {
    has spots: dict[str, Spot] = arrange(map.concepts, map.links);
    has view: View = View(x=0.0, y=0.0, k=1.0);
    has svg: Ref[SVGSVGElement] = Ref();
    has zoomer: Ref[any] = Ref(None);
    has held: Ref[str] = Ref("");
    has moved: Ref[bool] = Ref(False);

    def fit {
        box: any = svg.current;
        to = fitting(spots, float(box.clientWidth), float(box.clientHeight));
        zoomer.current.transform(select(box), zoomIdentity.translate(to.x, to.y).scale(to.k));
    }

    def zoom_by(factor: float) {
        zoomer.current.scaleBy(select(svg.current), factor);
    }

    can with entry {
        behaviour: any = zoom();
        behaviour.scaleExtent([0.2, 3]);
        behaviour.filter(
            lambda (e: any) -> bool { (not e.button) and e.target.closest(".concept") is JsNull }
        );
        behaviour.on(
            "zoom",
            lambda (e: any) {
                view = View(x=float(e.transform.x), y=float(e.transform.y), k=float(e.transform.k));
            },
        );
        zoomer.current = behaviour;
        select(svg.current).call(behaviour);
        fit();
    }

    def grab(e: any, id: str) {
        held.current = id;
        moved.current = False;
        e.currentTarget.setPointerCapture(e.pointerId);
    }

    def drag(e: any) {
        id = held.current or "";
        if id == "" {
            return;
        }
        if not moved.current and abs(e.movementX) + abs(e.movementY) < 2 {
            return;
        }
        moved.current = True;
        box: any = svg.current.getBoundingClientRect();
        at = Spot(
            x=(e.clientX - box.left - view.x) / view.k, y=(e.clientY - box.top - view.y) / view.k
        );
        spots = {**spots, id: at};
    }

    def release(id: str) {
        if held.current == id and not moved.current {
            onChoose(id);
        }
        held.current = "";
    }

    def keyed(e: any, id: str) {
        if e.key == "Enter" or e.key == " " {
            e.preventDefault();
            onChoose(id);
        }
    }

    near = {chosen}
        | {l.target for l in map.links if l.source == chosen}
        | {l.source for l in map.links if l.target == chosen};

    return <div className="map-canvas">
        <svg
            ref={svg}
            role="group"
            aria-label="Concept map"
            className={"choosing" if chosen != "" else ""}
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
                ><path d="M0 1 9 5 0 9z" /></marker>
            </defs>
            <g transform={f"translate({view.x} {view.y}) scale({view.k})"}>
                {[
                    <Edge
                        key={l.source + l.target}
                        a={spots[l.source]}
                        b={spots[l.target]}
                        kind={l.kind}
                        lit={chosen != "" and (l.source == chosen or l.target == chosen)}
                    />
                    for l in map.links
                    if l.source in spots and l.target in spots
                ]}
                {[
                    <g
                        key={c.id}
                        className={f"concept {level_class(c.mastery)}" + (" chosen" if c.id == chosen else "") + (" near" if c.id in near else "")}
                        transform={f"translate({spots[c.id].x} {spots[c.id].y})"}
                        role="button"
                        tabIndex={0}
                        aria-pressed={c.id == chosen}
                        aria-label={f"{c.name}, {level_word(c.mastery)}, {percent(c.mastery)}"}
                        onPointerDown={lambda (e: any) { grab(e, c.id); }}
                        onPointerMove={drag}
                        onPointerUp={lambda { release(c.id); }}
                        onKeyDown={lambda (e: any) { keyed(e, c.id); }}
                    >
                        <circle r="21" />
                        <text className="figure" y="4">{percent(c.mastery)}</text>
                        {[
                            <text key={i} className="name" y={38 + 15 * i}>{line}</text>
                            for (i, line) in enumerate(label_lines(c.name))
                        ]}
                    </g>
                    for c in map.concepts
                    if c.id in spots
                ]}
            </g>
        </svg>
        <div className="map-zoom">
            <button className="square" aria-label="Zoom in" onClick={lambda { zoom_by(1.3); }}>
                <Icon name="plus" />
            </button>
            <button className="square" aria-label="Zoom out" onClick={lambda { zoom_by(0.77); }}>
                <Icon name="minus" />
            </button>
            <button className="square" aria-label="Show the whole map" onClick={fit}>
                <Icon name="fit" />
            </button>
        </div>
        <ul className="legend">
            <li className="weak"><i />Weak</li>
            <li className="learning"><i />Learning</li>
            <li className="strong"><i />Strong</li>
            <li><svg viewBox="0 0 30 8"><path d="M0 4h28" /></svg>Needed for</li>
            <li><svg viewBox="0 0 30 8"><path className="part" d="M0 4h28" /></svg>Part of</li>
            <li><svg viewBox="0 0 30 8"><path className="related" d="M0 4h28" /></svg>Related</li>
        </ul>
    </div>;
}

impl Edge(a: Spot, b: Spot, kind: Relation, lit: bool) -> JsxElement {
    dx = b.x - a.x;
    dy = b.y - a.y;
    far = max(1.0, (dx * dx + dy * dy) ** 0.5);
    styles = {"PREREQUISITE_OF": "", "PART_OF": " part", "RELATED_TO": " related"};

    return <line
        className={"link" + styles[kind.name] + (" lit" if lit else "")}
        x1={a.x + 23 * dx / far}
        y1={a.y + 23 * dy / far}
        x2={b.x - 25 * dx / far}
        y2={b.y - 25 * dy / far}
        markerEnd={None if kind == Relation.RELATED_TO else "url(#arrow)"}
    />;
}

impl name_in(map: ConceptMap, id: str) -> str {
    return [c.name for c in map.concepts if c.id == id][0];
}

impl ConceptPanel(
    course_id: str, map: ConceptMap, concept: ConceptCard, onChoose: Callable[[str], None]
) -> JsxElement {
    has reading: Source | None = None;

    out = [(PHRASES[l.kind.name][0], l.target, l.why) for l in map.links if l.source == concept.id];
    into = [
        (PHRASES[l.kind.name][1], l.source, l.why)
        for l in map.links
        if l.target == concept.id
    ];
    links = out + into;

    return <aside className="concept-panel" aria-label={concept.name}>
        <header>
            <h2>{concept.name}</h2>
            <button className="quiet square" aria-label="Close" onClick={lambda { onChoose(""); }}>
                <Icon name="close" />
            </button>
        </header>
        <p>{concept.definition}</p>
        <MasteryBar mastery={concept.mastery} />
        <p
            className="hint"
        >{DIFFICULTIES[concept.difficulty.name]} concept · {f"reviewed "
                f"{count(concept.reviews, 'time', 'times')} · {due_word(concept.due)}"
                if concept.reviews > 0
                else "not quizzed yet"}</p>
        <h3>Linked concepts</h3>
        {<p className="hint">Nothing linked yet.</p> if not links else None}
        <ul className="linked">
            {[
                <li key={id}>
                    <span className="hint">{phrase}</span>
                    <button className="link" onClick={lambda { onChoose(id); }}>
                        {name_in(map, id)}
                    </button>
                    <p className="hint">{why}</p>
                </li>
                for (phrase, id, why) in links
            ]}
        </ul>
        <h3>Where it's in your notes</h3>
        <ul className="sources">
            {[
                <li key={s.note_id}>
                    {<q>{s.quote}</q> if s.quote != "" else None}
                    <button className="link" onClick={lambda { reading = s; }}>{s.title}</button>
                </li>
                for s in concept.sources
            ]}
        </ul>
        {(
            <NoteReader
                course_id={course_id}
                note_id={reading.note_id}
                title={reading.title}
                onClose={lambda { reading = None; }}
            />
                if reading is not None
                else None
        )}
    </aside>;
}

impl Suggestions(
    course_id: str,
    map: ConceptMap,
    onAdded: Callable[[], Coroutine[any, any, None]],
    onClose: Callable[[], any],
) -> JsxElement {
    has ideas: list[LinkCard] | None = None;
    has problem: str = "";
    has adding: bool = False;

    async def ask {
        problem = "";
        ideas = None;
        try {
            found: list[LinkCard] = await suggest_links(course_id);
            ideas = found;
        } except RemoteError as e {
            problem = told(e);
        }
    }

    async def add(some: list[LinkCard]) {
        adding = True;
        problem = "";
        try {
            for l in some {
                await add_link(course_id, l.source, l.target, l.kind, l.why);
                ideas = [x for x in ideas or [] if x.source != l.source or x.target != l.target];
            }
        } except RemoteError as e {
            problem = told(e);
        }
        await onAdded();
        adding = False;
    }

    async can with entry {
        await ask();
    }

    return <Dialog title="Suggested links" onClose={onClose}>
        {<Problem message={problem} onRetry={ask} /> if problem != "" else None}
        {<Busy label="Looking for links your map is missing" />
            if ideas is None and problem == ""
            else None}
        {(
            <p>{"Your map has all the important links." if not adding and ideas == [] else ""}</p>
                if ideas == []
                else None
        )}
        <ul className="ideas">
            {[
                <li key={l.source + l.target}>
                    <div><strong>
                            {name_in(map, l.source)}
                        </strong> {PHRASES[l.kind.name][0].lower()} <strong>
                            {name_in(map, l.target)}
                        </strong><p className="hint">{l.why}</p></div>
                    <button className="small" disabled={adding} onClick={lambda { add([l]) }}><Icon
                            name="plus"
                        />Add</button>
                </li>
                for l in ideas or []
            ]}
        </ul>
        {(
            <div className="actions">
                <button
                    className="primary"
                    disabled={adding}
                    onClick={lambda { add(ideas or []) }}
                >Add all</button>
                <button className="quiet" onClick={onClose}>Done</button>
            </div>
                if ideas
                else None
        )}
    </Dialog>;
}
