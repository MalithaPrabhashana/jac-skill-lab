impl concept_key(name: str) -> str {
    words = re.findall(r"[a-z0-9]+", name.lower());
    out: list[str] = [];
    for w in words {
        if len(w) > 3
            and w.endswith("s")
            and not (w.endswith("ss") or w.endswith("is") or w.endswith("us"))
        {
            out.append(w[0:len(w) - 1]);
        } else {
            out.append(w);
        }
    }
    return " ".join(out);
}

impl owned_course(course_id: str) -> Course {
    for c in [root --> [?:Course]] {
        if jid(c) == course_id {
            return c;
        }
    }
    raise RemoteRejected(detail="That course was not found.");
}

impl owned_note(course: Course, note_id: str) -> Note {
    for n in [course --> [?:Note]] {
        if jid(n) == note_id {
            return n;
        }
    }
    raise RemoteRejected(detail="That note was not found.");
}

impl owned_concept(course: Course, concept_id: str) -> Concept {
    for c in [course --> [?:Concept]] {
        if jid(c) == concept_id {
            return c;
        }
    }
    raise RemoteRejected(detail="That concept was not found.");
}

impl course_notes(course: Course) -> list[Note] {
    return [course --> [?:Note]];
}

impl course_concepts(course: Course) -> list[Concept] {
    return [course --> [?:Concept]];
}

impl course_links(course: Course) -> list[Relation] {
    found: list[Relation] = [];
    for c in course_concepts(course) {
        found.extend([edge c ->:Relation:->]);
    }
    return found;
}

impl mastery_band(mastery: float) -> str {
    if mastery >= 0.75 {
        return "strong";
    }
    if mastery >= 0.4 {
        return "learning";
    }
    return "weak";
}

impl course_mastery(course: Course) -> float {
    cs = course_concepts(course);
    if len(cs) == 0 {
        return 0.0;
    }
    return sum([c.mastery for c in cs]) / len(cs);
}

impl course_info(c: Course) -> CourseInfo {
    return CourseInfo(
        id=jid(c),
        name=c.name,
        created=c.created,
        notes=len(course_notes(c)),
        concepts=len(course_concepts(c)),
        mastery=course_mastery(c),
    );
}

impl note_info(n: Note) -> NoteInfo {
    url = "";
    f = n.file;
    if f is not None {
        url = f.url();
    }
    return NoteInfo(
        id=jid(n),
        title=n.title,
        kind=n.kind,
        status=n.status,
        error=n.error,
        created=n.created,
        chars=len(n.text),
        concepts=len([n ->:Covers:->]),
        file_url=url,
    );
}

impl concept_info(c: Concept) -> ConceptInfo {
    return ConceptInfo(
        id=jid(c),
        name=c.name,
        definition=c.definition,
        difficulty=c.difficulty,
        mastery=c.mastery,
        band=mastery_band(c.mastery),
        reviews=c.reviews,
        next_review=c.next_review,
        last_score=c.last_score,
        sources=[NoteRef(id=jid(n), title=n.title) for n in [c <-:Covers:<-]],
    );
}

impl link_info(e: Relation) -> LinkInfo {
    return LinkInfo(
        id=jid(e), source=jid([e <--][0]), target=jid([e -->][0]), kind=e.kind, reason=e.reason
    );
}

impl prune_orphans(course: Course) -> int {
    gone = 0;
    for c in course_concepts(course) {
        if len([c <-:Covers:<-]) == 0 {
            remove(c);
            gone += 1;
        }
    }
    return gone;
}

impl clean_name(name: str, what: str) -> str {
    cleaned = " ".join(name.split());
    if cleaned == "" {
        raise RemoteRejected(detail=f"Give the {what} a name.");
    }
    if len(cleaned) > 120 {
        raise RemoteRejected(detail=f"That {what} name is too long: 120 characters at most.");
    }
    return cleaned;
}
