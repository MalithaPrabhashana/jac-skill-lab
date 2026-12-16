impl now -> float {
    return time.time();
}

impl iso(ts: float) -> str {
    if ts <= 0.0 {
        return "";
    }
    return datetime.datetime.fromtimestamp(ts).isoformat(timespec="seconds");
}

impl today -> str {
    return datetime.date.today().isoformat();
}

impl my_courses -> list[Course] {
    return [root --> [?:Course]];
}

impl find_course(course_id: str) -> Course {
    for c in my_courses() {
        if jid(c) == course_id {
            return c;
        }
    }
    raise RemoteRejected(detail="That course was not found.");
}

impl course_of_note(n: Note) -> Course | None {
    owners = [n <-:HasNote:<-];
    if len(owners) == 0 {
        return None;
    }
    mine = my_courses();
    for c in owners {
        if c in mine {
            return c;
        }
    }
    return None;
}

impl find_note(note_id: str) -> Note {
    n = jobj(note_id);
    if isinstance(n, Note) {
        if course_of_note(n) is not None {
            return n;
        }
    }
    raise RemoteRejected(detail="That note was not found.");
}

impl course_info(c: Course) -> CourseInfo {
    concepts = [c ->:HasConcept:->];
    total = 0.0;
    due = 0;
    t = now();
    for k in concepts {
        total += k.mastery;
        if k.due <= t {
            due += 1;
        }
    }
    avg = total / len(concepts) if len(concepts) > 0 else 0.0;
    return CourseInfo(
        id=jid(c),
        name=c.name,
        created=iso(c.created),
        note_count=len([c ->:HasNote:->]),
        concept_count=len(concepts),
        mastery=round(avg, 3),
        due_count=due,
    );
}

impl note_info(n: Note) -> NoteInfo {
    url = "";
    size = len(n.text);
    if n.file is not None {
        url = n.file.url();
        size = n.file.size;
    }
    return NoteInfo(
        id=jid(n),
        title=n.title,
        kind=n.kind,
        status=n.status,
        stage=n.stage,
        error=n.error,
        active=jid(n) in active_notes,
        concept_count=len([n <-:FromNote:<-]),
        size=size,
        created=iso(n.created),
        file_url=url,
        excerpt=clip(n.text, 220),
    );
}

impl mark_active_day {
    found = [root --> [?:Profile]];
    prof: Profile | None = None;
    if len(found) > 0 {
        prof = found[0];
    } else {
        prof = Profile();
        root ++> prof;
    }
    d = today();
    if d not in prof.days {
        prof.days = prof.days + [d];
    }
}

impl concept_key(name: str) -> str {
    s = name.lower().strip();
    s = re.sub(r"\([^)]*\)", " ", s);
    s = re.sub(r"[^a-z0-9 ]+", " ", s);
    words: list[str] = [];
    for w in s.split() {
        if w in ["the", "a", "an"] {
            continue;
        }
        if len(w) > 3 and w.endswith("ies") {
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

impl clip(text: str, most: int) -> str {
    t = " ".join(text.split());
    if len(t) <= most {
        return t;
    }
    return t[:most].rstrip() + "…";
}

impl course_of_concept(k: Concept) -> Course | None {
    owners = [k <-:HasConcept:<-];
    if len(owners) == 0 {
        return None;
    }
    mine = my_courses();
    for c in owners {
        if c in mine {
            return c;
        }
    }
    return None;
}

impl find_concept(concept_id: str) -> Concept {
    k = jobj(concept_id);
    if isinstance(k, Concept) {
        if course_of_concept(k) is not None {
            return k;
        }
    }
    raise RemoteRejected(detail="That concept was not found.");
}

impl concept_info(k: Concept) -> ConceptInfo {
    t = now();
    return ConceptInfo(
        id=jid(k),
        name=k.name,
        definition=k.definition,
        difficulty=k.difficulty,
        mastery=round(k.mastery, 3),
        reviews=k.reviews,
        due=iso(k.due) if k.reviews > 0 else "",
        due_now=k.due <= t,
        last_score=k.last_score,
        sources=[SourceRef(id=jid(n), title=n.title) for n in [k ->:FromNote:->]],
    );
}

impl norm_relation(relation: str) -> str {
    r = relation.lower().strip();
    if r.startswith("prereq") {
        return "prerequisite of";
    }
    if r.startswith("part") {
        return "part of";
    }
    return "related to";
}

impl norm_difficulty(difficulty: str) -> str {
    d = difficulty.lower().strip();
    if d in ["easy", "medium", "hard"] {
        return d;
    }
    return "medium";
}

impl linked(a: Concept, b: Concept) -> bool {
    return b in [a ->:Relates:->] or a in [b ->:Relates:->];
}

impl add_relation(a: Concept, b: Concept, relation: str, origin: str) -> bool {
    if a is b or linked(a, b) {
        return False;
    }
    a +>:Relates(kind=norm_relation(relation), origin=origin):+> b;
    return True;
}

impl chunk_text(text: str, size: int) -> list[str] {
    if len(text) <= size {
        return [text];
    }
    parts: list[str] = [];
    current = "";
    for para in text.split("\n") {
        if len(current) + len(para) + 1 > size and current != "" {
            parts.append(current);
            current = "";
        }
        while len(para) > size {
            parts.append(para[:size]);
            para = para[size:];
        }
        current = current + para + "\n";
    }
    if current.strip() != "" {
        parts.append(current);
    }
    return parts;
}

impl course_concepts(c: Course) -> list[Concept] {
    return [c ->:HasConcept:->];
}

impl review_concept(k: Concept, score: float) {
    q = max(0.0, min(1.0, score));
    t = now();
    if k.reviews == 0 {
        k.mastery = q;
    } else {
        k.mastery = round(0.6 * k.mastery + 0.4 * q, 3);
    }
    k.reviews += 1;
    k.last_score = q;
    k.last_review = t;
    if q >= 0.6 {
        k.streak += 1;
        if k.streak == 1 {
            k.interval = 1.0;
        } elif k.streak == 2 {
            k.interval = 3.0;
        } else {
            k.interval = round(max(k.interval, 1.0) * (1.3 + k.mastery), 1);
        }
    } else {
        k.streak = 0;
        k.interval = 0.0;
    }
    if k.interval > 0.0 {
        k.due = t + k.interval * 86400.0;
    } else {
        k.due = t + 600.0;
    }
}

impl excerpt_for(k: Concept, most: int) -> str {
    base = k.name.lower();
    paren = base.find("(");
    if paren > 0 {
        base = base[:paren].strip();
    }
    pieces: list[str] = [];
    for n in [k ->:FromNote:->] {
        text = n.text;
        at = text.lower().find(base);
        if at < 0 {
            continue;
        }
        start = max(0, at - most // 3);
        pieces.append(text[start:start + most]);
        if len(pieces) >= 2 {
            break;
        }
    }
    if len(pieces) == 0 {
        for n in [k ->:FromNote:->] {
            pieces.append(n.text[:most]);
            break;
        }
    }
    return clip("\n...\n".join(pieces), most * 2);
}

impl course_of_quiz(q: QuizSession) -> Course | None {
    owners = [q <-:HasQuiz:<-];
    mine = my_courses();
    for c in owners {
        if c in mine {
            return c;
        }
    }
    return None;
}

impl find_quiz(quiz_id: str) -> QuizSession {
    q = jobj(quiz_id);
    if isinstance(q, QuizSession) {
        if course_of_quiz(q) is not None {
            return q;
        }
    }
    raise RemoteRejected(detail="That quiz was not found.");
}

impl weakness(k: Concept) -> float {
    if k.reviews == 0 {
        return -0.5;
    }
    return k.mastery - 0.6;
}

impl chat_log(c: Course) -> ChatLog {
    found = [c ->:HasChat:->];
    if len(found) > 0 {
        return found[0];
    }
    log = ChatLog();
    c +>:HasChat:+> log;
    return log;
}

impl streak_info -> StreakInfo {
    found = [root --> [?:Profile]];
    if len(found) == 0 {
        return StreakInfo();
    }
    days = sorted(set(found[0].days));
    if len(days) == 0 {
        return StreakInfo();
    }
    best = 1;
    run = 1;
    for i in range(1, len(days)) {
        prev = datetime.date.fromisoformat(days[i - 1]);
        cur = datetime.date.fromisoformat(days[i]);
        if (cur - prev).days == 1 {
            run += 1;
        } else {
            run = 1;
        }
        best = max(best, run);
    }
    d = datetime.date.today();
    today_active = d.isoformat() in days;
    if not today_active {
        d = d - datetime.timedelta(days=1);
    }
    current = 0;
    while d.isoformat() in days {
        current += 1;
        d = d - datetime.timedelta(days=1);
    }
    return StreakInfo(current=current, best=best, active_today=today_active);
}

impl ai_error(e: Exception) -> str {
    raw = str(e);
    print("AI error:", raw);
    low = raw.lower();
    if "401" in low or "invalid_api_key" in low or "isn't set" in low or "api key" in low {
        return "the AI service rejected the app's API key. Ask whoever runs StudyGraph to check it.";
    }
    if "429" in low or "rate limit" in low or "quota" in low {
        return "the AI service is busy right now (rate limit). Wait a moment and try again.";
    }
    if "timed out" in low or "timeout" in low {
        return "the AI took too long to answer. Try again.";
    }
    if "doesn't fit" in low or "does not fit" in low {
        return "the AI's answer came back in the wrong shape. Try again.";
    }
    if "urlopen" in low or "connection" in low or "unreachable" in low or "resolve" in low {
        return "the AI service could not be reached. Check the internet connection and try again.";
    }
    first = raw.split("\n")[0];
    return clip(first, 160);
}
