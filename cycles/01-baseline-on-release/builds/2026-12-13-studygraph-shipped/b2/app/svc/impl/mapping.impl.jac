impl keep_concept(c: Course, n: Note, found: FoundConcept) -> Concept | None {
    name = " ".join(found.name.split())[:80];
    if name == "" or found.definition.strip() == "" {
        return None;
    }
    k: Concept | None = None;
    if found.same_as.strip() != "" {
        k = concept_named(c, found.same_as);
    }
    if k is None {
        k = concept_named(c, name);
    }
    if k is None {
        k = c ++> Concept(
            name=name,
            definition=found.definition.strip(),
            difficulty=found.difficulty,
            created=time.time(),
        );
    } elif len(found.definition.strip()) > len(k.definition) {
        k.definition = found.definition.strip();
    }
    if n not in [k ->:FoundIn:->] {
        k +>:FoundIn(quote=found.quote.strip()[:300]):+> n;
    }
    return k;
}

impl brief(k: Concept) -> Brief {
    return Brief(name=k.name, definition=k.definition);
}

impl concepts_in(n: Note) -> list[Concept] {
    return [n <-:FoundIn:<-];
}

impl link_note(c: Course, n: Note) {
    fresh = concepts_in(n);
    others = [k for k in concepts_of(c) if k not in fresh];
    if len(fresh) == 0 or len(fresh) + len(others) < 2 {
        return;
    }
    found = find_links(
        c.name, [brief(k) for k in fresh], [brief(k) for k in others[:150]], n.text[:24000]
    );
    for l in found.links {
        a = concept_named(c, l.source);
        b = concept_named(c, l.target);
        if a is not None and b is not None and can_link(a, b) {
            a +>:Linked(relation=l.relation, reason=l.reason.strip()[:300]):+> b;
        }
    }
}

impl drop_note(c: Course, n: Note) {
    held = concepts_in(n);
    remove(n);
    for k in held {
        if len([k ->:FoundIn:->]) == 0 {
            remove(k);
        }
    }
    prune_ideas(c);
}

impl prune_ideas(c: Course) {
    ids = [jid(k) for k in concepts_of(c)];
    c.ideas = [i for i in c.ideas if i.source in ids and i.target in ids];
}

impl concept_view(k: Concept) -> ConceptView {
    return ConceptView(
        id=jid(k),
        name=k.name,
        definition=k.definition,
        difficulty=k.difficulty,
        mastery=k.mastery,
        band=band_of(k.mastery),
        attempts=k.attempts,
        due=k.due,
        sources=[
            SourceView(id=jid(n), title=n.title, quote=e.quote)
            for (n, e) in zip([k ->:FoundIn:->], [edge k ->:FoundIn:->])
        ],
    );
}

impl graph_view(c: Course) -> GraphView {
    links: list[LinkView] = [];
    for k in concepts_of(c) {
        for (other, e) in zip([k ->:Linked:->], [edge k ->:Linked:->]) {
            links.append(
                LinkView(
                    id=jid(e),
                    source=jid(k),
                    target=jid(other),
                    relation=e.relation,
                    reason=e.reason,
                ),
            );
        }
    }
    return GraphView(
        concepts=[concept_view(k) for k in concepts_of(c)], links=links, ideas=c.ideas
    );
}

impl course_graph(course: str) -> GraphView {
    return graph_view(course_of(course));
}

impl suggest_missing(course: str) -> GraphView {
    c = course_of(course);
    all = concepts_of(c);
    if len(all) < 3 {
        raise RemoteRejected(
            detail="There are too few concepts to link yet. Add more notes first."
        );
    }
    linked: list[str] = [];
    for k in all {
        linked.extend([f"{k.name} - {o.name}" for o in [k ->:Linked:->]]);
    }
    try {
        found = suggest_links(c.name, [brief(k) for k in all[:200]], linked);
    } except ByError as e {
        raise RemoteRejected(detail=trouble(e));
    }
    ideas: list[LinkView] = [];
    for l in found.links {
        a = concept_named(c, l.source);
        b = concept_named(c, l.target);
        if a is None or b is None or not can_link(a, b) {
            continue;
        }
        pair = [jid(a), jid(b)];
        if len([i for i in ideas if i.source in pair and i.target in pair]) > 0 {
            continue;
        }
        ideas.append(
            LinkView(
                id=f"{pair[0]}-{pair[1]}",
                source=pair[0],
                target=pair[1],
                relation=l.relation,
                reason=l.reason.strip()[:300],
            ),
        );
    }
    c.ideas = ideas;
    return graph_view(c);
}

impl settle_idea(course: str, idea: str, keep: bool) -> GraphView {
    c = course_of(course);
    for i in c.ideas {
        if i.id == idea and keep {
            ends = {jid(k): k for k in concepts_of(c)};
            if i.source in ends and i.target in ends and can_link(ends[i.source], ends[i.target]) {
                ends[i.source] +>:Linked(relation=i.relation, reason=i.reason):+> ends[i.target];
            }
        }
    }
    c.ideas = [i for i in c.ideas if i.id != idea];
    return graph_view(c);
}

impl mastery_of(found: list[Concept]) -> float {
    if len(found) == 0 {
        return 0.0;
    }
    return sum([k.mastery for k in found]) / len(found);
}
