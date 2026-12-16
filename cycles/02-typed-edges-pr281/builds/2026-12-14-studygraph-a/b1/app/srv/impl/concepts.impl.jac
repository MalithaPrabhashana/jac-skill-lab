impl norm_name(name: str) -> str {
    s = re.sub(r"[^a-z0-9 ]+", " ", name.lower());
    words: list[str] = [];
    for w in s.split() {
        if len(w) > 3 and w.endswith("ies") {
            w = w[:-3] + "y";
        } elif len(w) > 3
            and w.endswith("s")
            and not w.endswith("ss")
            and not w.endswith("us")
            and not w.endswith("is")
        {
            w = w[:-1];
        }
        if w not in ["the", "a", "an"] {
            words.append(w);
        }
    }
    return " ".join(words);
}

impl level_name(l: Level) -> str {
    if l == Level.EASY {
        return "easy";
    }
    if l == Level.HARD {
        return "hard";
    }
    return "medium";
}

impl relation_name(r: Relation) -> str {
    if r == Relation.PREREQUISITE_OF {
        return "prerequisite of";
    }
    if r == Relation.PART_OF {
        return "part of";
    }
    return "related to";
}

impl by_key(c: Course) -> dict[str, Concept] {
    found: dict[str, Concept] = {};
    for k in course_concepts(c) {
        found[norm_name(k.name)] = k;
    }
    return found;
}

impl split_text(text: str, most: int = 12000) -> list[str] {
    if len(text) <= most {
        return [text];
    }
    parts: list[str] = [];
    current = "";
    for para in text.split("\n\n") {
        if len(current) + len(para) + 2 > most and current != "" {
            parts.append(current);
            current = "";
        }
        while len(para) > most {
            parts.append(para[:most]);
            para = para[most:];
        }
        current = (current + "\n\n" + para) if current != "" else para;
    }
    if current.strip() != "" {
        parts.append(current);
    }
    return parts;
}

impl ingest(c: Course, n: Note, drafts: list[ConceptDraft]) -> list[str] {
    known = by_key(c);
    touched: list[str] = [];
    mentioned = [k.id for k in [n ->:Mentions:->]];
    for d in drafts {
        name = " ".join(d.name.split())[:80];
        key = norm_name(name);
        if key == "" {
            continue;
        }
        k: Concept | None = known.get(key, None);
        if k is None {
            made = Concept(
                id=new_id(),
                name=name,
                definition=d.definition.strip(),
                difficulty=level_name(d.difficulty),
                created=now_iso(),
            );
            c ++> made;
            known[key] = made;
            k = made;
        }
        kept: Concept = k;
        if kept.definition == "" and d.definition.strip() != "" {
            kept.definition = d.definition.strip();
        }
        if kept.id not in mentioned {
            n +>:Mentions:+> kept;
            mentioned.append(kept.id);
        }
        if kept.name not in touched {
            touched.append(kept.name);
        }
    }
    return touched;
}

impl briefs(c: Course) -> list[ConceptBrief] {
    return [ConceptBrief(name=k.name, definition=k.definition[:220]) for k in course_concepts(c)];
}

impl has_link(a: Concept, b: Concept) -> bool {
    return b in [a ->:Relates:->] or a in [b ->:Relates:->];
}

impl save_links(c: Course, drafts: list[LinkDraft], suggested: bool = False) -> int {
    known = by_key(c);
    added = 0;
    for d in drafts {
        a: Concept | None = known.get(norm_name(d.source), None);
        b: Concept | None = known.get(norm_name(d.target), None);
        if a is None or b is None {
            continue;
        }
        src: Concept = a;
        dst: Concept = b;
        if src.id == dst.id or has_link(src, dst) {
            continue;
        }
        src +>:Relates(kind=relation_name(d.relation), suggested=suggested):+> dst;
        added += 1;
    }
    return added;
}

impl link_concepts(c: Course, focus: list[str]) -> int {
    if len(focus) == 0 or len(course_concepts(c)) < 2 {
        return 0;
    }
    return save_links(c, find_links(briefs(c), focus));
}

impl find_concept(c: Course, concept_id: str) -> Concept {
    for k in course_concepts(c) {
        if k.id == concept_id {
            return k;
        }
    }
    raise RemoteRejected(detail="That concept was not found.");
}

impl concept_map(course_id: str) -> MapData {
    c = my_course(course_id);
    concepts = course_concepts(c);
    nodes: list[MapNode] = [];
    links: list[MapLink] = [];
    for k in concepts {
        outs = [edge k ->:Relates:->];
        ins = [k <-:Relates:<-];
        nodes.append(
            MapNode(
                id=k.id,
                name=k.name,
                difficulty=k.difficulty,
                mastery=k.mastery,
                reviews=k.reviews,
                degree=len(outs) + len(ins),
            ),
        );
        for e in outs {
            ends = [e -->];
            if len(ends) > 0 {
                t = ends[0];
                if isinstance(t, Concept) {
                    links.append(
                        MapLink(source=k.id, target=t.id, kind=e.kind, suggested=e.suggested)
                    );
                }
            }
        }
    }
    return MapData(concepts=nodes, links=links);
}

impl concept_detail(course_id: str, concept_id: str) -> ConceptDetail {
    c = my_course(course_id);
    k = find_concept(c, concept_id);
    sources = [SourceRef(id=n.id, title=n.title) for n in [k <-:Mentions:<-]];
    refs: list[LinkRef] = [];
    for e in [edge k ->:Relates:->] {
        for t in [e -->] {
            if isinstance(t, Concept) {
                refs.append(
                    LinkRef(id=t.id, name=t.name, kind=e.kind, outgoing=True, mastery=t.mastery)
                );
            }
        }
    }
    for e in [edge k <-:Relates:<-] {
        for s in [e <--] {
            if isinstance(s, Concept) {
                refs.append(
                    LinkRef(id=s.id, name=s.name, kind=e.kind, outgoing=False, mastery=s.mastery)
                );
            }
        }
    }
    return ConceptDetail(
        id=k.id,
        name=k.name,
        definition=k.definition,
        difficulty=k.difficulty,
        mastery=k.mastery,
        reviews=k.reviews,
        next_review=k.next_review,
        last_score=k.last_score,
        sources=sources,
        links=refs,
    );
}

impl suggest_missing_links(course_id: str) -> list[LinkSuggestion] {
    c = my_course(course_id);
    concepts = course_concepts(c);
    if len(concepts) < 3 {
        raise RemoteRejected(
            detail="Add more notes first: suggestions need at least three concepts."
        );
    }
    existing: list[str] = [];
    for k in concepts {
        for e in [edge k ->:Relates:->] {
            for t in [e -->] {
                if isinstance(t, Concept) {
                    existing.append(f"{k.name} -> {e.kind} -> {t.name}");
                }
            }
        }
    }
    try {
        drafts = suggest_links(briefs(c), existing);
    } except ByError as failure {
        raise RemoteRejected(
            detail="The AI could not suggest links right now. Try again in a moment."
        );
    }
    known = by_key(c);
    found: list[LinkSuggestion] = [];
    seen: list[str] = [];
    for d in drafts {
        a: Concept | None = known.get(norm_name(d.source), None);
        b: Concept | None = known.get(norm_name(d.target), None);
        if a is None or b is None {
            continue;
        }
        src: Concept = a;
        dst: Concept = b;
        pair = src.id + dst.id;
        if src.id == dst.id or has_link(src, dst) or pair in seen {
            continue;
        }
        seen.append(pair);
        found.append(
            LinkSuggestion(
                source_id=src.id,
                source=src.name,
                target_id=dst.id,
                target=dst.name,
                kind=relation_name(d.relation),
                reason=d.reason,
            ),
        );
    }
    return found;
}

impl add_link(course_id: str, source_id: str, target_id: str, kind: str) -> MapLink {
    c = my_course(course_id);
    a = find_concept(c, source_id);
    b = find_concept(c, target_id);
    if kind not in ["prerequisite of", "part of", "related to"] {
        raise RemoteRejected(detail="Unknown kind of link.");
    }
    if a.id == b.id {
        raise RemoteRejected(detail="A concept cannot link to itself.");
    }
    if not has_link(a, b) {
        a +>:Relates(kind=kind, suggested=True):+> b;
    }
    return MapLink(source=a.id, target=b.id, kind=kind, suggested=True);
}

impl remove_link(course_id: str, source_id: str, target_id: str) -> bool {
    c = my_course(course_id);
    a = find_concept(c, source_id);
    b = find_concept(c, target_id);
    a del ->:Relates:-> b;
    b del ->:Relates:-> a;
    return True;
}
