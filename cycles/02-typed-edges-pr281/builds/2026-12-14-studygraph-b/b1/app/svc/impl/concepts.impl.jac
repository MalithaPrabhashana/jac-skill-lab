impl concept_key(name: str) -> str {
    words = re.sub(r"[^a-z0-9 ]+", " ", name.lower()).split();
    keyed: list[str] = [];
    for w in words {
        if len(w) > 3
            and w.endswith("s")
            and not w.endswith("ss")
            and not w.endswith("is")
            and not w.endswith("us")
        {
            keyed.append(w[:-1]);
        } else {
            keyed.append(w);
        }
    }
    return " ".join(keyed);
}

impl kind_name(kind: LinkKind) -> str {
    return kind.name.lower();
}

impl concept_view(k: Concept) -> ConceptView {
    return ConceptView(
        id=jid(k),
        name=k.name,
        definition=k.definition,
        difficulty=k.difficulty,
        mastery=k.mastery,
        reviews=k.reviews,
        due=k.due,
        sources=len([k ->:FromNote:->]),
        links=len([k ->:Relates:->]) + len([k <-:Relates:<-]),
    );
}

impl has_link(a: Concept, b: Concept) -> bool {
    return b in [a ->:Relates:->] or a in [b ->:Relates:->];
}

impl chunks_of(text: str) -> list[str] {
    if len(text) <= CHUNK_CHARS {
        return [text];
    }
    parts: list[str] = [];
    start = 0;
    while start < len(text) {
        end = min(len(text), start + CHUNK_CHARS);
        if end < len(text) {
            cut = text.rfind("\n", start + CHUNK_CHARS // 2, end);
            if cut > start {
                end = cut;
            }
        }
        parts.append(text[start:end]);
        start = end;
    }
    return parts;
}

impl ingest_concepts(course: Course, n: Note) -> list[Concept] {
    existing = [course ->:HasConcept:->];
    by_name: dict[str, Concept] = {};
    by_key: dict[str, Concept] = {};
    for k in existing {
        by_name[k.name] = k;
        by_key[concept_key(k.name)] = k;
    }
    found: list[Concept] = [];
    for part in chunks_of(n.text) {
        got = extract_concepts(part, n.title, sorted(by_name.keys())[:400]);
        for fc in got.concepts {
            name = fc.name.strip()[:80];
            if name == "" {
                continue;
            }
            match_: Concept | None = None;
            if fc.same_as != "" and fc.same_as in by_name {
                match_ = by_name[fc.same_as];
            } elif concept_key(name) in by_key {
                match_ = by_key[concept_key(name)];
            }
            if match_ is None {
                made = course +>:HasConcept:+> Concept(
                    name=name,
                    definition=fc.definition.strip(),
                    difficulty=fc.difficulty.name.lower(),
                    created=now(),
                );
                by_name[name] = made;
                by_key[concept_key(name)] = made;
                match_ = made;
            } elif match_.definition == "" {
                match_.definition = fc.definition.strip();
            }
            if n not in [match_ ->:FromNote:->] {
                match_ +>:FromNote:+> n;
            }
            if match_ not in found {
                found.append(match_);
            }
        }
    }
    return found;
}

impl add_link(
    course: Course, by_name: dict[str, Concept], fl: FoundLink, suggested: bool
) -> LinkView | None {
    a = by_name.get(fl.source.strip(), None);
    b = by_name.get(fl.target.strip(), None);
    if a is None or b is None or a == b or has_link(a, b) {
        return None;
    }
    a +>:Relates(kind=kind_name(fl.kind), suggested=suggested):+> b;
    return LinkView(
        source=jid(a),
        target=jid(b),
        kind=kind_name(fl.kind),
        reason=fl.reason,
        source_name=a.name,
        target_name=b.name,
    );
}

impl link_concepts(course: Course, n: Note, focus: list[Concept]) -> int {
    if len(focus) == 0 {
        return 0;
    }
    every = [course ->:HasConcept:->];
    by_name: dict[str, Concept] = {};
    for k in every {
        by_name[k.name] = k;
    }
    shown = [ConceptBrief(name=k.name, definition=k.definition[:200]) for k in every[:250]];
    got = find_links(n.text[:CHUNK_CHARS], shown, [k.name for k in focus]);
    added = 0;
    for fl in got.links {
        if add_link(course, by_name, fl, False) is not None {
            added += 1;
        }
    }
    return added;
}

impl excerpt_for(text: str, name: str) -> str {
    low = text.lower();
    at = low.find(name.lower());
    if at < 0 {
        first = name.split()[0].lower() if name.split() else "";
        at = low.find(first) if len(first) > 3 else -1;
    }
    if at < 0 {
        return text[:240].strip();
    }
    start = max(0, at - 120);
    end = min(len(text), at + 220);
    return ("…" if start > 0 else "") + text[start:end].strip() + ("…" if end < len(text) else "");
}

impl concept_map(course_id: str) -> ConceptMap {
    c = my_course(course_id);
    concepts = [c ->:HasConcept:->];
    links: list[LinkView] = [];
    for k in concepts {
        for e in [edge k ->:Relates:->] {
            others = [e -->];
            if others {
                o = others[0];
                links.append(LinkView(source=jid(k), target=jid(o), kind=e.kind));
            }
        }
    }
    return ConceptMap(concepts=[concept_view(k) for k in concepts], links=links);
}

impl concept_detail(course_id: str, concept_id: str) -> ConceptDetail {
    c = my_course(course_id);
    k = course_concept(c, concept_id);
    linked: list[LinkedConcept] = [];
    for e in [edge k ->:Relates:->] {
        for o in [e -->] {
            if isinstance(o, Concept) {
                linked.append(
                    LinkedConcept(
                        id=jid(o),
                        name=o.name,
                        kind=e.kind,
                        outgoing=True,
                        mastery=o.mastery,
                        reviews=o.reviews,
                    ),
                );
            }
        }
    }
    for e in [edge k <-:Relates:<-] {
        for o in [e <--] {
            if isinstance(o, Concept) {
                linked.append(
                    LinkedConcept(
                        id=jid(o),
                        name=o.name,
                        kind=e.kind,
                        outgoing=False,
                        mastery=o.mastery,
                        reviews=o.reviews,
                    ),
                );
            }
        }
    }
    sources = [
        SourceNote(id=jid(n), title=n.title, excerpt=excerpt_for(n.text, k.name))
        for n in [k ->:FromNote:->]
    ];
    return ConceptDetail(
        concept=concept_view(k), linked=linked, sources=sources, last_score=k.last_score
    );
}

impl suggest_missing_links(course_id: str) -> list[LinkView] {
    c = my_course(course_id);
    every = [c ->:HasConcept:->];
    if len(every) < 2 {
        raise RemoteRejected(detail="Add notes with at least two concepts first.");
    }
    by_name: dict[str, Concept] = {};
    for k in every {
        by_name[k.name] = k;
    }
    existing: list[str] = [];
    for k in every {
        for e in [edge k ->:Relates:->] {
            for o in [e -->] {
                if isinstance(o, Concept) {
                    existing.append(f"{k.name} -> {o.name} ({e.kind})");
                }
            }
        }
    }
    shown = [ConceptBrief(name=k.name, definition=k.definition[:200]) for k in every[:250]];
    try {
        got = suggest_links(shown, existing[:600]);
    } except ByError as err {
        raise RemoteRejected(
            detail="The AI could not suggest links right now. Please try again. ("
                + str(err)[:160]
                + ")",
        );
    }
    out: list[LinkView] = [];
    for fl in got.links {
        a = by_name.get(fl.source.strip(), None);
        b = by_name.get(fl.target.strip(), None);
        if a is None or b is None or a == b or has_link(a, b) {
            continue;
        }
        out.append(
            LinkView(
                source=jid(a),
                target=jid(b),
                kind=kind_name(fl.kind),
                reason=fl.reason,
                source_name=a.name,
                target_name=b.name,
            ),
        );
    }
    return out;
}

impl accept_link(course_id: str, source_id: str, target_id: str, kind: str) -> LinkView {
    c = my_course(course_id);
    a = course_concept(c, source_id);
    b = course_concept(c, target_id);
    if kind not in ["prerequisite_of", "part_of", "related_to"] {
        raise RemoteRejected(detail="Unknown link kind.");
    }
    if a == b {
        raise RemoteRejected(detail="A concept cannot link to itself.");
    }
    if not has_link(a, b) {
        a +>:Relates(kind=kind, suggested=True):+> b;
    }
    return LinkView(
        source=jid(a), target=jid(b), kind=kind, source_name=a.name, target_name=b.name
    );
}
