impl link_infos(c: Course) -> list[LinkInfo] {
    out: list[LinkInfo] = [];
    for a in course_concepts(c) {
        for e in [edge a ->:Relates:->] {
            ends = [e -->];
            if len(ends) > 0 {
                out.append(
                    LinkInfo(
                        id=jid(e),
                        source=jid(a),
                        target=jid(ends[0]),
                        relation=e.kind,
                        origin=e.origin,
                    ),
                );
            }
        }
    }
    return out;
}

impl concept_map(course_id: str) -> ConceptMap {
    c = find_course(course_id);
    concepts = sorted(course_concepts(c), key=lambda (k: Concept) -> str { k.name.lower() });
    return ConceptMap(concepts=[concept_info(k) for k in concepts], links=link_infos(c));
}

impl suggest_missing_links(course_id: str) -> SuggestResult {
    c = find_course(course_id);
    concepts = course_concepts(c);
    if len(concepts) < 2 {
        return SuggestResult(error="Add notes with at least two concepts first.");
    }
    by_key: dict[str, Concept] = {};
    names: dict[str, str] = {};
    for k in concepts {
        by_key[concept_key(k.name)] = k;
        names[jid(k)] = k.name;
    }
    existing: list[str] = [];
    for l in link_infos(c) {
        existing.append(
            names.get(l.source, "?") + " -> " + l.relation + " -> " + names.get(l.target, "?")
        );
    }
    briefs = [
        ConceptBrief(name=k.name, definition=clip(k.definition, 200))
        for k in concepts[:120]
    ];
    got: SuggestionBatch | None = None;
    try {
        got = suggest_links(briefs, existing);
    } except ByError as e {
        return SuggestResult(error="The AI could not suggest links: " + ai_error(e));
    }
    out: list[LinkSuggestion] = [];
    seen: list[str] = [];
    if got is not None {
        for s in got.links {
            a = by_key.get(concept_key(s.source));
            b = by_key.get(concept_key(s.target));
            if a is None or b is None or a is b or linked(a, b) {
                continue;
            }
            pair = jid(a) + jid(b);
            if pair in seen {
                continue;
            }
            seen.append(pair);
            out.append(
                LinkSuggestion(
                    source_id=jid(a),
                    target_id=jid(b),
                    source_name=a.name,
                    target_name=b.name,
                    relation=norm_relation(s.relation),
                    reason=s.reason,
                ),
            );
        }
    }
    return SuggestResult(suggestions=out);
}

impl add_link(course_id: str, source_id: str, target_id: str, relation: str) -> LinkInfo | None {
    c = find_course(course_id);
    a = find_concept(source_id);
    b = find_concept(target_id);
    if course_of_concept(a) is not c or course_of_concept(b) is not c {
        raise RemoteRejected(detail="Both concepts must be in this course.");
    }
    if not add_relation(a, b, relation, "suggested") {
        return None;
    }
    for e in [edge a ->:Relates:->] {
        ends = [e -->];
        if len(ends) > 0 and ends[0] is b {
            return LinkInfo(
                id=jid(e), source=jid(a), target=jid(b), relation=e.kind, origin=e.origin
            );
        }
    }
    return None;
}

impl delete_link(link_id: str) -> bool {
    e = jobj(link_id);
    if not isinstance(e, Relates) {
        raise RemoteRejected(detail="That link was not found.");
    }
    rel: Relates = e;
    starts = [rel <--];
    ends = [rel -->];
    if len(starts) == 0 or len(ends) == 0 {
        return False;
    }
    a = starts[0];
    b = ends[0];
    if course_of_concept(a) is None {
        raise RemoteRejected(detail="That link was not found.");
    }
    a del ->:Relates:-> b;
    return True;
}
