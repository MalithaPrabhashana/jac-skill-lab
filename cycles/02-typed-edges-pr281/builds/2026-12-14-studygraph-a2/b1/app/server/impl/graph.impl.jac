impl now -> float {
    return time.time();
}

impl my_courses -> list[Course] {
    found: list[Course] = [root --> [?:Course]];
    return sorted(found, key=lambda (c: Course) -> float { c.created });
}

impl owned_course(id: str) -> Course {
    for c in [root --> [?:Course]] {
        if jid(c) == id {
            return c;
        }
    }
    raise RemoteRejected(detail="That course does not exist, or is not yours.");
}

impl notes_of(course: Course) -> list[Note] {
    found: list[Note] = [course --> [?:Note]];
    return sorted(found, key=lambda (n: Note) -> float { -n.created });
}

impl owned_note(course: Course, id: str) -> Note {
    for n in [course --> [?:Note]] {
        if jid(n) == id {
            return n;
        }
    }
    raise RemoteRejected(detail="That note does not exist in this course.");
}

impl note_info(n: Note, busy: bool = False) -> NoteInfo {
    return NoteInfo(
        id=jid(n),
        title=n.title,
        kind=n.kind,
        status=n.status,
        error=n.error,
        created=n.created,
        chars=len(n.text),
        concepts=n.concept_count,
        file=n.file,
        preview=n.text[:280],
        busy=busy,
    );
}

impl course_info(c: Course) -> CourseInfo {
    return CourseInfo(
        id=jid(c),
        name=c.name,
        created=c.created,
        notes=len([c --> [?:Note]]),
        concepts=len([c --> [?:Concept]]),
        mastery=course_mastery(c),
    );
}

impl clean_name(text: str, most: int) -> str {
    return re.sub(r"\s+", " ", text).strip()[:most];
}

impl remove_course(c: Course) {
    for n in [c -->] {
        remove(n);
    }
    remove(c);
}

impl concepts_of(course: Course) -> list[Concept] {
    found: list[Concept] = [course --> [?:Concept]];
    return found;
}

impl owned_concept(course: Course, id: str) -> Concept {
    for x in [course --> [?:Concept]] {
        if jid(x) == id {
            return x;
        }
    }
    raise RemoteRejected(detail="That concept does not exist in this course.");
}

impl concept_info(c: Concept) -> ConceptInfo {
    return ConceptInfo(
        id=jid(c),
        name=c.name,
        definition=c.definition,
        difficulty=c.difficulty,
        mastery=c.mastery,
        reviews=c.reviews,
        next_review=c.next_review,
        last_score=c.last_score,
        sources=list(c.sources),
    );
}

impl name_key(name: str) -> str {
    text = re.sub(r"\([^)]*\)", " ", name.lower());
    text = re.sub(r"[^a-z0-9]+", " ", text).strip();
    for lead in ["the ", "a ", "an "] {
        if text.startswith(lead) {
            text = text[len(lead):];
        }
    }
    words = text.split();
    if len(words) == 0 {
        return "";
    }
    last = words[-1];
    if len(last) > 4 and last.endswith("ies") {
        last = last[:-3] + "y";
    } elif len(last) > 3
        and last.endswith("s")
        and not (last.endswith("ss") or last.endswith("us") or last.endswith("is"))
    {
        last = last[:-1];
    }
    words[-1] = last;
    return " ".join(words);
}

impl link_infos(course: Course) -> list[LinkInfo] {
    out: list[LinkInfo] = [];
    for a in [course --> [?:Concept]] {
        for e in [edge a ->:Rel:->] {
            ends: list[Concept] = [e -->];
            if len(ends) > 0 {
                out.append(LinkInfo(source=jid(a), target=jid(ends[0]), kind=e.kind));
            }
        }
    }
    return out;
}

impl linked(a: Concept, b: Concept) -> bool {
    return len([edge a ->:Rel:-> b]) > 0 or len([edge b ->:Rel:-> a]) > 0;
}

impl connect(a: Concept, b: Concept, kind: str) -> bool {
    if jid(a) == jid(b) or linked(a, b) {
        return False;
    }
    a +>:Rel(kind=kind):+> b;
    return True;
}

impl course_mastery(course: Course) -> float {
    found: list[Concept] = [course --> [?:Concept]];
    if len(found) == 0 {
        return 0.0;
    }
    return round(sum([x.mastery for x in found]) / len(found), 3);
}

impl forget_source(course: Course, note_id: str) {
    for x in [course --> [?:Concept]] {
        if note_id in x.sources {
            x.sources = [s for s in x.sources if s != note_id];
            if len(x.sources) == 0 {
                remove(x);
            }
        }
    }
}

impl apply_review(c: Concept, score: float) {
    s = min(max(score, 0.0), 1.0);
    if c.reviews == 0 {
        c.mastery = round(s, 3);
    } else {
        c.mastery = round(0.6 * c.mastery + 0.4 * s, 3);
    }
    c.reviews += 1;
    c.last_score = s;
    c.last_review = now();
    if s >= 0.8 {
        c.interval = 1.0 if c.interval < 1.0 else min(c.interval * 2.5, 60.0);
    } elif s >= 0.5 {
        c.interval = 1.0 if c.interval < 1.0 else min(c.interval * 1.2, 30.0);
    } else {
        c.interval = 0.0;
    }
    if c.interval <= 0.0 {
        c.next_review = now() + 600.0;
    } else {
        c.next_review = now() + c.interval * 86400.0;
    }
}

impl quizzes_of(course: Course) -> list[Quiz] {
    found: list[Quiz] = [course --> [?:Quiz]];
    return sorted(found, key=lambda (q: Quiz) -> float { q.created });
}

impl chat_of(course: Course) -> ChatLog {
    for log in [course --> [?:ChatLog]] {
        return log;
    }
    made = ChatLog();
    course ++> made;
    return made;
}
