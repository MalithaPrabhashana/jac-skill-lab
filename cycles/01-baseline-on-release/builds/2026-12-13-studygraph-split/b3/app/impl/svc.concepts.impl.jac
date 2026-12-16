impl concept_key(name: str) -> str {
    low = name.lower().strip();
    cleaned = "";
    for ch in low {
        if ch.isalnum() {
            cleaned += ch;
        } elif cleaned != "" and not cleaned.endswith(" ") {
            cleaned += " ";
        }
    }
    words: list[str] = [];
    for w in cleaned.strip().split(" ") {
        word = w;
        if len(word) > 4 and word.endswith("ies") {
            word = word[:-3] + "y";
        } elif len(word) > 3
            and word.endswith("s")
            and not (word.endswith("ss") or word.endswith("us") or word.endswith("is"))
        {
            word = word[:-1];
        }
        if word != "" {
            words.append(word);
        }
    }
    return " ".join(words);
}

impl owned_concept(course: Course, concept_id: str) -> Concept {
    for c in [course --> [?:Concept]] {
        if jid(c) == concept_id {
            return c;
        }
    }
    raise RemoteRejected(detail="That concept was not found in this course.");
}

impl concept_info(c: Concept) -> ConceptInfo {
    return ConceptInfo(
        id=jid(c),
        name=c.name,
        definition=c.definition,
        difficulty=c.difficulty,
        mastery=c.mastery,
        reviews=c.reviews,
        due=c.due,
        note_count=len(c.source_notes),
    );
}

impl course_concepts(course: Course) -> list[Concept] {
    return [course --> [?:Concept]];
}

impl brief_of(c: Concept) -> ConceptBrief {
    return ConceptBrief(name=c.name, definition=c.definition[:300]);
}

impl merge_concepts(course: Course, note: Note) -> list[Concept] {
    by_key: dict[str, Concept] = {};
    by_name: dict[str, Concept] = {};
    for c in course_concepts(course) {
        by_key[c.key] = c;
        by_name[c.name.lower()] = c;
    }
    nid = jid(note);
    touched: list[Concept] = [];
    touched_ids: set[str] = set();
    text = note.text;
    chunks: list[str] = [];
    step = 18000;
    i = 0;
    while i < len(text) and len(chunks) < 6 {
        chunks.append(text[i:i + step]);
        i += step;
    }
    for chunk in chunks {
        names = sorted([c.name for c in by_key.values()]);
        got = extract_concepts(note.title, chunk, names[:300]);
        for ex in got.concepts {
            name = ex.name.strip()[:80];
            if name == "" {
                continue;
            }
            k = concept_key(name);
            if k == "" {
                continue;
            }
            target: Concept | None = None;
            alias = ex.same_as.strip().lower();
            if alias != "" {
                target = by_name.get(alias);
                if target is None {
                    target = by_key.get(concept_key(alias));
                }
            }
            if target is None {
                target = by_key.get(k);
            }
            if target is None {
                made = Concept(
                    name=name,
                    key=k,
                    definition=ex.definition.strip(),
                    difficulty=ex.difficulty.name.lower(),
                    due=today(),
                    source_notes=[nid],
                );
                course ++> made;
                by_key[k] = made;
                by_name[name.lower()] = made;
                touched.append(made);
                touched_ids.add(jid(made));
            } else {
                if nid not in target.source_notes {
                    target.source_notes = target.source_notes + [nid];
                }
                if target.definition.strip() == "" {
                    target.definition = ex.definition.strip();
                }
                tid = jid(target);
                if tid not in touched_ids {
                    touched.append(target);
                    touched_ids.add(tid);
                }
            }
        }
    }
    return touched;
}

impl has_rel(a: Concept, b: Concept) -> bool {
    bid = jid(b);
    aid = jid(a);
    for x in [a ->:Rel:->] {
        if jid(x) == bid {
            return True;
        }
    }
    for y in [b ->:Rel:->] {
        if jid(y) == aid {
            return True;
        }
    }
    return False;
}

impl add_rel(a: Concept, b: Concept, kind: str, suggested: bool, reason: str) -> bool {
    if jid(a) == jid(b) or has_rel(a, b) {
        return False;
    }
    a +>:Rel(kind=kind, suggested=suggested, reason=reason[:200]):+> b;
    return True;
}

impl link_concepts(course: Course, focus: list[Concept]) {
    every = course_concepts(course);
    if len(every) < 2 or len(focus) == 0 {
        return;
    }
    focus_ids = set([jid(c) for c in focus]);
    ordered = focus + [c for c in every if jid(c) not in focus_ids];
    briefs = [brief_of(c) for c in ordered[:150]];
    by_name: dict[str, Concept] = {};
    for c in every {
        by_name[c.name.lower()] = c;
    }
    found = find_links(briefs, [c.name for c in focus[:60]]);
    for l in found.links {
        a = by_name.get(l.source.strip().lower());
        b = by_name.get(l.target.strip().lower());
        if a is None or b is None {
            continue;
        }
        add_rel(a, b, l.kind.name.lower(), False, l.reason);
    }
}

impl drop_note_from_concepts(course: Course, note_id: str) {
    for c in course_concepts(course) {
        if note_id in c.source_notes {
            left = [x for x in c.source_notes if x != note_id];
            if len(left) == 0 {
                remove(c);
            } else {
                c.source_notes = left;
            }
        }
    }
}

impl concept_map(course_id: str) -> ConceptMap {
    course = owned_course(course_id);
    concepts = course_concepts(course);
    infos = [concept_info(c) for c in concepts];
    links: list[LinkInfo] = [];
    for c in concepts {
        for e in [edge c ->:Rel:->] {
            ends = [e -->];
            if len(ends) == 0 {
                continue;
            }
            links.append(
                LinkInfo(
                    id=jid(e),
                    source=jid(c),
                    target=jid(ends[0]),
                    kind=e.kind,
                    suggested=e.suggested,
                ),
            );
        }
    }
    return ConceptMap(concepts=infos, links=links);
}

impl concept_detail(course_id: str, concept_id: str) -> ConceptDetail {
    course = owned_course(course_id);
    c = owned_concept(course, concept_id);
    linked: list[LinkedConcept] = [];
    for e in [edge c ->:Rel:->] {
        ends = [e -->];
        if len(ends) > 0 {
            linked.append(
                LinkedConcept(
                    id=jid(ends[0]), name=ends[0].name, kind=e.kind, outgoing=True, link_id=jid(e)
                ),
            );
        }
    }
    for e in [edge c <-:Rel:<-] {
        starts = [e <--];
        if len(starts) > 0 {
            linked.append(
                LinkedConcept(
                    id=jid(starts[0]),
                    name=starts[0].name,
                    kind=e.kind,
                    outgoing=False,
                    link_id=jid(e),
                ),
            );
        }
    }
    notes: list[NoteRef] = [];
    for n in [course --> [?:Note]] {
        if jid(n) in c.source_notes {
            notes.append(NoteRef(id=jid(n), title=n.title));
        }
    }
    return ConceptDetail(
        concept=concept_info(c),
        linked=linked,
        notes=notes,
        last_score=c.last_score,
        interval_days=c.interval_days,
    );
}

impl suggest_links(course_id: str) -> list[LinkSuggestion] {
    course = owned_course(course_id);
    every = course_concepts(course);
    if len(every) < 2 {
        return [];
    }
    by_name: dict[str, Concept] = {};
    for c in every {
        by_name[c.name.lower()] = c;
    }
    existing: list[str] = [];
    for c in every {
        for e in [edge c ->:Rel:->] {
            ends = [e -->];
            if len(ends) > 0 {
                existing.append(f"{c.name} -> {ends[0].name} ({e.kind})");
            }
        }
    }
    try {
        found = suggest_missing([brief_of(c) for c in every[:150]], existing[:400]);
    } except ByError as err {
        raise RemoteRejected(detail=friendly_error(err));
    }
    out: list[LinkSuggestion] = [];
    seen: set[str] = set();
    for l in found.links {
        a = by_name.get(l.source.strip().lower());
        b = by_name.get(l.target.strip().lower());
        if a is None or b is None {
            continue;
        }
        if jid(a) == jid(b) or has_rel(a, b) {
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
                source=a.name,
                target_id=jid(b),
                target=b.name,
                kind=l.kind.name.lower(),
                reason=l.reason,
            ),
        );
    }
    return out;
}

impl add_link(course_id: str, source_id: str, target_id: str, kind: str) -> LinkInfo {
    course = owned_course(course_id);
    a = owned_concept(course, source_id);
    b = owned_concept(course, target_id);
    if kind not in ["prerequisite_of", "part_of", "related_to"] {
        raise RemoteRejected(detail="Unknown kind of link.");
    }
    if not add_rel(a, b, kind, True, "") {
        raise RemoteRejected(detail="Those concepts are already linked.");
    }
    made = [edge a ->:Rel:->];
    eid = "";
    for e in made {
        ends = [e -->];
        if len(ends) > 0 and jid(ends[0]) == target_id {
            eid = jid(e);
        }
    }
    return LinkInfo(id=eid, source=source_id, target=target_id, kind=kind, suggested=True);
}

impl delete_link(course_id: str, source_id: str, target_id: str) -> bool {
    course = owned_course(course_id);
    a = owned_concept(course, source_id);
    b = owned_concept(course, target_id);
    a del ->:Rel:-> b;
    return True;
}
