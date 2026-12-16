impl find_concept(course: Course, name: str) -> Concept | None {
    key = concept_key(name);
    if key == "" {
        return None;
    }
    for c in course_concepts(course) {
        if c.key == key {
            return c;
        }
    }
    return None;
}

impl has_link(a: Concept, b: Concept) -> bool {
    return len([a ->:Relation:-> b]) > 0 or len([b ->:Relation:-> a]) > 0;
}

impl brief(c: Concept) -> ConceptBrief {
    return ConceptBrief(name=c.name, definition=c.definition);
}

impl save_concepts(course: Course, note: Note, found: FoundConcepts) -> list[Concept] {
    mine: list[Concept] = [];
    now = time.time();
    for f in found.concepts {
        name = " ".join(f.name.split());
        if name == "" {
            continue;
        }
        hit: Concept | None = None;
        if f.same_as.strip() != "" {
            hit = find_concept(course, f.same_as);
        }
        if hit is None {
            hit = find_concept(course, name);
        }
        level = f.difficulty.name.lower();
        if hit is None {
            made = Concept(
                name=name[0:80],
                key=concept_key(name),
                definition=f.definition.strip(),
                difficulty=level,
                created=now,
            );
            course ++> made;
            hit = made;
        } elif hit.definition == "" {
            hit.definition = f.definition.strip();
        }
        if hit is not None {
            if len([note ->:Covers:-> hit]) == 0 {
                note +>:Covers:+> hit;
            }
            if hit not in mine {
                mine.append(hit);
            }
        }
    }
    return mine;
}

impl save_links(course: Course, links: FoundLinks) -> int {
    made = 0;
    for l in links.links {
        a = find_concept(course, l.source);
        b = find_concept(course, l.target);
        if a is None or b is None or a is b {
            continue;
        }
        if has_link(a, b) {
            continue;
        }
        a +>:Relation(kind=KINDS.get(l.kind.name, "related_to"), reason=l.reason[0:200]):+> b;
        made += 1;
    }
    return made;
}

impl process_note(course_id: str, note_id: str) -> Iterator[Progress] {
    c = owned_course(course_id);
    n = owned_note(c, note_id);
    n.status = "processing";
    n.error = "";
    commit();
    try {
        f = n.file;
        if n.kind != "text" and f is not None {
            yield Progress(stage="reading", message="Reading your notes...", percent=8);
            read = read_document(f);
            n.text = read.text.strip();
            if n.text == "" {
                raise ValueError("nothing readable was found in that file");
            }
            commit();
        }
        yield Progress(stage="extracting", message="Finding the key concepts...", percent=35);
        for old in [n ->:Covers:->] {
            n del ->:Covers:-> old;
        }
        prune_orphans(c);
        known = [k.name for k in course_concepts(c)][0:300];
        found = extract_concepts(n.title, n.text[0:NOTE_LIMIT], known);
        mine = save_concepts(c, n, found);
        commit();
        yield Progress(
            stage="linking",
            message=f"Found {len(mine)} concepts. Linking them together...",
            percent=65,
        );
        others = [k.name for k in course_concepts(c) if k not in mine][0:150];
        if len(mine) > 1 or len(others) > 0 {
            links = link_concepts(n.text[0:NOTE_LIMIT], [brief(k) for k in mine], others);
            made = save_links(c, links);
            yield Progress(stage="linking", message=f"Added {made} links.", percent=92);
        }
        n.status = "ready";
        commit();
        yield Progress(
            stage="done",
            message=f"Done: {len(mine)} concepts from this note.",
            percent=100,
            done=True,
        );
    } except Exception as e {
        n.status = "failed";
        n.error = f"The AI could not process this note: {ai_problem(e)}. Use Retry to try again.";
        commit();
        yield Progress(stage="failed", message=n.error, percent=100, failed=True);
    }
}

impl get_graph(course_id: str) -> ConceptGraph {
    c = owned_course(course_id);
    return ConceptGraph(
        concepts=[concept_info(k) for k in course_concepts(c)],
        links=[link_info(e) for e in course_links(c)],
    );
}

impl suggest_missing_links(course_id: str) -> list[LinkSuggestion] {
    c = owned_course(course_id);
    concepts = course_concepts(c);
    if len(concepts) < 2 {
        raise RemoteRejected(detail="Add notes with at least two concepts first.");
    }
    existing: list[str] = [];
    for e in course_links(c) {
        existing.append(f"{[e <--][0].name} -> {[e -->][0].name} ({e.kind})");
    }
    try {
        found = suggest_links([brief(k) for k in concepts[0:150]], existing[0:400]);
    } except Exception as err {
        raise RemoteRejected(
            detail=f"The AI could not suggest links: {ai_problem(err)}. Please retry."
        );
    }
    out: list[LinkSuggestion] = [];
    seen: list[str] = [];
    for l in found.links {
        a = find_concept(c, l.source);
        b = find_concept(c, l.target);
        if a is None or b is None or a is b or has_link(a, b) {
            continue;
        }
        pair = jid(a) + jid(b);
        if pair in seen {
            continue;
        }
        seen.append(pair);
        out.append(
            LinkSuggestion(
                source=jid(a),
                target=jid(b),
                source_name=a.name,
                target_name=b.name,
                kind=KINDS.get(l.kind.name, "related_to"),
                reason=l.reason[0:200],
            ),
        );
    }
    return out;
}

impl add_link(course_id: str, source: str, target: str, kind: str, reason: str = "") -> LinkInfo {
    c = owned_course(course_id);
    a = owned_concept(c, source);
    b = owned_concept(c, target);
    if a is b {
        raise RemoteRejected(detail="A concept cannot link to itself.");
    }
    if kind not in ["prerequisite_of", "part_of", "related_to"] {
        raise RemoteRejected(detail="Unknown kind of link.");
    }
    if has_link(a, b) {
        raise RemoteRejected(detail="Those concepts are already linked.");
    }
    a +>:Relation(kind=kind, reason=reason[0:200]):+> b;
    return link_info([edge a ->:Relation:-> b][0]);
}

impl remove_link(course_id: str, link_id: str) -> bool {
    c = owned_course(course_id);
    for e in course_links(c) {
        if jid(e) == link_id {
            a = [e <--][0];
            b = [e -->][0];
            a del ->:Relation:-> b;
            return True;
        }
    }
    raise RemoteRejected(detail="That link was not found.");
}
