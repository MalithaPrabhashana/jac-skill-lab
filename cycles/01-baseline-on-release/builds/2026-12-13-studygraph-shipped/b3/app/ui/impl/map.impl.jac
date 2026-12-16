impl MapTab(course_id: str, version: int, onOpen: Callable[[str], None]) -> JsxElement {
    has data: CourseMap | None = None;
    has problem: str = "";
    has picked: str = "";
    has listed: bool = False;
    has hunting: bool = False;
    has hunt: SuggestionReply | None = None;

    async def load {
        problem = "";
        try {
            data = await course_map(course_id);
        } except RemoteError as e {
            problem = said(e);
        }
    }

    async def suggest {
        hunting = True;
        hunt = None;
        try {
            hunt = await suggest_links(course_id);
        } except RemoteError as e {
            hunt = SuggestionReply(found=[], problem=said(e));
        }
        hunting = False;
    }

    async def accept(s: Suggestion) {
        try {
            await add_link(course_id, s.source, s.target, s.kind);
            dismiss(s);
            await load();
        } except RemoteError as e {
            hunt = SuggestionReply(found=hunt.found if hunt is not None else [], problem=said(e));
        }
    }

    def dismiss(s: Suggestion) {
        if hunt is not None {
            hunt = SuggestionReply(
                found=[x for x in hunt.found if x.source != s.source or x.target != s.target],
                problem="",
            );
        }
    }

    async can with [version] entry {
        await load();
    }

    if data is None {
        return <Problem text={problem} onRetry={load} />
            if problem
            else <Busy label="Drawing your concept map" />;
    }
    if not data.concepts {
        return <Empty
            title="Your map starts with your notes"
            text="Upload notes in the Notes tab. Their key concepts appear here, linked together and colored by how well you know them."
        />;
    }
    names = {c.id: c.name for c in data.concepts};
    chosen = [c for c in data.concepts if c.id == picked];
    return <div className="stack">
        <div className="toolbar">
            <label className="find">
                <span className="sr">Find a concept</span>
                <select value={picked} onChange={lambda (e: any) { picked = e.target.value; }}>
                    <option value="">Find a concept…</option>
                    {[
                        <option key={c.id} value={c.id}>{c.name}</option>
                        for c in sorted(
                            data.concepts, key=lambda (c: ConceptCard) -> str { c.name.lower() }
                        )
                    ]}
                </select>
            </label>
            <button
                type="button"
                className="button plain"
                aria-pressed={listed}
                onClick={lambda { listed = not listed; }}
            >{"Show map" if listed else "Show list"}</button>
            <button type="button" className="button" disabled={hunting} onClick={suggest}>
                <Icon name="spark" />
                {"Looking for links…" if hunting else "Suggest missing links"}
            </button>
        </div>
        {<Busy label="Comparing your concepts" /> if hunting else None}
        {<Hunt
            reply={hunt}
            names={names}
            onAccept={accept}
            onDismiss={dismiss}
            onRetry={suggest}
            onClose={lambda { hunt = None; }}
        />
            if hunt is not None
            else None}
        <div className={"map-area with-detail" if chosen else "map-area"}>
            {<ConceptList concepts={data.concepts} onPick={lambda (id: str) { picked = id; }} />
                if listed
                else <Canvas
                    data={data}
                    picked={picked}
                    onPick={lambda (id: str) { picked = id; }}
                />}
            {<Detail
                key={picked}
                course_id={course_id}
                concept={chosen[0]}
                data={data}
                onPick={lambda (id: str) { picked = id; }}
                onOpen={onOpen}
            />
                if chosen
                else None}
        </div>
    </div>;
}

impl Hunt(
    reply: SuggestionReply,
    names: dict[str, str],
    onAccept: Callable[[Suggestion], Coroutine[any, any, None]],
    onDismiss: Callable[[Suggestion], None],
    onRetry: Callable[[], Coroutine[any, any, None]],
    onClose: Callable[[], None],
) -> JsxElement {
    return <section className="card hunt">
        <header className="split">
            <h2>Suggested links</h2>
            <button
                type="button"
                className="quiet"
                aria-label="Close suggestions"
                onClick={onClose}
            ><Icon name="close" /></button>
        </header>
        {<Problem text={reply.problem} onRetry={onRetry} /> if reply.problem else None}
        {<p className="hint">No more suggestions. Your map covers the links the AI would draw.</p>
            if not reply.found and not reply.problem
            else None}
        <ul className="rows">
            {[
                <li key={s.source + s.target} className="row">
                    <div className="row-main">
                        <p><b>{names.get(s.source, "")}</b> {KINDS[s.kind]} <b>
                                {names.get(s.target, "")}
                            </b></p>
                        <p className="hint">{s.why}</p>
                    </div>
                    <button
                        type="button"
                        className="button small"
                        onClick={lambda { onAccept(s) }}
                    >Add link</button>
                    <button
                        type="button"
                        className="button small plain"
                        onClick={lambda { onDismiss(s); }}
                    >Dismiss</button>
                </li>
                for s in reply.found
            ]}
        </ul>
    </section>;
}

impl ConceptList(concepts: list[ConceptCard], onPick: Callable[[str], None]) -> JsxElement {
    return <ul className="rows concept-list">
        {[
            <li key={c.id} className="row">
                <Ring mastery={c.mastery} size={24} />
                <div className="row-main">
                    <button type="button" className="row-title" onClick={lambda { onPick(c.id); }}>
                        {c.name}
                    </button>
                    <p className="hint">{c.definition}</p>
                </div>
                <span className="hint">{f"{band_name(c.mastery)}, {percent(c.mastery)}"}</span>
            </li>
            for c in sorted(concepts, key=lambda (c: ConceptCard) -> float { c.mastery })
        ]}
    </ul>;
}

impl Canvas(data: CourseMap, picked: str, onPick: Callable[[str], None]) -> JsxElement {
    has spots: dict[str, Spot] = {};
    has view: View = View();
    has view_now: Ref[View] = Ref(None);
    has followed: Ref[str] = Ref("");
    has spots_now: Ref[dict[str, Spot]] = Ref(None);
    has board: Ref[any] = Ref(None);
    has fingers: Ref[dict[str, Spot]] = Ref(None);
    has held: Ref[str] = Ref("");
    has moved: Ref[float] = Ref(0.0);
    shape = " ".join([c.id for c in data.concepts]) + str(len(data.links));
    near: set[str] = {picked};
    for l in data.links {
        if l.source == picked {
            near.add(l.target);
        } elif l.target == picked {
            near.add(l.source);
        }
    }

    def look(to: View) {
        view_now.current = to;
        view = to;
    }

    def place(to: dict[str, Spot]) {
        spots_now.current = to;
        spots = to;
    }

    def frame(given: dict[str, Spot]) {
        if not given {
            return;
        }
        box: any = board.current.getBoundingClientRect();
        xs = [s.x for s in given.values()];
        ys = [s.y for s in given.values()];
        wide = max(xs) - min(xs) + 140.0;
        tall = max(ys) - min(ys) + 100.0;
        zoom = max(0.35, min(1.25, min(float(box.width) / wide, float(box.height) / tall)));
        look(
            View(
                x=float(box.width) / 2 - (max(xs) + min(xs)) / 2 * zoom,
                y=float(box.height) / 2 - ((max(ys) + min(ys)) / 2 + 10) * zoom,
                zoom=zoom,
            ),
        );
    }

    can with [shape, data, spots] entry {
        if set(spots.keys()) != {c.id for c in data.concepts} {
            at = {c.id: i for (i, c) in enumerate(data.concepts)};
            made = arrange(
                len(data.concepts),
                [
                    (at[l.source], at[l.target])
                    for l in data.links
                    if l.source in at and l.target in at
                ],
            );
            fresh = {c.id: made[i] for (i, c) in enumerate(data.concepts)};
            place(fresh);
            frame(fresh);
        }
    }

    can with [picked, spots, view] entry {
        if picked == followed.current or picked not in spots {
            return;
        }
        followed.current = picked;
        box: any = board.current.getBoundingClientRect();
        x = view.x + spots[picked].x * view.zoom;
        y = view.y + spots[picked].y * view.zoom;
        if x < 60 or y < 40 or x > float(box.width) - 60 or y > float(box.height) - 60 {
            look(
                View(
                    x=view.x + float(box.width) / 2 - x,
                    y=view.y + float(box.height) / 2 - y,
                    zoom=view.zoom,
                ),
            );
        }
    }

    def zoom_at(x: float, y: float, by_much: float) {
        was = view_now.current or View();
        zoom = max(0.25, min(2.5, was.zoom * by_much));
        k = zoom / was.zoom;
        look(View(x=x - (x - was.x) * k, y=y - (y - was.y) * k, zoom=zoom));
    }

    def zoom_middle(by_much: float) {
        box: any = board.current.getBoundingClientRect();
        zoom_at(float(box.width) / 2, float(box.height) / 2, by_much);
    }

    has wheel: Ref[any] = Ref(None);

    can with entry {
        wheel.current = lambda (e: any) {
            e.preventDefault();
            box: any = board.current.getBoundingClientRect();
            zoom_at(
                float(e.clientX - box.left),
                float(e.clientY - box.top),
                math.exp(-float(e.deltaY) * 0.0016),
            );
        };
        board.current.addEventListener("wheel", wheel.current, {"passive": False});
    }

    def down(e: any, id: str) {
        e.stopPropagation();
        board.current.setPointerCapture(e.pointerId);
        fingers.current = {
            **(fingers.current or {}),
            str(e.pointerId): Spot(x=float(e.clientX), y=float(e.clientY)),
        };
        held.current = id;
        moved.current = 0.0;
    }

    def press(e: any, id: str) {
        if e.key == "Enter" or e.key == " " {
            e.preventDefault();
            onPick(id);
        }
    }

    def move(e: any) {
        all = fingers.current or {};
        key = str(e.pointerId);
        if key not in all {
            return;
        }
        was = all[key];
        now = Spot(x=float(e.clientX), y=float(e.clientY));
        others = [s for (k, s) in all.items() if k != key];
        fingers.current = {**all, key: now};
        moved.current = (moved.current or 0.0) + abs(now.x - was.x) + abs(now.y - was.y);
        if others {
            box: any = board.current.getBoundingClientRect();
            before = max(10.0, math.hypot(was.x - others[0].x, was.y - others[0].y));
            after = max(10.0, math.hypot(now.x - others[0].x, now.y - others[0].y));
            zoom_at(
                (now.x + others[0].x) / 2 - float(box.left),
                (now.y + others[0].y) / 2 - float(box.top),
                after / before,
            );
            return;
        }
        id = held.current or "";
        seen = view_now.current or View();
        placed = spots_now.current or {};
        if id and id in placed {
            if moved.current > 5.0 {
                spot = placed[id];
                place({
                    **placed,
                    id: Spot(
                        x=spot.x + (now.x - was.x) / seen.zoom,
                        y=spot.y + (now.y - was.y) / seen.zoom,
                    ),
                });
            }
        } else {
            look(View(x=seen.x + now.x - was.x, y=seen.y + now.y - was.y, zoom=seen.zoom));
        }
    }

    def up(e: any) {
        key = str(e.pointerId);
        if key not in (fingers.current or {}) {
            return;
        }
        left: dict[str, Spot] = {k: s for (k, s) in (fingers.current or {}).items() if k != key};
        fingers.current = left;
        if (moved.current or 0.0) <= 5.0 {
            onPick(held.current or "");
        }
        held.current = "";
    }

    return <div className="canvas">
        <svg
            ref={board}
            className="board"
            role="group"
            aria-label="Concept map"
            onPointerDown={lambda (e: any) { down(e, ""); }}
            onPointerMove={move}
            onPointerUp={up}
            onPointerCancel={up}
        >
            <defs>
                <marker
                    id="arrow"
                    viewBox="0 0 8 8"
                    refX="7"
                    refY="4"
                    markerWidth="7"
                    markerHeight="7"
                    orient="auto-start-reverse"
                ><path d="M0 0 8 4 0 8z" /></marker>
            </defs>
            <g transform={f"translate({view.x} {view.y}) scale({view.zoom})"}>
                {[
                    <Wire
                        key={l.source + l.target}
                        kind={l.kind}
                        a={spots[l.source]}
                        b={spots[l.target]}
                        faint={picked != "" and l.source != picked and l.target != picked}
                        lit={picked != "" and (l.source == picked or l.target == picked)}
                    />
                    for l in data.links
                    if l.source in spots and l.target in spots
                ]}
                {[
                    <g
                        key={c.id}
                        transform={f"translate({spots[c.id].x} {spots[c.id].y})"}
                        tabIndex={0}
                        role="button"
                        aria-label={f"{c.name}, {band_name(c.mastery)}, {percent(c.mastery)} mastery"}
                        className={f"dot {band_class(c.mastery)}" + (" picked" if c.id == picked else "") + (" faint" if picked and c.id not in near else "")}
                        onPointerDown={lambda (e: any) { down(e, c.id); }}
                        onKeyDown={lambda (e: any) { press(e, c.id); }}
                    >
                        <circle className="dot-back" r="17" />
                        <circle
                            className="dot-ring"
                            r="17"
                            pathLength="100"
                            strokeDasharray={f"{max(c.mastery * 100, 3)} 100"}
                            transform="rotate(-90)"
                        />
                        {[
                            <text key={i} y={35 + i * 14}>{line}</text>
                            for (i, line) in enumerate(two_lines(c.name, 19))
                        ]}
                    </g>
                    for c in data.concepts
                    if c.id in spots
                ]}
            </g>
        </svg>
        <div className="zoom">
            <button
                type="button"
                className="quiet"
                aria-label="Zoom in"
                onClick={lambda { zoom_middle(1.3); }}
            ><Icon name="plus" /></button>
            <button
                type="button"
                className="quiet"
                aria-label="Zoom out"
                onClick={lambda { zoom_middle(0.77); }}
            ><Icon name="minus" /></button>
            <button
                type="button"
                className="quiet"
                aria-label="Fit the whole map"
                onClick={lambda { frame(spots); }}
            ><Icon name="fit" /></button>
        </div>
        <ul className="legend" aria-label="What the map shows">
            <li><Ring mastery={0.2} size={14} />Weak</li>
            <li><Ring mastery={0.6} size={14} />Learning</li>
            <li><Ring mastery={0.95} size={14} />Strong</li>
            <li><svg viewBox="0 0 26 8" aria-hidden="true">
                    <path className="wire prerequisite" d="M0 4H24" />
                </svg>prerequisite of</li>
            <li><svg viewBox="0 0 26 8" aria-hidden="true">
                    <path className="wire part" d="M0 4H24" />
                </svg>part of</li>
            <li><svg viewBox="0 0 26 8" aria-hidden="true">
                    <path className="wire related" d="M0 4H24" />
                </svg>related to</li>
        </ul>
    </div>;
}

impl Wire(kind: LinkKind, a: Spot, b: Spot, faint: bool, lit: bool) -> JsxElement {
    size = max(1.0, math.hypot(b.x - a.x, b.y - a.y));
    (ux, uy) = ((b.x - a.x) / size * 21.0, (b.y - a.y) / size * 21.0);
    look = {
        LinkKind.PREREQUISITE: "prerequisite",
        LinkKind.PART: "part",
        LinkKind.RELATED: "related",
    }[kind];

    return <path
        className={f"wire {look}" + (" faint" if faint else "") + (" lit" if lit else "")}
        d={f"M{a.x + ux} {a.y + uy}L{b.x - ux} {b.y - uy}"}
        markerEnd={None if kind == LinkKind.RELATED else "url(#arrow)"}
    />;
}

impl Detail(
    course_id: str,
    concept: ConceptCard,
    data: CourseMap,
    onPick: Callable[[str], None],
    onOpen: Callable[[str], None],
) -> JsxElement {
    has below: list[ConceptCard] = [];
    has problem: str = "";
    names = {c.id: c.name for c in data.concepts};

    async def load {
        problem = "";
        try {
            below = await weak_foundations(course_id, concept.id);
        } except RemoteError as e {
            problem = said(e);
        }
    }

    async can with entry {
        await load();
    }

    ties: list[tuple[str, str]] = [];
    for l in data.links {
        if l.source == concept.id {
            ties.append((KINDS[l.kind], l.target));
        } elif l.target == concept.id {
            ties.append((
                {
                    LinkKind.PREREQUISITE: "builds on",
                    LinkKind.PART: "includes",
                    LinkKind.RELATED: "related to",
                }[l.kind],
                l.source,
            ));
        }
    }
    return <aside className="card detail" aria-label={concept.name}>
        <header className="split">
            <h2>{concept.name}</h2>
            <button
                type="button"
                className="quiet"
                aria-label="Close"
                onClick={lambda { onPick(""); }}
            ><Icon name="close" /></button>
        </header>
        <p>{concept.definition}</p>
        <div>
            <p className="split">
                <span>{f"{band_name(concept.mastery)}, {percent(concept.mastery)} mastery"}</span>
                <span className="hint">{LEVELS[concept.difficulty]}</span>
            </p>
            <MasteryBar mastery={concept.mastery} label={f"Mastery of {concept.name}"} />
            <p className="hint">
                {f"Answered {plural(concept.attempts, 'time')}. {when_due(concept.due)}."
                    if concept.attempts
                    else "Not quizzed yet."}
            </p>
        </div>
        {<Problem text={problem} onRetry={load} /> if problem else None}
        {<section>
            <h3>Learn these first</h3>
            <ul className="chips">
                {[
                    <li key={c.id}>
                        <button type="button" className="chip" onClick={lambda { onPick(c.id); }}>
                            <Ring mastery={c.mastery} size={14} />
                            {c.name}
                        </button>
                    </li>
                    for c in below
                ]}
            </ul>
        </section>
            if below
            else None}
        <section>
            <h3>Linked concepts</h3>
            {<p className="hint">None yet. Try "Suggest missing links".</p> if not ties else None}
            <ul className="ties">
                {[
                    <li key={id}><span>{how}</span> <button
                            type="button"
                            className="link"
                            onClick={lambda { onPick(id); }}
                        >{names.get(id, "")}</button></li>
                    for (how, id) in ties
                ]}
            </ul>
        </section>
        <section>
            <h3>From your notes</h3>
            {[
                <figure key={s.note_id}>
                    {<blockquote>{s.passage}</blockquote> if s.passage else None}
                    <figcaption>
                        <button
                            type="button"
                            className="link"
                            onClick={lambda { onOpen(s.note_id); }}
                        >{s.title}</button>
                    </figcaption>
                </figure>
                for s in concept.sources
            ]}
        </section>
    </aside>;
}
