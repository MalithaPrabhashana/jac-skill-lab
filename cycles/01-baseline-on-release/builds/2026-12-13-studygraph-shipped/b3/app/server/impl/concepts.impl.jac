impl course_map(course_id: str) -> CourseMap {
    course = my_course(course_id);
    return CourseMap(
        concepts=[concept_card(c) for c in [course ->:HasConcept:->]], links=links_of(course)
    );
}

impl weak_foundations(course_id: str, concept_id: str) -> list[ConceptCard] {
    below = (concept_in(my_course(course_id), concept_id) spawn Foundations()).found;
    return [
        concept_card(c)
        for c in weakest_first(below)
        if band(c.schedule.mastery) != Band.STRONG
    ];
}

impl suggest_links(course_id: str) -> SuggestionReply {
    course = my_course(course_id);
    all = [course ->:HasConcept:->][:200];
    if len(all) < 2 {
        return SuggestionReply(problem="There need to be at least two concepts to link.");
    }
    by_name = {c.name: c for c in all};
    by_id = {jid(c): c.name for c in [course ->:HasConcept:->]};
    taken: set[tuple[str, str]] = set();
    for l in links_of(course) {
        taken.add((l.source, l.target));
        taken.add((l.target, l.source));
    }
    pairs = [f"{by_id[l.source]} / {by_id[l.target]}" for l in links_of(course)];
    found: list[Suggestion] = [];
    try {
        for r in missing_links([Brief(name=c.name, definition=c.definition) for c in all], pairs) {
            if r.source not in by_name or r.target not in by_name {
                continue;
            }
            (a, b) = (jid(by_name[r.source]), jid(by_name[r.target]));
            if a == b or (a, b) in taken {
                continue;
            }
            taken.add((a, b));
            taken.add((b, a));
            found.append(Suggestion(source=a, target=b, kind=r.kind, why=r.why));
        }
    } except ByError as e {
        return SuggestionReply(problem=excuse(e));
    }
    return SuggestionReply(found=found);
}

impl add_link(course_id: str, source: str, target: str, kind: LinkKind) -> bool {
    course = my_course(course_id);
    return link(concept_in(course, source), concept_in(course, target), kind);
}
