impl new_id -> str {
    return secrets.token_hex(8);
}

impl today -> str {
    return date.today().isoformat();
}

impl now_iso -> str {
    return datetime.now(timezone.utc).isoformat(timespec="seconds");
}

impl days_from_today(n: int) -> str {
    return (date.today() + timedelta(days=n)).isoformat();
}

impl norm_key(name: str) -> str {
    k = name.lower().strip();
    k = re.sub(r"\([^)]*\)", " ", k);
    k = re.sub(r"[^a-z0-9]+", " ", k).strip();
    words: list[str] = [];
    for w in k.split() {
        if w in ["the", "a", "an", "of"] {
            continue;
        }
        if len(w) > 4 and w.endswith("ies") {
            w = w[:-3] + "y";
        } elif len(w) > 3
            and w.endswith("s")
            and not w.endswith("ss")
            and not w.endswith("is")
            and not w.endswith("us")
        {
            w = w[:-1];
        }
        words.append(w);
    }
    return " ".join(words);
}

impl find_course(course_id: str) -> Course {
    for c in [root --> [?:Course]] {
        if c.id == course_id {
            return c;
        }
    }
    raise RemoteRejected(detail="That course was not found.");
}

impl course_notes(c: Course) -> list[Note] {
    return [c --> [?:Note]];
}

impl course_concepts(c: Course) -> list[Concept] {
    return [c --> [?:Concept]];
}

impl course_quizzes(c: Course) -> list[Quiz] {
    return [c --> [?:Quiz]];
}

impl find_note(c: Course, note_id: str) -> Note {
    for n in course_notes(c) {
        if n.id == note_id {
            return n;
        }
    }
    raise RemoteRejected(detail="That note was not found.");
}

impl find_concept(c: Course, concept_id: str) -> Concept {
    for k in course_concepts(c) {
        if k.id == concept_id {
            return k;
        }
    }
    raise RemoteRejected(detail="That concept was not found.");
}

impl find_quiz(c: Course, quiz_id: str) -> Quiz {
    for q in course_quizzes(c) {
        if q.id == quiz_id {
            return q;
        }
    }
    raise RemoteRejected(detail="That quiz was not found.");
}

impl course_chat(c: Course) -> Chat {
    found = [c --> [?:Chat]];
    if len(found) > 0 {
        return found[0];
    }
    chat = Chat();
    c ++> chat;
    return chat;
}

impl study_log -> StudyLog {
    found = [root --> [?:StudyLog]];
    if len(found) > 0 {
        return found[0];
    }
    log = StudyLog();
    root ++> log;
    return log;
}

impl log_activity(what: str) {
    log = study_log();
    d = today();
    if what == "quiz" {
        q = dict(log.quizzes);
        q[d] = q.get(d, 0) + 1;
        log.quizzes = q;
    } elif what == "answer" {
        a = dict(log.answers);
        a[d] = a.get(d, 0) + 1;
        log.answers = a;
    }
    act = dict(log.active);
    act[d] = act.get(d, 0) + 1;
    log.active = act;
}

impl relations_of(k: Concept) -> list[tuple[Relates, Concept]] {
    out: list[tuple[Relates, Concept]] = [];
    for e in [edge k ->:Relates:->] {
        ends = [e -->];
        if len(ends) > 0 and isinstance(ends[0], Concept) {
            out.append((e, ends[0]));
        }
    }
    return out;
}

impl has_relation(a: Concept, b: Concept) -> bool {
    for (e, t) in relations_of(a) {
        if t.id == b.id {
            return True;
        }
    }
    for (e, t) in relations_of(b) {
        if t.id == a.id {
            return True;
        }
    }
    return False;
}

impl add_relation(a: Concept, b: Concept, kind: str) -> bool {
    if a.id == b.id or has_relation(a, b) {
        return False;
    }
    a +>:Relates(kind=kind):+> b;
    return True;
}

impl mastery_band(m: float, reviews: int) -> str {
    if reviews == 0 or m < 0.4 {
        return "weak";
    }
    if m < 0.75 {
        return "learning";
    }
    return "strong";
}

impl apply_review(k: Concept, score: float) {
    s = max(0.0, min(1.0, score));
    if k.reviews == 0 {
        k.mastery = s;
    } else {
        k.mastery = round(0.6 * k.mastery + 0.4 * s, 3);
    }
    if s >= 0.6 {
        k.reps = k.reps + 1;
        if k.reps == 1 {
            k.interval = 1;
        } elif k.reps == 2 {
            k.interval = 3;
        } else {
            k.interval = max(k.interval + 1, int(round(k.interval * k.ease)));
        }
        k.ease = min(3.0, k.ease + 0.15 * (s - 0.6));
    } else {
        k.reps = 0;
        k.interval = 1;
        k.ease = max(1.3, k.ease - 0.2);
    }
    k.reviews = k.reviews + 1;
    k.last_score = s;
    k.due = days_from_today(k.interval);
}

impl is_due(k: Concept) -> bool {
    return k.due == "" or k.due <= today();
}

impl note_refs(ids: list[str], notes: dict[str, Note]) -> list[NoteRef] {
    out: list[NoteRef] = [];
    for i in ids {
        if i in notes {
            out.append(NoteRef(id=i, title=notes[i].title));
        }
    }
    return out;
}

impl notes_by_id(c: Course) -> dict[str, Note] {
    out: dict[str, Note] = {};
    for n in course_notes(c) {
        out[n.id] = n;
    }
    return out;
}

impl concept_info(k: Concept, notes: dict[str, Note]) -> ConceptInfo {
    return ConceptInfo(
        id=k.id,
        name=k.name,
        definition=k.definition,
        difficulty=k.difficulty,
        mastery=k.mastery,
        due=k.due,
        reviews=k.reviews,
        last_score=k.last_score,
        sources=note_refs(k.source_ids, notes),
    );
}

impl note_info(n: Note, course_id: str, concept_count: int) -> NoteInfo {
    url = "";
    if n.file is not None {
        url = n.file.url();
    }
    excerpt = n.text[:220].replace("\n", " ").strip();
    return NoteInfo(
        id=n.id,
        course_id=course_id,
        title=n.title,
        kind=n.kind,
        status=n.status,
        progress=n.progress,
        stage=n.stage,
        error=n.error,
        created=n.created,
        file_url=url,
        ctype=n.ctype,
        size=n.size,
        concept_count=concept_count,
        excerpt=excerpt,
    );
}

impl course_info(c: Course) -> CourseInfo {
    concepts = course_concepts(c);
    total = 0.0;
    due = 0;
    for k in concepts {
        total += k.mastery;
        if is_due(k) {
            due += 1;
        }
    }
    avg = total / len(concepts) if len(concepts) > 0 else 0.0;
    return CourseInfo(
        id=c.id,
        name=c.name,
        created=c.created,
        note_count=len(course_notes(c)),
        concept_count=len(concepts),
        mastery=round(avg, 3),
        due_count=due,
    );
}

impl chunk_text(text: str, size: int) -> list[str] {
    paras = [p.strip() for p in re.split(r"\n\s*\n", text) if p.strip() != ""];
    chunks: list[str] = [];
    cur = "";
    for p in paras {
        while len(p) > size {
            if cur != "" {
                chunks.append(cur);
                cur = "";
            }
            chunks.append(p[:size]);
            p = p[size:];
        }
        if len(cur) + len(p) + 2 > size and cur != "" {
            chunks.append(cur);
            cur = p;
        } elif cur == "" {
            cur = p;
        } else {
            cur = cur + "\n\n" + p;
        }
    }
    if cur != "" {
        chunks.append(cur);
    }
    return chunks;
}

impl words_of(text: str) -> list[str] {
    stop = {
        "the",
        "and",
        "for",
        "with",
        "that",
        "this",
        "what",
        "which",
        "how",
        "why",
        "are",
        "is",
        "was",
        "were",
        "does",
        "did",
        "can",
        "you",
        "your",
        "from",
        "into",
        "about",
        "explain",
        "tell",
        "me",
        "of",
        "in",
        "on",
        "to",
        "a",
        "an",
        "it",
        "be",
        "as",
        "by",
        "or",
        "do",
    };
    out: list[str] = [];
    for w in re.findall(r"[a-z0-9]+", text.lower()) {
        if len(w) > 2 and w not in stop {
            out.append(w[:-1] if len(w) > 4 and w.endswith("s") else w);
        }
    }
    return out;
}

impl excerpt_for(text: str, term: str, width: int) -> str {
    if text == "" {
        return "";
    }
    low = text.lower();
    i = low.find(term.lower());
    if i < 0 {
        best = -1;
        for w in words_of(term) {
            j = low.find(w);
            if j >= 0 {
                best = j;
                break;
            }
        }
        i = best;
    }
    if i < 0 {
        return text[:width];
    }
    start = max(0, i - width // 3);
    return text[start:start + width];
}
