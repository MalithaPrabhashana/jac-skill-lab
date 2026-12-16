impl concept_key(name: str) -> str {
    words = re.sub(r"[^a-z0-9]+", " ", name.lower()).split();
    while len(words) > 1 and words[0] in ["the", "a", "an"] {
        words = words[1:];
    }
    if len(words) > 0 {
        last = words[-1];
        if len(last) > 3 and last.endswith("ies") {
            words[-1] = last[:-3] + "y";
        } elif len(last) > 3
            and last.endswith("s")
            and not last.endswith("ss")
            and not last.endswith("is")
            and not last.endswith("us")
        {
            words[-1] = last[:-1];
        }
    }
    return " ".join(words);
}

impl course_concepts(c: Course) -> list[Concept] {
    return [c ->:HasConcept:->];
}

impl find_concept(c: Course, concept_id: str) -> Concept {
    for k in course_concepts(c) {
        if k.uid == concept_id {
            return k;
        }
    }
    raise RemoteRejected(detail="That concept was not found.");
}

impl concept_info(k: Concept) -> ConceptInfo {
    notes = sorted([k ->:FromNote:->], key=lambda (n: Note) -> float { n.created });
    return ConceptInfo(
        id=k.uid,
        name=k.name,
        definition=k.definition,
        difficulty=k.difficulty,
        mastery=k.mastery,
        reviews=k.reviews,
        last_score=k.last_score,
        next_review=k.next_review,
        due=k.next_review <= now(),
        notes=[NoteRef(id=n.uid, title=n.title) for n in notes],
    );
}

impl link_kind_name(kind: LinkKind) -> str {
    if kind == LinkKind.IS_PREREQUISITE_FOR {
        return "prerequisite_of";
    }
    if kind == LinkKind.IS_PART_OF {
        return "part_of";
    }
    return "related_to";
}

impl chunks_of(text: str, size: int) -> list[str] {
    parts: list[str] = [];
    rest = text;
    while len(rest) > size {
        cut = rest.rfind("\n", size // 2, size);
        if cut <= 0 {
            cut = rest.rfind(" ", size // 2, size);
        }
        if cut <= 0 {
            cut = size;
        }
        parts.append(rest[:cut]);
        rest = rest[cut:];
    }
    if rest.strip() != "" {
        parts.append(rest);
    }
    return parts;
}

impl merge_concepts(c: Course, n: Note, found: list[FoundConcept]) -> list[Concept] {
    by_key: dict[str, Concept] = {};
    for k in course_concepts(c) {
        by_key[k.key] = k;
    }
    touched: list[Concept] = [];
    for f in found {
        name = clean_name(f.name, 80);
        key = concept_key(name);
        if key == "" {
            continue;
        }
        k: Concept | None = by_key.get(key);
        if k is None {
            made = Concept(
                uid=new_id(),
                name=name,
                key=key,
                definition=clean_name(f.definition, 600),
                difficulty=f.difficulty.name.lower(),
                created=now(),
            );
            c +>:HasConcept:+> made;
            by_key[key] = made;
            k = made;
        } elif k.definition == "" {
            k.definition = clean_name(f.definition, 600);
        }
        if k is not None {
            if n not in [k ->:FromNote:->] {
                k +>:FromNote:+> n;
            }
            if k not in touched {
                touched.append(k);
            }
        }
    }
    return touched;
}

impl link_exists(a: Concept, b: Concept) -> bool {
    return b in [a ->:Relates:->] or a in [b ->:Relates:->];
}

impl save_links(c: Course, found: list[FoundLink], suggested: bool) -> int {
    by_key: dict[str, Concept] = {};
    for k in course_concepts(c) {
        by_key[k.key] = k;
    }
    saved = 0;
    for f in found {
        a: Concept | None = by_key.get(concept_key(f.from_concept));
        b: Concept | None = by_key.get(concept_key(f.to_concept));
        if a is None or b is None or a == b {
            continue;
        }
        if link_exists(a, b) {
            continue;
        }
        a +>:Relates(
            kind=link_kind_name(f.relation), reason=clean_name(f.reason, 200), suggested=suggested
        ):+> b;
        saved += 1;
    }
    return saved;
}

impl drop_orphans(c: Course) {
    for k in course_concepts(c) {
        if len([k ->:FromNote:->]) == 0 {
            del k;
        }
    }
}

impl get_graph(course_id: str) -> GraphView {
    c = find_course(course_id);
    concepts = sorted(course_concepts(c), key=lambda (k: Concept) -> str { k.name.lower() });
    links: list[LinkInfo] = [];
    for k in concepts {
        for e in [edge k ->:Relates:->] {
            ends = [e -->];
            if len(ends) > 0 {
                links.append(
                    LinkInfo(
                        source=k.uid,
                        target=ends[0].uid,
                        kind=e.kind,
                        reason=e.reason,
                        suggested=e.suggested,
                    ),
                );
            }
        }
    }
    return GraphView(concepts=[concept_info(k) for k in concepts], links=links);
}

impl suggest_links(course_id: str) -> LinkSuggestions {
    c = find_course(course_id);
    concepts = course_concepts(c);
    if len(concepts) < 2 {
        return LinkSuggestions(error="Add notes with at least two concepts first.");
    }
    names = [f"{k.name}: {k.definition[:160]}" for k in concepts[:250]];
    existing: list[str] = [];
    for k in concepts {
        for e in [edge k ->:Relates:->] {
            ends = [e -->];
            if len(ends) > 0 {
                existing.append(f"{k.name} -> {e.kind.replace('_of', '')} -> {ends[0].name}");
            }
        }
    }
    excerpt = "\n\n".join([
        f"# {n.title}\n{n.text[:3000]}"
        for n in [c ->:HasNote:->]
        if n.text != ""
    ])[:14000];
    try {
        found = suggest_missing_links(names, existing[:400], excerpt);
    } except ByError as err {
        return LinkSuggestions(error="The AI could not suggest links right now. " + ai_reason(err));
    }
    by_key: dict[str, Concept] = {};
    for k in concepts {
        by_key[k.key] = k;
    }
    out: list[LinkInfo] = [];
    for f in found.links {
        a: Concept | None = by_key.get(concept_key(f.from_concept));
        b: Concept | None = by_key.get(concept_key(f.to_concept));
        if a is None or b is None or a == b or link_exists(a, b) {
            continue;
        }
        out.append(
            LinkInfo(
                source=a.uid,
                target=b.uid,
                kind=link_kind_name(f.relation),
                reason=clean_name(f.reason, 200),
                suggested=True,
            ),
        );
    }
    return LinkSuggestions(links=out);
}

impl add_link(course_id: str, source: str, target: str, kind: str) -> Outcome {
    c = find_course(course_id);
    a = find_concept(c, source);
    b = find_concept(c, target);
    if kind not in ["prerequisite_of", "part_of", "related_to"] {
        return Outcome(ok=False, error="Unknown kind of link.");
    }
    if a == b {
        return Outcome(ok=False, error="A concept cannot link to itself.");
    }
    if link_exists(a, b) {
        return Outcome(ok=True);
    }
    a +>:Relates(kind=kind, suggested=True):+> b;
    return Outcome(ok=True);
}

impl remove_link(course_id: str, source: str, target: str) -> Outcome {
    c = find_course(course_id);
    a = find_concept(c, source);
    b = find_concept(c, target);
    a del ->:Relates:-> b;
    b del ->:Relates:-> a;
    return Outcome(ok=True);
}

impl merge_duplicates(c: Course, pairs: list[DuplicatePair]) -> int {
    by_key: dict[str, Concept] = {};
    for k in course_concepts(c) {
        by_key[k.key] = k;
    }
    merged = 0;
    for pair in pairs {
        dup: Concept | None = by_key.get(concept_key(pair.duplicate));
        keep: Concept | None = by_key.get(concept_key(pair.keep));
        if dup is None or keep is None or dup == keep {
            continue;
        }
        for n in [dup ->:FromNote:->] {
            if n not in [keep ->:FromNote:->] {
                keep +>:FromNote:+> n;
            }
        }
        for e in [edge dup ->:Relates:->] {
            ends = [e -->];
            if len(ends) > 0 and ends[0] != keep and not link_exists(keep, ends[0]) {
                keep +>:Relates(kind=e.kind, reason=e.reason, suggested=e.suggested):+> ends[0];
            }
        }
        for e in [edge dup <-:Relates:<-] {
            starts = [e <--];
            if len(starts) > 0 and starts[0] != keep and not link_exists(starts[0], keep) {
                starts[0] +>:Relates(kind=e.kind, reason=e.reason, suggested=e.suggested):+> keep;
            }
        }
        if dup.reviews > keep.reviews {
            keep.mastery = dup.mastery;
            keep.reviews = dup.reviews;
            keep.interval = dup.interval;
            keep.next_review = dup.next_review;
            keep.last_score = dup.last_score;
        }
        if dup.name.lower() not in keep.definition.lower() {
            keep.definition = clean_name(keep.definition + f" Also called {dup.name}.", 700);
        }
        by_key.pop(dup.key, None);
        del dup;
        merged += 1;
    }
    return merged;
}
