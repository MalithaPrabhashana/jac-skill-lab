impl today -> str {
    return date.today().isoformat();
}

impl now_stamp -> str {
    return datetime.now().isoformat(timespec="seconds");
}

impl days_from_today(n: int) -> str {
    return (date.today() + timedelta(days=n)).isoformat();
}

impl my_course(course_id: str) -> Course {
    for c in [root --> [?:Course]] {
        if jid(c) == course_id {
            return c;
        }
    }
    raise RemoteRejected(detail="That course was not found. It may have been deleted.");
}

impl course_notes(c: Course) -> list[Note] {
    return sorted([c ->:HasNote:->], key=lambda (n: Note) -> str { n.made });
}

impl course_concepts(c: Course) -> list[Concept] {
    return sorted([c ->:HasConcept:->], key=lambda (k: Concept) -> str { k.name.lower() });
}

impl find_note(c: Course, note_id: str) -> Note {
    for n in [c ->:HasNote:->] {
        if jid(n) == note_id {
            return n;
        }
    }
    raise RemoteRejected(detail="That note was not found in this course.");
}

impl find_concept(c: Course, concept_id: str) -> Concept {
    for k in [c ->:HasConcept:->] {
        if jid(k) == concept_id {
            return k;
        }
    }
    raise RemoteRejected(detail="That concept was not found in this course.");
}

impl norm_name(name: str) -> str {
    return " ".join(name.lower().replace("-", " ").replace("_", " ").split()).strip(" .:;,");
}

impl touch_activity {
    found = [root --> [?:Profile]];
    p: Profile = found[0] if found else root ++> Profile();
    d = today();
    if d not in p.days {
        p.days = p.days + [d];
    }
}

impl active_days -> list[str] {
    found = [root --> [?:Profile]];
    return found[0].days if found else [];
}

impl is_due(k: Concept) -> bool {
    return k.due == "" or k.due <= today();
}

impl concept_node(k: Concept) -> ConceptNode {
    return ConceptNode(
        id=jid(k),
        name=k.name,
        definition=k.definition,
        difficulty=k.difficulty,
        mastery=k.mastery,
        reviews=k.reviews,
        due=k.due if k.due != "" else today(),
        sources=len([k ->:FromNote:->]),
    );
}

impl note_info(n: Note) -> NoteInfo {
    doc = n.doc;
    return NoteInfo(
        id=jid(n),
        title=n.title,
        kind=n.kind,
        status=n.status,
        stage=n.stage,
        error=n.error,
        made=n.made,
        chars=len(n.text),
        concepts=len([n <-:FromNote:<-]),
        url=doc.url() if doc is not None else "",
    );
}

impl course_info(c: Course) -> CourseInfo {
    ks = [c ->:HasConcept:->];
    mastery = sum([k.mastery for k in ks]) / len(ks) if ks else 0.0;
    return CourseInfo(
        id=jid(c),
        name=c.name,
        notes=len([c ->:HasNote:->]),
        concepts=len(ks),
        mastery=round(mastery, 3),
        due=len([k for k in ks if is_due(k)]),
    );
}

impl review(k: Concept, score: float) {
    s = max(0.0, min(1.0, score));
    if k.reviews == 0 {
        k.mastery = round(s * 0.9, 3);
    } else {
        k.mastery = round(k.mastery * 0.6 + s * 0.4, 3);
    }
    k.reviews += 1;
    k.last_score = s;
    if s >= 0.6 {
        if k.interval <= 0 {
            k.interval = 1;
        } elif k.interval == 1 {
            k.interval = 3;
        } else {
            k.interval = min(60, int(round(k.interval * (1.5 + k.mastery))));
        }
    } else {
        k.interval = 1;
    }
    k.due = days_from_today(k.interval);
}
