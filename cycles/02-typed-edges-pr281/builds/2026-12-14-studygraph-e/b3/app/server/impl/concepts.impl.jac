impl concept_map(course_id: str) -> ConceptMap {
    c = my_course(course_id);
    ks = course_concepts(c);
    links: list[ConceptLink] = [];
    for k in ks {
        for e in [edge k ->:Link:->] {
            ends = [e -->];
            if len(ends) > 0 {
                links.append(
                    ConceptLink(id=jid(e), source=jid(k), target=jid(ends[0]), kind=e.kind)
                );
            }
        }
    }
    return ConceptMap(concepts=[concept_node(k) for k in ks], links=links);
}

impl concept_detail(course_id: str, concept_id: str) -> ConceptDetail {
    c = my_course(course_id);
    k = find_concept(c, concept_id);
    linked: list[LinkedConcept] = [];
    for e in [edge k ->:Link:->] {
        for t in [e -->] {
            linked.append(
                LinkedConcept(
                    id=jid(t),
                    link_id=jid(e),
                    name=t.name,
                    kind=e.kind,
                    outgoing=True,
                    mastery=t.mastery,
                ),
            );
        }
    }
    for e in [edge k <-:Link:<-] {
        for s in [e <--] {
            linked.append(
                LinkedConcept(
                    id=jid(s),
                    link_id=jid(e),
                    name=s.name,
                    kind=e.kind,
                    outgoing=False,
                    mastery=s.mastery,
                ),
            );
        }
    }
    notes = [NoteRef(id=jid(n), title=n.title) for n in [k ->:FromNote:->]];
    return ConceptDetail(concept=concept_node(k), linked=linked, notes=notes);
}

impl suggest_missing_links(course_id: str) -> Suggestions {
    c = my_course(course_id);
    ks = course_concepts(c);
    if len(ks) < 3 {
        return Suggestions(
            ok=False,
            error="The map needs at least 3 concepts before links can be suggested. Upload more "
                "notes first.",
            items=[],
        );
    }
    existing: list[str] = [];
    for k in ks {
        for t in [k ->:Link:->] {
            existing.append(k.name + " -> " + t.name);
        }
    }
    try {
        found = suggest_links(briefs(c, [], 150), existing);
        return Suggestions(ok=True, error="", items=valid_links(c, found.links)[:8]);
    } except ByError as e {
        return Suggestions(ok=False, error=friendly_error(e), items=[]);
    }
}

impl add_link(course_id: str, source_id: str, target_id: str, kind: str) -> ConceptLink {
    c = my_course(course_id);
    if kind not in KINDS {
        raise RemoteRejected(detail="A link is prerequisite_of, part_of or related_to.");
    }
    a = find_concept(c, source_id);
    b = find_concept(c, target_id);
    if jid(a) == jid(b) {
        raise RemoteRejected(detail="A concept can't be linked to itself.");
    }
    if (jid(a) + "|" + jid(b)) in link_pairs(c) {
        raise RemoteRejected(detail="These two concepts are already linked.");
    }
    a +>:Link(kind=kind):+> b;
    made = "";
    for e in [edge a ->:Link:->] {
        for t in [e -->] {
            if jid(t) == jid(b) {
                made = jid(e);
            }
        }
    }
    return ConceptLink(id=made, source=jid(a), target=jid(b), kind=kind);
}

impl remove_link(course_id: str, source_id: str, target_id: str) -> bool {
    c = my_course(course_id);
    a = find_concept(c, source_id);
    b = find_concept(c, target_id);
    a del ->:Link:-> b;
    return True;
}
