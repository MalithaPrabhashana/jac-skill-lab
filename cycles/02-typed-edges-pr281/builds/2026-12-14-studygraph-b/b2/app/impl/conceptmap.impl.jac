impl kind_name(kind: LinkKind) -> str {
    return kind.name.lower();
}

impl difficulty_name(level: Difficulty) -> str {
    return level.name.lower();
}

impl pieces_of(text: str) -> list[str] {
    if len(text) <= CHUNK {
        return [text];
    }
    out: list[str] = [];
    start = 0;
    while start < len(text) {
        end = min(len(text), start + CHUNK);
        if end < len(text) {
            cut = text.rfind("\n", start + CHUNK // 2, end);
            if cut > start {
                end = cut;
            }
        }
        out.append(text[start:end]);
        start = end;
    }
    return out;
}

impl extract_from(course: Course, note: Note) -> Extraction {
    known = [c.name for c in concepts_of(course)];
    concepts: list[FoundConcept] = [];
    links: list[FoundLink] = [];
    parts = pieces_of(note.text);
    for (i, part) in enumerate(parts) {
        title = note.title if len(parts) == 1 else f"{note.title} (part {i + 1} of {len(parts)})";
        got = extract_concepts(title, part, known[:300]);
        concepts.extend(got.concepts);
        links.extend(got.links);
        known.extend([f.name for f in got.concepts]);
    }
    return Extraction(concepts=concepts, links=links);
}

impl link_exists(a: Concept, b: Concept, kind: str) -> bool {
    for e in [edge a ->:Relates:->] {
        if [e -->][0] == b and (e.kind == kind or kind == "related_to" or e.kind == "related_to") {
            return True;
        }
    }
    for e in [edge b ->:Relates:->] {
        if [e -->][0] == a and (kind == "related_to" or e.kind == "related_to" or e.kind == kind) {
            return True;
        }
    }
    return False;
}

impl connect(a: Concept, b: Concept, kind: str, suggested: bool) -> bool {
    if a == b or kind not in KINDS or link_exists(a, b, kind) {
        return False;
    }
    a +>:Relates(kind=kind, suggested=suggested):+> b;
    return True;
}

impl merge_extraction(course: Course, note: Note, found: Extraction) -> MergeResult {
    result = MergeResult();
    taught = [k for k in [note ->:Teaches:->]];
    for f in found.concepts {
        name = " ".join(f.name.split())[:80];
        key = concept_key(name);
        if key == "" {
            continue;
        }
        existing = concept_by_key(course, key);
        if existing is None {
            made = course +>:Covers:+> Concept(
                name=name,
                key=key,
                definition=f.definition.strip(),
                difficulty=difficulty_name(f.difficulty),
                due=now(),
                created=now(),
            );
            note +>:Teaches:+> made;
            taught.append(made);
            result.added += 1;
        } else {
            if existing.definition == "" {
                existing.definition = f.definition.strip();
            }
            if existing not in taught {
                note +>:Teaches:+> existing;
                taught.append(existing);
                result.merged += 1;
            }
        }
    }
    lowered = note.text.lower();
    for k in concepts_of(course) {
        if k not in taught and mentions(lowered, k.name) {
            note +>:Teaches:+> k;
            taught.append(k);
            result.merged += 1;
        }
    }
    for l in found.links {
        a = concept_by_key(course, concept_key(l.source));
        b = concept_by_key(course, concept_key(l.target));
        if a is not None and b is not None and connect(a, b, kind_name(l.kind), False) {
            result.links += 1;
        }
    }
    return result;
}

impl node_view(c: Concept) -> ConceptNode {
    return ConceptNode(
        id=jid(c),
        name=c.name,
        definition=c.definition,
        difficulty=c.difficulty,
        mastery=c.mastery,
        reviews=c.reviews,
        due=c.due,
        last_score=c.last_score,
        notes=[NoteRef(id=jid(n), title=n.title) for n in [c <-:Teaches:<-]],
    );
}

impl link_view(e: Relates, source: Concept) -> LinkView {
    return LinkView(
        id=jid(e), source=jid(source), target=jid([e -->][0]), kind=e.kind, suggested=e.suggested
    );
}

impl concept_map(course_id: str) -> ConceptMap {
    course = my_course(course_id);
    cs = sorted(concepts_of(course), key=lambda (c: Concept) -> str { c.name.lower() });
    links: list[LinkView] = [];
    for c in cs {
        for e in [edge c ->:Relates:->] {
            links.append(link_view(e, c));
        }
    }
    return ConceptMap(concepts=[node_view(c) for c in cs], links=links);
}

impl suggest_missing_links(course_id: str) -> list[LinkSuggestion] {
    course = my_course(course_id);
    cs = concepts_of(course);
    if len(cs) < 3 {
        raise RemoteRejected(
            detail="Add more notes first: the map needs at least three concepts to suggest links."
        );
    }
    by_key: dict[str, Concept] = {c.key: c for c in cs};
    briefs = [ConceptBrief(name=c.name, definition=c.definition[:300]) for c in cs[:150]];
    existing: list[FoundLink] = [];
    for c in cs {
        for e in [edge c ->:Relates:->] {
            existing.append(
                FoundLink(source=c.name, target=[e -->][0].name, kind=LinkKind[e.kind.upper()])
            );
        }
    }
    try {
        ideas = suggest_links(briefs, existing);
    } except ByError as err {
        print("suggest_missing_links: AI failed:", err);
        raise RemoteRejected(
            detail="The AI could not suggest links right now. Try again in a moment."
        );
    }
    out: list[LinkSuggestion] = [];
    seen: set[str] = set();
    for idea in ideas {
        a = by_key.get(concept_key(idea.source), None);
        b = by_key.get(concept_key(idea.target), None);
        kind = kind_name(idea.kind);
        if a is None or b is None or a == b or link_exists(a, b, kind) {
            continue;
        }
        pair = "|".join(sorted([jid(a), jid(b)]));
        if pair in seen {
            continue;
        }
        seen.add(pair);
        out.append(
            LinkSuggestion(
                source_id=jid(a),
                source=a.name,
                target_id=jid(b),
                target=b.name,
                kind=kind,
                reason=idea.reason,
            ),
        );
    }
    return out;
}

impl add_link(course_id: str, source_id: str, target_id: str, kind: str) -> LinkView | None {
    course = my_course(course_id);
    a = course_concept(course, source_id);
    b = course_concept(course, target_id);
    if not connect(a, b, kind, True) {
        return None;
    }
    for e in [edge a ->:Relates:->] {
        if [e -->][0] == b and e.kind == kind {
            return link_view(e, a);
        }
    }
    return None;
}

impl remove_link(course_id: str, link_id: str) -> bool {
    course = my_course(course_id);
    for c in concepts_of(course) {
        for e in [edge c ->:Relates:->] {
            if jid(e) == link_id {
                del e;
                return True;
            }
        }
    }
    return False;
}

impl mentions(text: str, name: str) -> bool {
    word = name.lower().strip();
    if len(word) < 3 {
        return False;
    }
    pattern = r"(?<![a-z0-9])" + re.escape(word) + r"(s|es)?(?![a-z0-9])";
    return re.search(pattern, text) is not None;
}
