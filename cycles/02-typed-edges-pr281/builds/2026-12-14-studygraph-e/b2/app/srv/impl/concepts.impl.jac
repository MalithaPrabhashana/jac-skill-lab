impl kind_name(k: RelationKind) -> str {
    return k.name.lower();
}

impl concept_view(k: Concept) -> ConceptView {
    return ConceptView(
        id=jid(k),
        name=k.name,
        definition=k.definition,
        difficulty=k.difficulty,
        mastery=round(k.mastery, 3),
        reviews=k.reviews,
        due=k.due,
        last_review=k.last_review,
        level=level_of(k),
        note_count=len([k ->:FromNote:->]),
    );
}

impl course_concepts(course: Course) -> list[Concept] {
    return [course ->:HasConcept:->];
}

impl chunks_of(text: str, size: int = 12000) -> list[str] {
    if len(text) <= size {
        return [text];
    }
    parts: list[str] = [];
    current = "";
    for para in text.split("\n\n") {
        if len(current) + len(para) + 2 > size and current != "" {
            parts.append(current);
            current = "";
        }
        while len(para) > size {
            parts.append(para[:size]);
            para = para[size:];
        }
        current = current + ("\n\n" if current != "" else "") + para;
    }
    if current.strip() != "" {
        parts.append(current);
    }
    return parts;
}

impl linked_to_note(k: Concept, note: Note) -> bool {
    nid = jid(note);
    for n in [k ->:FromNote:->] {
        if jid(n) == nid {
            return True;
        }
    }
    return False;
}

impl ingest_concepts(course: Course, note: Note, found: list[FoundConcept]) -> list[Concept] {
    existing: dict[str, Concept] = {};
    for k in course_concepts(course) {
        existing[k.key] = k;
    }
    touched: list[Concept] = [];
    seen: set[str] = set();
    for f in found {
        name = " ".join(f.name.strip().split());
        key = concept_key(name);
        if key == "" or key in seen {
            continue;
        }
        seen.add(key);
        k: Concept | None = existing.get(key, None);
        if k is None {
            made = Concept(
                name=name[:80],
                key=key,
                definition=f.definition.strip(),
                difficulty=f.difficulty.name.lower(),
                created=now(),
                due=now(),
            );
            course +>:HasConcept:+> made;
            existing[key] = made;
            k = made;
        } elif len(k.definition) < 15 and len(f.definition.strip()) > len(k.definition) {
            k.definition = f.definition.strip();
        }
        if not linked_to_note(k, note) {
            k +>:FromNote:+> note;
        }
        touched.append(k);
    }
    return touched;
}

impl has_link(a: Concept, b: Concept) -> bool {
    bid = jid(b);
    aid = jid(a);
    for t in [a ->:Relates:->] {
        if jid(t) == bid {
            return True;
        }
    }
    for t in [b ->:Relates:->] {
        if jid(t) == aid {
            return True;
        }
    }
    return False;
}

impl link_relations(course: Course, rels: list[FoundRelation], suggested: bool) -> int {
    by_key: dict[str, Concept] = {};
    for k in course_concepts(course) {
        by_key[k.key] = k;
    }
    made = 0;
    for r in rels {
        s: Concept | None = by_key.get(concept_key(r.source), None);
        t: Concept | None = by_key.get(concept_key(r.target), None);
        if s is None or t is None or jid(s) == jid(t) or has_link(s, t) {
            continue;
        }
        s +>:Relates(kind=kind_name(r.kind), suggested=suggested):+> t;
        made += 1;
    }
    return made;
}

impl brief(k: Concept) -> ConceptBrief {
    return ConceptBrief(name=k.name, definition=k.definition[:300]);
}

impl known_names(course: Course) -> list[str] {
    return [k.name for k in course_concepts(course)][:200];
}

impl relate_note(course: Course, note: Note, touched: list[Concept]) -> int {
    if len(touched) == 0 {
        return 0;
    }
    mine: dict[str, Concept] = {};
    for k in touched {
        mine[k.key] = k;
    }
    others = [k for k in course_concepts(course) if k.key not in mine][:40];
    candidates = [brief(k) for k in list(mine.values()) + others];
    rels = find_relations(candidates, note.text[:15000]);
    return link_relations(course, rels.relations, False);
}

impl links_of(course: Course) -> list[LinkView] {
    out: list[LinkView] = [];
    for k in course_concepts(course) {
        for e in [edge k ->:Relates:->] {
            ends = [e -->];
            if len(ends) > 0 {
                out.append(
                    LinkView(source=jid(k), target=jid(ends[0]), kind=e.kind, suggested=e.suggested)
                );
            }
        }
    }
    return out;
}

impl concept_map(course_id: str) -> MapView {
    c = my_course(course_id);
    return MapView(concepts=[concept_view(k) for k in course_concepts(c)], links=links_of(c));
}

impl concept_detail(course_id: str, concept_id: str) -> ConceptDetail {
    c = my_course(course_id);
    k = concept_of(c, concept_id);
    linked: list[LinkedConcept] = [];
    for e in [edge k ->:Relates:->] {
        ends = [e -->];
        if len(ends) > 0 {
            linked.append(
                LinkedConcept(id=jid(ends[0]), name=ends[0].name, kind=e.kind, outgoing=True)
            );
        }
    }
    for e in [edge k <-:Relates:<-] {
        starts = [e <--];
        if len(starts) > 0 {
            linked.append(
                LinkedConcept(id=jid(starts[0]), name=starts[0].name, kind=e.kind, outgoing=False)
            );
        }
    }
    notes = [NoteRef(id=jid(n), title=n.title) for n in [k ->:FromNote:->]];
    return ConceptDetail(concept=concept_view(k), linked=linked, notes=notes);
}

impl suggest_links(course_id: str) -> list[LinkSuggestion] {
    c = my_course(course_id);
    concepts = course_concepts(c);
    if len(concepts) < 3 {
        raise RemoteRejected(detail="Add more notes first: suggestions need at least 3 concepts.");
    }
    names: dict[str, str] = {};
    by_key: dict[str, Concept] = {};
    for k in concepts {
        names[jid(k)] = k.name;
        by_key[k.key] = k;
    }
    existing = [
        names.get(l.source, "?") + " -> " + l.kind + " -> " + names.get(l.target, "?")
        for l in links_of(c)
    ];
    try {
        got = suggest_missing_links([brief(k) for k in concepts][:150], existing[:400]);
    } except ByError as e {
        raise RemoteRejected(
            detail="The AI could not suggest links right now (" + ai_reason(e) + "). Try again."
        );
    }
    out: list[LinkSuggestion] = [];
    for r in got.relations {
        s: Concept | None = by_key.get(concept_key(r.source), None);
        t: Concept | None = by_key.get(concept_key(r.target), None);
        if s is None or t is None or jid(s) == jid(t) or has_link(s, t) {
            continue;
        }
        out.append(
            LinkSuggestion(
                source_id=jid(s),
                source=s.name,
                target_id=jid(t),
                target=t.name,
                kind=kind_name(r.kind),
                reason=r.reason,
            ),
        );
    }
    return out;
}

impl add_link(course_id: str, source_id: str, target_id: str, kind: str) -> MapView {
    c = my_course(course_id);
    s = concept_of(c, source_id);
    t = concept_of(c, target_id);
    if kind not in ["prerequisite_of", "part_of", "related_to"] {
        raise RemoteRejected(detail="Unknown link kind.");
    }
    if jid(s) != jid(t) and not has_link(s, t) {
        s +>:Relates(kind=kind, suggested=True):+> t;
    }
    return concept_map(course_id);
}
