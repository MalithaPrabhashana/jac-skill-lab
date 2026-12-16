impl check_kind(kind: str) -> str {
    if kind not in ["prerequisite_of", "part_of", "related_to"] {
        raise RemoteRejected(detail="A link is 'prerequisite_of', 'part_of' or 'related_to'.");
    }
    return kind;
}

impl concept_graph(course_id: str) -> ConceptGraph {
    return course_graph(my_course(course_id));
}

impl suggest_missing_links(course_id: str) -> list[LinkSuggestion] {
    c = my_course(course_id);
    concepts = course_concepts(c);
    if len(concepts) < 2 {
        raise RemoteRejected(
            detail="Add notes with at least two concepts before asking for links."
        );
    }
    briefs = [ConceptBrief(name=k.name, definition=k.definition[:240]) for k in concepts];
    try {
        found = suggest_links(briefs[:150], link_lines(c));
    } except ByError as e {
        raise RemoteRejected(detail="The AI could not suggest links right now. " + str(e));
    }
    out: list[LinkSuggestion] = [];
    for r in found.links {
        a = find_concept(c, r.first);
        b = find_concept(c, r.second);
        kind = kind_text(r.relation);
        if a is not None and b is not None and a is not b {
            if [a ->:Relates:->].count(b) == 0 and [b ->:Relates:->].count(a) == 0 {
                out.append(
                    LinkSuggestion(
                        source=jid(a),
                        source_name=a.name,
                        target=jid(b),
                        target_name=b.name,
                        kind=kind,
                        reason=r.reason,
                    ),
                );
            }
        }
    }
    return out;
}

impl add_link(
    course_id: str, source: str, target: str, kind: str, reason: str = ""
) -> ConceptGraph {
    c = my_course(course_id);
    link_concepts(my_concept(c, source), my_concept(c, target), check_kind(kind), reason);
    return course_graph(c);
}

impl remove_link(course_id: str, source: str, target: str, kind: str) -> ConceptGraph {
    c = my_course(course_id);
    unlink_concepts(my_concept(c, source), my_concept(c, target), check_kind(kind));
    return course_graph(c);
}
