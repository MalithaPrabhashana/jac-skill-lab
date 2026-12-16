impl relation_kind(relation: Relation) -> str {
    if relation == Relation.PREREQUISITE_OF {
        return "prerequisite of";
    }
    if relation == Relation.PART_OF {
        return "part of";
    }
    return "related to";
}

impl course_links(course: Course) -> list[Link] {
    out: list[Link] = [];
    for c in course_concepts(course) {
        for e in [edge c ->:Link:->] {
            out.append(e);
        }
    }
    return out;
}

impl linked(a: Concept, b: Concept) -> bool {
    for t in [a ->:Link:->] {
        if jid(t) == jid(b) {
            return True;
        }
    }
    for t in [b ->:Link:->] {
        if jid(t) == jid(a) {
            return True;
        }
    }
    return False;
}

impl link_lines(course: Course) -> list[str] {
    lines: list[str] = [];
    for e in course_links(course) {
        ends_from = [e <--];
        ends_to = [e -->];
        if len(ends_from) > 0 and len(ends_to) > 0 {
            lines.append(f"{ends_from[0].name} -> {e.kind} -> {ends_to[0].name}");
        }
    }
    return lines[:400];
}

impl briefs(course: Course) -> list[ConceptBrief] {
    concepts = sorted(course_concepts(course), key=lambda (c: Concept) -> float { c.created });
    return [ConceptBrief(name=c.name, definition=c.definition[:220]) for c in concepts[:200]];
}

impl link_info(link: Link) -> LinkInfo {
    ends_from = [link <--];
    ends_to = [link -->];
    return LinkInfo(
        id=jid(link),
        source=jid(ends_from[0]) if len(ends_from) > 0 else "",
        target=jid(ends_to[0]) if len(ends_to) > 0 else "",
        kind=link.kind,
        suggested=link.suggested,
    );
}

impl merge_drafts(course: Course, note: Note, drafts: list[ConceptDraft]) -> list[Concept] {
    by_key: dict[str, Concept] = {};
    for c in course_concepts(course) {
        by_key[c.key] = c;
    }
    fresh: list[Concept] = [];
    for d in drafts {
        name = " ".join(d.name.split())[:80];
        if name == "" {
            continue;
        }
        key = concept_key(name);
        same = concept_key(d.same_as) if d.same_as.strip() != "" else "";
        found: Concept | None = None;
        if same != "" and same in by_key {
            found = by_key[same];
        } elif key in by_key {
            found = by_key[key];
        }
        if found is not None {
            sources = [jid(n) for n in [found ->:FromNote:->]];
            if jid(note) not in sources {
                found +>:FromNote:+> note;
            }
            if len(found.definition) < 40 and len(d.definition) > len(found.definition) {
                found.definition = d.definition;
            }
            continue;
        }
        made = Concept(
            name=name,
            key=key,
            definition=d.definition.strip(),
            difficulty=d.difficulty.name.lower(),
            created=now(),
            next_review=now(),
        );
        course +>:HasConcept:+> made;
        made +>:FromNote:+> note;
        by_key[key] = made;
        fresh.append(made);
    }
    return fresh;
}

impl save_links(course: Course, drafts: list[LinkDraft], suggested: bool) -> int {
    by_key: dict[str, Concept] = {};
    for c in course_concepts(course) {
        by_key[c.key] = c;
    }
    saved = 0;
    for d in drafts {
        a = by_key.get(concept_key(d.source), None);
        b = by_key.get(concept_key(d.target), None);
        if a is None or b is None or jid(a) == jid(b) or linked(a, b) {
            continue;
        }
        a +>:Link(kind=relation_kind(d.relation), suggested=suggested):+> b;
        saved += 1;
    }
    return saved;
}

impl link_new_concepts(course: Course, fresh: list[Concept]) -> int {
    if len(fresh) == 0 or len(course_concepts(course)) < 2 {
        return 0;
    }
    got = find_links(briefs(course), [c.name for c in fresh], link_lines(course));
    return save_links(course, got.links, False);
}

impl concept_map(course_id: str) -> ConceptMap {
    course = my_course(course_id);
    concepts = sorted(course_concepts(course), key=lambda (c: Concept) -> float { c.created });
    return ConceptMap(
        concepts=[concept_info(c) for c in concepts],
        links=[link_info(e) for e in course_links(course)],
        notes=[NoteRef(id=jid(n), title=n.title) for n in course_notes(course)],
    );
}

impl concept_detail(course_id: str, concept_id: str) -> ConceptDetail {
    course = my_course(course_id);
    concept = my_concept(course, concept_id);
    linked_list: list[LinkedConcept] = [];
    for e in [edge concept ->:Link:->] {
        ends = [e -->];
        if len(ends) > 0 {
            t = ends[0];
            linked_list.append(
                LinkedConcept(
                    id=jid(t),
                    name=t.name,
                    kind=e.kind,
                    outgoing=True,
                    mastery=t.mastery,
                    link_id=jid(e),
                ),
            );
        }
    }
    for e in [edge concept <-:Link:<-] {
        ends = [e <--];
        if len(ends) > 0 {
            s = ends[0];
            linked_list.append(
                LinkedConcept(
                    id=jid(s),
                    name=s.name,
                    kind=e.kind,
                    outgoing=False,
                    mastery=s.mastery,
                    link_id=jid(e),
                ),
            );
        }
    }
    return ConceptDetail(
        concept=concept_info(concept),
        linked=linked_list,
        notes=[NoteRef(id=jid(n), title=n.title) for n in [concept ->:FromNote:->]],
    );
}

impl suggest_missing_links(course_id: str) -> SuggestResult {
    course = my_course(course_id);
    concepts = course_concepts(course);
    if len(concepts) < 3 {
        return SuggestResult(
            error="Add notes with a few more concepts first: suggestions need at least 3 concepts."
        );
    }
    by_key: dict[str, Concept] = {};
    for c in concepts {
        by_key[c.key] = c;
    }
    try {
        got = suggest_links(briefs(course), link_lines(course));
    } except ByError as e {
        return SuggestResult(error=f"Couldn't suggest links: {ai_problem(e)}. Please try again.");
    }
    out: list[LinkSuggestion] = [];
    seen: set[str] = set();
    for d in got.links {
        a = by_key.get(concept_key(d.source), None);
        b = by_key.get(concept_key(d.target), None);
        if a is None or b is None or jid(a) == jid(b) or linked(a, b) {
            continue;
        }
        pair = jid(a) + jid(b);
        if pair in seen {
            continue;
        }
        seen.add(pair);
        out.append(
            LinkSuggestion(
                source_id=jid(a),
                target_id=jid(b),
                source_name=a.name,
                target_name=b.name,
                kind=relation_kind(d.relation),
                reason=d.reason,
            ),
        );
    }
    return SuggestResult(suggestions=out);
}

impl add_link(course_id: str, source_id: str, target_id: str, kind: str) -> LinkInfo {
    course = my_course(course_id);
    a = my_concept(course, source_id);
    b = my_concept(course, target_id);
    if kind not in ["prerequisite of", "part of", "related to"] {
        raise RemoteRejected(detail="Unknown kind of link.");
    }
    if jid(a) == jid(b) {
        raise RemoteRejected(detail="A concept cannot link to itself.");
    }
    if linked(a, b) {
        raise RemoteRejected(detail="These concepts are already linked.");
    }
    a +>:Link(kind=kind, suggested=True):+> b;
    made = [edge a ->:Link:->];
    for e in made {
        ends = [e -->];
        if len(ends) > 0 and jid(ends[0]) == jid(b) {
            return link_info(e);
        }
    }
    raise RemoteRejected(detail="The link could not be saved.");
}

impl delete_link(course_id: str, link_id: str) -> bool {
    course = my_course(course_id);
    for c in course_concepts(course) {
        for e in [edge c ->:Link:->] {
            if jid(e) == link_id {
                ends = [e -->];
                if len(ends) > 0 {
                    c del ->:Link:-> ends[0];
                }
                return True;
            }
        }
    }
    raise RemoteRejected(detail="That link was not found.");
}
