impl concept_map(course_id: str) -> ConceptMap {
    c = owned_course(course_id);
    return ConceptMap(
        concepts=[concept_info(x) for x in concepts_of(c)],
        links=link_infos(c),
        notes=[NoteRef(id=jid(n), title=n.title) for n in notes_of(c)],
    );
}

impl suggest_links(course_id: str) -> Suggestions {
    c = owned_course(course_id);
    found = concepts_of(c);
    if len(found) < 2 {
        return Suggestions(error="Add notes with at least two concepts first.");
    }
    by_key: dict[str, Concept] = {};
    names: dict[str, str] = {};
    for x in found {
        by_key[x.key] = x;
        names[jid(x)] = x.name;
    }
    existing = [f"{names.get(l.source, '?')} -> {names.get(l.target, '?')}" for l in link_infos(c)];
    briefs = [Brief(name=x.name, definition=x.definition[:300]) for x in found][:150];
    try {
        proposed = propose_links(briefs, existing[:400]);
    } except ByError as e {
        return Suggestions(error=ai_failure(e, "suggest links"));
    }
    out: list[SuggestedLink] = [];
    seen: set[str] = set();
    for p in proposed.links {
        a = by_key.get(name_key(p.source), None);
        b = by_key.get(name_key(p.target), None);
        if a is None or b is None or jid(a) == jid(b) or linked(a, b) {
            continue;
        }
        pair = jid(a) + jid(b);
        if pair in seen {
            continue;
        }
        seen.add(pair);
        out.append(
            SuggestedLink(
                source=jid(a),
                target=jid(b),
                source_name=a.name,
                target_name=b.name,
                kind=kind_name(p.kind),
                reason=p.reason,
            ),
        );
    }
    return Suggestions(links=out);
}

impl add_link(course_id: str, source: str, target: str, kind: str) -> bool {
    c = owned_course(course_id);
    if kind not in KINDS {
        raise RemoteRejected(detail="Unknown link kind.");
    }
    return connect(owned_concept(c, source), owned_concept(c, target), kind);
}

impl remove_link(course_id: str, source: str, target: str) -> bool {
    c = owned_course(course_id);
    a = owned_concept(c, source);
    b = owned_concept(c, target);
    a del ->:Rel:-> b;
    b del ->:Rel:-> a;
    return True;
}
