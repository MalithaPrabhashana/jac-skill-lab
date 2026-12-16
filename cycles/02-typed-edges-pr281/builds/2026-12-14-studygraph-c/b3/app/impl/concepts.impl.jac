impl link_infos(ks: list[Concept]) -> list[LinkInfo] {
    found: list[LinkInfo] = [];
    for a in ks {
        done: list[str] = [];
        for b in [a ->:Relates:->] {
            if b.id in done {
                continue;
            }
            done.append(b.id);
            for e in [edge a ->:Relates:-> b] {
                found.append(LinkInfo(source=a.id, target=b.id, kind=e.kind));
            }
        }
    }
    return found;
}

impl get_graph(course_id: str) -> GraphView {
    c = find_course(course_id);
    ks = course_concepts(c);
    return GraphView(concepts=[concept_info(k) for k in ks], links=link_infos(ks));
}

impl get_concept(course_id: str, concept_id: str) -> ConceptDetail {
    c = find_course(course_id);
    k = find_concept(c, concept_id);
    linked: list[LinkedConcept] = [];
    outs: list[str] = [];
    for b in [k ->:Relates:->] {
        if b.id in outs {
            continue;
        }
        outs.append(b.id);
        for e in [edge k ->:Relates:-> b] {
            linked.append(
                LinkedConcept(id=b.id, name=b.name, kind=e.kind, outgoing=True, mastery=b.mastery)
            );
        }
    }
    ins: list[str] = [];
    for a in [k <-:Relates:<-] {
        if a.id in ins {
            continue;
        }
        ins.append(a.id);
        for e in [edge a ->:Relates:-> k] {
            linked.append(
                LinkedConcept(id=a.id, name=a.name, kind=e.kind, outgoing=False, mastery=a.mastery)
            );
        }
    }
    return ConceptDetail(
        concept=concept_info(k),
        linked=linked,
        sources=[NoteRef(id=n.id, title=n.title) for n in concept_notes(k)],
    );
}

impl suggest_missing_links(course_id: str) -> SuggestResult {
    c = find_course(course_id);
    ks = course_concepts(c);
    if len(ks) < 2 {
        return SuggestResult(error="Add notes with at least two concepts first.");
    }
    names: dict[str, Concept] = {};
    for k in ks {
        names[concept_key(k.name)] = k;
    }
    by_id: dict[str, str] = {};
    for k in ks {
        by_id[k.id] = k.name;
    }
    existing = [f"{by_id[l.source]} -{l.kind}-> {by_id[l.target]}" for l in link_infos(ks)];
    try {
        got = suggest_links(
            [ConceptBrief(name=k.name, definition=k.definition) for k in ks[:250]], existing
        );
    } except ByError as e {
        return SuggestResult(error="Could not suggest links: " + explain(e));
    }
    out: list[LinkSuggestion] = [];
    seen: list[str] = [];
    for s in got {
        a = names.get(concept_key(s.source), None);
        b = names.get(concept_key(s.target), None);
        if a is None or b is None or a is b {
            continue;
        }
        if len([edge a ->:Relates:-> b]) > 0 or len([edge b ->:Relates:-> a]) > 0 {
            continue;
        }
        pair = a.id + ">" + b.id;
        if pair in seen {
            continue;
        }
        seen.append(pair);
        out.append(
            LinkSuggestion(
                source_id=a.id,
                source=a.name,
                target_id=b.id,
                target=b.name,
                kind=relation_text(s.relation),
                reason=s.reason,
            ),
        );
    }
    return SuggestResult(suggestions=out);
}

impl accept_link(course_id: str, source_id: str, target_id: str, kind: str) -> LinkInfo {
    c = find_course(course_id);
    a = find_concept(c, source_id);
    b = find_concept(c, target_id);
    picked = kind if kind in KINDS else "related to";
    if a is not b and len([edge a ->:Relates:-> b]) == 0 {
        a +>:Relates(kind=picked):+> b;
    }
    return LinkInfo(source=a.id, target=b.id, kind=picked);
}

impl remove_link(course_id: str, source_id: str, target_id: str) -> bool {
    c = find_course(course_id);
    a = find_concept(c, source_id);
    b = find_concept(c, target_id);
    a del ->:Relates:-> b;
    return True;
}
