impl links_of(course: Course) -> list[LinkInfo] {
    out: list[LinkInfo] = [];
    for c in concepts_of(course) {
        for t in [c ->:Relates:->] {
            for e in [edge c ->:Relates:-> t] {
                out.append(LinkInfo(id=jid(e), source=jid(c), target=jid(t), kind=e.kind));
            }
        }
    }
    return out;
}

impl concept_map(course_id: str) -> ConceptMap {
    course = my_course(course_id);
    return ConceptMap(
        concepts=[concept_info(c) for c in concepts_of(course)], links=links_of(course)
    );
}

impl concept_detail(course_id: str, concept_id: str) -> ConceptDetail {
    course = my_course(course_id);
    c = course_concept(course, concept_id);
    linked: list[LinkedConcept] = [];
    for t in [c ->:Relates:->] {
        for e in [edge c ->:Relates:-> t] {
            linked.append(
                LinkedConcept(
                    id=jid(t), name=t.name, kind=e.kind, outgoing=True, level=level_of(t.mastery)
                ),
            );
        }
    }
    for s in [c <-:Relates:<-] {
        for e in [edge s ->:Relates:-> c] {
            linked.append(
                LinkedConcept(
                    id=jid(s), name=s.name, kind=e.kind, outgoing=False, level=level_of(s.mastery)
                ),
            );
        }
    }
    sources = [SourceNote(id=jid(n), title=n.title, kind=n.kind) for n in [c ->:FromNote:->]];
    return ConceptDetail(
        concept=concept_info(c),
        linked=linked,
        sources=sources,
        last_score=c.last_score,
        last_reviewed=c.last_reviewed,
    );
}

impl suggest_missing_links(course_id: str) -> SuggestReply {
    course = my_course(course_id);
    concepts = concepts_of(course);
    if len(concepts) < 3 {
        return SuggestReply(
            error="Add more notes first: suggestions need at least three concepts."
        );
    }
    by_key: dict[str, Concept] = {};
    for c in concepts {
        by_key[c.key] = c;
    }
    existing: list[str] = [];
    for c in concepts {
        for t in [c ->:Relates:->] {
            existing.append(c.name + " -> " + t.name);
        }
    }
    try {
        found = suggest_links(
            [ConceptBrief(name=c.name, definition=c.definition[:240]) for c in concepts][:120],
            existing[:400],
        );
    } except ByError as e {
        return SuggestReply(
            error="The AI couldn't suggest links right now (" + ai_reason(e) + "). Please retry."
        );
    }
    out: list[LinkSuggestion] = [];
    seen: set[str] = set();
    for r in found.relations {
        a = by_key.get(concept_key(r.source));
        b = by_key.get(concept_key(r.target));
        if a is None or b is None or jid(a) == jid(b) {
            continue;
        }
        pair = jid(a) + jid(b);
        if pair in seen {
            continue;
        }
        if jid(b) in [jid(x) for x in [a ->:Relates:->]]
            or jid(a) in [jid(x) for x in [b ->:Relates:->]]
        {
            continue;
        }
        seen.add(pair);
        out.append(
            LinkSuggestion(
                source_id=jid(a),
                source=a.name,
                target_id=jid(b),
                target=b.name,
                kind=relation_kind(r.kind),
                reason=r.reason,
            ),
        );
    }
    return SuggestReply(suggestions=out);
}

impl add_link(course_id: str, source_id: str, target_id: str, kind: str) -> bool {
    course = my_course(course_id);
    if kind not in KINDS {
        raise RemoteRejected(detail="Unknown link kind.");
    }
    a = course_concept(course, source_id);
    b = course_concept(course, target_id);
    return add_relation(a, b, kind);
}

impl remove_link(course_id: str, source_id: str, target_id: str) -> bool {
    course = my_course(course_id);
    a = course_concept(course, source_id);
    b = course_concept(course, target_id);
    a del ->:Relates:-> b;
    b del ->:Relates:-> a;
    return True;
}
