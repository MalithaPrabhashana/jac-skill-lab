impl concept_key(name: str) -> str {
    bare = re.sub(r"\(.*?\)", " ", name.lower());
    words = re.findall(r"\w+", bare) or re.findall(r"\w+", name.lower());
    return " ".join([
        (
            w[:-1]
                if len(w) > 3 and w.endswith("s") and not w.endswith("ss") and not w.endswith("is")
                else w
        )
        for w in words
    ]);
}

impl concepts_of(course: Course) -> list[Concept] {
    return [course ->:HasConcept:->];
}

impl concept_in(course: Course, id: str) -> Concept {
    for concept in concepts_of(course) {
        if jid(concept) == id {
            return concept;
        }
    }
    raise RemoteRejected(detail="That concept isn't in this course any more.");
}

impl concept_named(course: Course, called: str) -> Concept | None {
    key = concept_key(called);
    if key == "" {
        return None;
    }
    for concept in concepts_of(course) {
        if concept_key(concept.name) == key {
            return concept;
        }
    }
    return None;
}

impl known_concepts(course: Course) -> list[KnownConcept] {
    return [KnownConcept(name=c.name, definition=c.definition) for c in concepts_of(course)];
}

impl merge_concept(course: Course, note: Note, found: FoundConcept) -> Concept | None {
    if concept_key(found.name) == "" {
        return None;
    }
    concept = concept_named(course, found.same_as) or concept_named(course, found.name);
    if concept is None {
        concept = Concept(
            name=found.name.strip(),
            definition=found.definition.strip(),
            difficulty=found.difficulty,
        );
        course +>:HasConcept:+> concept;
    }
    if concept not in [note ->:Mentions:->] {
        note +>:Mentions(quote=found.quote.strip()):+> concept;
    }
    return concept;
}

impl linked(a: Concept, b: Concept) -> bool {
    return b in [a ->:Relates:->] or a in [b ->:Relates:->];
}

impl linked_pairs(course: Course) -> list[str] {
    return [f"{a.name} - {b.name}" for a in concepts_of(course) for b in [a ->:Relates:->]];
}

impl connect(a: Concept, b: Concept, kind: Relation, why: str) -> bool {
    if a is b or linked(a, b) {
        return False;
    }
    a +>:Relates(kind=kind, why=why):+> b;
    return True;
}

impl apply_links(course: Course, found: list[FoundLink]) {
    for f in found {
        a = concept_named(course, f.source);
        b = concept_named(course, f.target);
        if a is not None and b is not None {
            connect(a, b, f.kind, f.why.strip());
        }
    }
}

impl forget_note(note: Note) {
    for concept in [note ->:Mentions:->] {
        if len([concept <-:Mentions:<-]) == 1 {
            remove(concept);
        }
    }
    remove(note);
}

impl due_now(course: Course) -> list[Concept] {
    now = time.time();
    return [c for c in concepts_of(course) if c.due <= now];
}

impl course_mastery(course: Course) -> float {
    concepts = concepts_of(course);
    return sum([c.mastery for c in concepts]) / len(concepts) if concepts else 0.0;
}

impl sources(concept: Concept) -> list[Source] {
    found: list[Source] = [];
    for note in [concept <-:Mentions:<-] {
        for mention in [edge note ->:Mentions:-> concept] {
            found.append(Source(note_id=jid(note), title=note.title, quote=mention.quote));
        }
    }
    return found;
}

impl concept_card(concept: Concept) -> ConceptCard {
    return ConceptCard(
        id=jid(concept),
        name=concept.name,
        definition=concept.definition,
        difficulty=concept.difficulty,
        mastery=concept.mastery,
        reviews=concept.reviews,
        reviewed=concept.reviewed,
        due=concept.due,
        sources=sources(concept),
    );
}

impl concept_map(course_id: str) -> ConceptMap {
    concepts = concepts_of(my_course(course_id));
    links: list[LinkCard] = [];
    for a in concepts {
        for b in [a ->:Relates:->] {
            for link in [edge a ->:Relates:-> b] {
                links.append(LinkCard(source=jid(a), target=jid(b), kind=link.kind, why=link.why));
            }
        }
    }
    return ConceptMap(concepts=[concept_card(c) for c in concepts], links=links);
}

impl suggest_links(course_id: str) -> list[LinkCard] {
    course = my_course(course_id);
    try {
        found = suggest_missing(known_concepts(course), linked_pairs(course));
    } except ByError as e {
        raise RemoteRejected(detail=explain_ai_error(e));
    }
    ideas: list[LinkCard] = [];
    seen: set[str] = set();
    for f in found {
        a = concept_named(course, f.source);
        b = concept_named(course, f.target);
        if a is None or b is None or a is b or linked(a, b) {
            continue;
        }
        pair = " ".join(sorted([jid(a), jid(b)]));
        if pair not in seen {
            seen.add(pair);
            ideas.append(LinkCard(source=jid(a), target=jid(b), kind=f.kind, why=f.why.strip()));
        }
    }
    return ideas;
}

impl add_link(course_id: str, source_id: str, target_id: str, kind: Relation, why: str) -> bool {
    course = my_course(course_id);
    return connect(
        concept_in(course, source_id),
        concept_in(course, target_id),
        kind,
        " ".join(why.split())[:300],
    );
}
