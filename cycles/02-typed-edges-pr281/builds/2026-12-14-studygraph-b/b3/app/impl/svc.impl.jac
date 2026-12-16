impl now -> float {
    return time.time();
}

impl day_of(t: float) -> str {
    return time.strftime("%Y-%m-%d", time.localtime(t));
}

impl level_of(mastery: float) -> str {
    if mastery >= 0.75 {
        return "strong";
    }
    if mastery >= 0.4 {
        return "learning";
    }
    return "weak";
}

impl key_of(name: str) -> str {
    words = re.findall(r"[a-z0-9]+", name.lower());
    if len(words) > 1 and words[0] in ["the", "a", "an"] {
        words = words[1:];
    }
    out: list[str] = [];
    for w in words {
        if len(w) > 4
            and w.endswith("s")
            and not w.endswith("ss")
            and not w.endswith("is")
            and not w.endswith("us")
        {
            out.append(w[:-1]);
        } else {
            out.append(w);
        }
    }
    return " ".join(out);
}

impl mark_active {
    found = [root --> [?:Profile]];
    profile: Profile | None = None;
    if found {
        profile = found[0];
    } else {
        profile = root ++> Profile();
    }
    if profile is not None {
        today = day_of(now());
        days = dict(profile.days);
        days[today] = days.get(today, 0) + 1;
        profile.days = days;
    }
}

impl owned(course: Course) -> bool {
    cid = jid(course);
    for c in [root --> [?:Course]] {
        if jid(c) == cid {
            return True;
        }
    }
    return False;
}

impl my_course(course_id: str) -> Course {
    for c in [root --> [?:Course]] {
        if jid(c) == course_id {
            return c;
        }
    }
    raise RemoteRejected(detail="That course was not found.");
}

impl course_of_note(note: Note) -> Course {
    for c in [note <-:Holds:<-] {
        if owned(c) {
            return c;
        }
    }
    raise RemoteRejected(detail="That note was not found.");
}

impl my_note(note_id: str) -> Note {
    found = jobj(note_id);
    if isinstance(found, Note) {
        course_of_note(found);
        return found;
    }
    raise RemoteRejected(detail="That note was not found.");
}

impl course_of_concept(concept: Concept) -> Course {
    for c in [concept <-:Covers:<-] {
        if owned(c) {
            return c;
        }
    }
    raise RemoteRejected(detail="That concept was not found.");
}

impl my_concept(concept_id: str) -> Concept {
    found = jobj(concept_id);
    if isinstance(found, Concept) {
        course_of_concept(found);
        return found;
    }
    raise RemoteRejected(detail="That concept was not found.");
}

impl my_quiz(quiz_id: str) -> Quiz {
    found = jobj(quiz_id);
    if isinstance(found, Quiz) {
        quiz: Quiz = found;
        for c in [quiz <-:Took:<-] {
            if owned(c) {
                return quiz;
            }
        }
    }
    raise RemoteRejected(detail="That quiz was not found.");
}

impl course_info(course: Course) -> CourseInfo {
    concepts = [course ->:Covers:->];
    total = 0.0;
    for c in concepts {
        total += c.mastery;
    }
    return CourseInfo(
        id=jid(course),
        name=course.name,
        created=course.created,
        notes=len([course ->:Holds:->]),
        concepts=len(concepts),
        mastery=round(total / len(concepts), 3) if concepts else 0.0,
    );
}

impl note_info(note: Note) -> NoteInfo {
    url = "";
    if note.source is not None {
        url = note.source.url();
    }
    return NoteInfo(
        id=jid(note),
        title=note.title,
        kind=note.kind,
        status=note.status,
        error=note.error,
        created=note.created,
        chars=len(note.text),
        concepts=len([note ->:Teaches:->]),
        file_url=url,
        running=jid(note) in running,
    );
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
        level=level_of(c.mastery),
        notes=len([c <-:Teaches:<-]),
    );
}

impl kind_of_type(ctype: str) -> str {
    if ctype == "application/pdf" {
        return "pdf";
    }
    if ctype.startswith("image/") {
        return "image";
    }
    return "text";
}

impl fail_note(note: Note, message: str) -> Progress {
    note.status = "failed";
    note.error = message;
    commit();
    return Progress(
        stage="error", label="Processing failed", percent=100, error=message, note=note_info(note)
    );
}

impl friendly(e: ByError) -> str {
    text = str(e);
    low = text.lower();
    if "401" in low or "api key" in low or "unauthorized" in low {
        return "The AI service rejected the app's API key, so this step could not run. Please try "
            "again later.";
    }
    if "429" in low or "rate limit" in low or "quota" in low {
        return "The AI service is busy or over its limit right now. Wait a moment and try again.";
    }
    if "timeout" in low or "timed out" in low {
        return "The AI service took too long to answer. Please try again.";
    }
    if "connect" in low or "network" in low or "dns" in low {
        return "Could not reach the AI service. Check the connection and try again.";
    }
    if len(text) > 160 {
        text = text[:160] + "…";
    }
    return "The AI service could not finish this step (" + text + ").";
}

impl merge_concepts(course: Course, note: Note, found: list[FoundConcept]) -> list[Concept] {
    by_key: dict[str, Concept] = {};
    for c in [course ->:Covers:->] {
        by_key[c.key] = c;
    }
    taught: set[str] = {jid(c) for c in [note ->:Teaches:->]};
    touched: list[Concept] = [];
    t = now();
    for f in found {
        name = f.name.strip();
        k = key_of(name);
        if k == "" {
            continue;
        }
        concept: Concept | None = by_key.get(k);
        if concept is None {
            made = Concept(
                name=name,
                key=k,
                definition=f.definition.strip(),
                difficulty=f.difficulty.name.lower(),
                created=t,
                due=t,
            );
            course +>:Covers:+> made;
            by_key[k] = made;
            concept = made;
        } elif concept.definition == "" {
            concept.definition = f.definition.strip();
        }
        if concept is not None {
            if jid(concept) not in taught {
                note +>:Teaches:+> concept;
                taught.add(jid(concept));
            }
            if concept not in touched {
                touched.append(concept);
            }
        }
    }
    return touched;
}

impl has_link(a: Concept, b: Concept) -> bool {
    bid = jid(b);
    aid = jid(a);
    for x in [a ->:Link:->] {
        if jid(x) == bid {
            return True;
        }
    }
    for y in [b ->:Link:->] {
        if jid(y) == aid {
            return True;
        }
    }
    return False;
}

impl link_kind_name(kind: LinkKind) -> str {
    return kind.name.lower();
}

impl briefs_of(concepts: list[Concept]) -> list[ConceptBrief] {
    return [ConceptBrief(name=c.name, definition=c.definition[:300]) for c in concepts[:150]];
}

impl add_links(course: Course, links: list[FoundLink], suggested: bool) -> int {
    by_key: dict[str, Concept] = {};
    for c in [course ->:Covers:->] {
        by_key[c.key] = c;
    }
    added = 0;
    for l in links {
        a: Concept | None = by_key.get(key_of(l.source));
        b: Concept | None = by_key.get(key_of(l.target));
        if a is None or b is None {
            continue;
        }
        if jid(a) == jid(b) or has_link(a, b) {
            continue;
        }
        a +>:Link(kind=link_kind_name(l.kind), suggested=suggested):+> b;
        added += 1;
    }
    return added;
}

impl excerpt_for(c: Concept, most: int = 1400) -> str {
    parts: list[str] = [];
    needle = c.name.lower();
    for n in [c <-:Teaches:<-] {
        text = n.text;
        if text == "" {
            continue;
        }
        at = text.lower().find(needle);
        if at < 0 {
            at = text.lower().find(needle.split(" ")[0]);
        }
        start = max(0, at - 400) if at >= 0 else 0;
        parts.append("From '" + n.title + "': " + text[start:start + 700].strip());
        if len(parts) >= 2 {
            break;
        }
    }
    joined = "\n\n".join(parts);
    return joined[:most];
}

impl question_view(index: int, it: QuizItem) -> QuestionView {
    return QuestionView(
        index=index,
        concept=it.concept,
        kind=it.kind,
        prompt=it.prompt,
        choices=it.choices,
        answered=it.answered,
        answer=it.answer,
        score=it.score,
    );
}

impl grade_view(index: int, it: QuizItem, mastery: float) -> GradeView {
    expected = it.model_answer;
    if it.kind == "multiple_choice" and 0 <= it.answer_index < len(it.choices) {
        expected = it.choices[it.answer_index];
    }
    return GradeView(
        index=index,
        score=it.score,
        correct=it.score >= 0.8,
        right=it.right,
        missing=it.missing,
        feedback=it.feedback,
        expected=expected,
        mastery=mastery,
    );
}

impl review_concept(c: Concept, score: float) {
    t = now();
    c.reviews += 1;
    c.mastery = round(min(1.0, max(0.0, c.mastery * 0.6 + score * 0.4)), 3);
    if score >= 0.8 {
        c.streak += 1;
        if c.streak == 1 {
            c.interval = 1.0;
        } elif c.streak == 2 {
            c.interval = 3.0;
        } else {
            c.interval = min(60.0, round(c.interval * 2.5, 1));
        }
        c.due = t + c.interval * 86400.0;
    } elif score >= 0.5 {
        c.interval = max(1.0, c.interval);
        c.due = t + c.interval * 86400.0;
    } else {
        c.streak = 0;
        c.interval = 0.0;
        c.due = t + 600.0;
    }
    c.last_review = t;
}

impl chat_of(course: Course) -> Chat {
    found = [course ->:Talks:->];
    if found {
        return found[0];
    }
    return course +>:Talks:+> Chat();
}

impl terms_of(text: str) -> list[str] {
    return [
        w
        for w in re.findall(r"[a-z0-9]+", text.lower())
        if len(w) > 2 and w not in STOP_WORDS
    ];
}

impl chunks_of(text: str, size: int = 900) -> list[str] {
    paragraphs = [p.strip() for p in re.split(r"\n\s*\n", text) if p.strip() != ""];
    out: list[str] = [];
    current = "";
    for p in paragraphs {
        if len(current) + len(p) > size and current != "" {
            out.append(current);
            current = "";
        }
        if len(p) > size * 2 {
            for i = 0 while i < len(p) with i += size {
                out.append(p[i:i + size]);
            }
        } else {
            current = (current + "\n\n" + p) if current != "" else p;
        }
    }
    if current != "" {
        out.append(current);
    }
    return out;
}

impl gather_context(course: Course, question: str) -> str {
    wanted = set(terms_of(question));
    scored: list[tuple[float, str, str]] = [];
    for n in [course ->:Holds:->] {
        if n.text == "" {
            continue;
        }
        title_terms = set(terms_of(n.title));
        for ch in chunks_of(n.text) {
            words = terms_of(ch);
            if not words {
                continue;
            }
            hits = 0.0;
            for w in words {
                if w in wanted {
                    hits += 1.0;
                }
            }
            hits += 2.0 * len(wanted & title_terms);
            score = hits / (1.0 + len(words) / 200.0);
            scored.append((score, n.title, ch));
        }
    }
    scored.sort(key=lambda (s: tuple[float, str, str]) -> float { -s[0] });
    picked = [s for s in scored if s[0] > 0][:6];
    if not picked {
        picked = scored[:3];
    }
    return "\n\n".join(["[[" + s[1] + "]]\n" + s[2] for s in picked]);
}

impl sources_in(course: Course, answer: str) -> list[NoteRef] {
    cited = {m.strip().lower() for m in re.findall(r"\[\[([^\]]+)\]\]", answer)};
    out: list[NoteRef] = [];
    for n in [course ->:Holds:->] {
        if n.title.strip().lower() in cited {
            out.append(NoteRef(id=jid(n), title=n.title));
        }
    }
    return out;
}

impl streak_of(days: dict[str, int]) -> int {
    t = now();
    count = 0;
    if days.get(day_of(t), 0) == 0 {
        t -= 86400.0;
    }
    while days.get(day_of(t), 0) > 0 {
        count += 1;
        t -= 86400.0;
    }
    return count;
}

impl remove_concept(c: Concept) {
    remove(c);
}

impl list_courses -> list[CourseInfo] {
    courses = sorted([root --> [?:Course]], key=lambda (c: Course) -> float { c.created });
    return [course_info(c) for c in courses];
}

impl create_course(name: str) -> CourseInfo {
    clean = name.strip();
    if clean == "" {
        raise RemoteRejected(detail="Give the course a name.");
    }
    if len(clean) > 80 {
        clean = clean[:80];
    }
    course = root ++> Course(name=clean, created=now());
    return course_info(course);
}

impl rename_course(course_id: str, name: str) -> CourseInfo {
    course = my_course(course_id);
    clean = name.strip();
    if clean != "" {
        course.name = clean[:80];
    }
    return course_info(course);
}

impl delete_course(course_id: str) -> bool {
    course = my_course(course_id);
    for n in [course ->:Holds:->] {
        remove(n);
    }
    for c in [course ->:Covers:->] {
        remove(c);
    }
    for q in [course ->:Took:->] {
        remove(q);
    }
    for ch in [course ->:Talks:->] {
        remove(ch);
    }
    remove(course);
    return True;
}

impl list_notes(course_id: str) -> list[NoteInfo] {
    course = my_course(course_id);
    notes = sorted([course ->:Holds:->], key=lambda (n: Note) -> float { -n.created });
    return [note_info(n) for n in notes];
}

impl add_text_note(course_id: str, title: str, text: str) -> NoteInfo {
    course = my_course(course_id);
    body = text.strip();
    if body == "" {
        raise RemoteRejected(detail="The note is empty.");
    }
    clean = title.strip() or "Untitled note";
    note = course +>:Holds:+> Note(title=clean[:120], kind="text", text=body, created=now());
    mark_active();
    return note_info(note);
}

impl add_file_note(course_id: str, title: str, upload: File) -> NoteInfo {
    course = my_course(course_id);
    kind = kind_of_type(upload.ctype);
    clean = title.strip() or "Untitled note";
    text = "";
    if kind == "text" {
        text = upload.read().decode("utf-8", "replace").strip();
        if text == "" {
            raise RemoteRejected(detail="That file has no text in it.");
        }
    }
    note = course +>:Holds:+> Note(
        title=clean[:120],
        kind=kind,
        text=text,
        created=now(),
        source=upload if kind != "text" else None,
    );
    mark_active();
    return note_info(note);
}

impl get_note(note_id: str) -> NoteDetail {
    note = my_note(note_id);
    return NoteDetail(
        info=note_info(note),
        text=note.text,
        concepts=sorted([c.name for c in [note ->:Teaches:->]]),
    );
}

impl rename_note(note_id: str, title: str) -> NoteInfo {
    note = my_note(note_id);
    clean = title.strip();
    if clean != "" {
        note.title = clean[:120];
    }
    return note_info(note);
}

impl delete_note(note_id: str) -> bool {
    note = my_note(note_id);
    taught = [note ->:Teaches:->];
    nid = jid(note);
    for c in taught {
        others = [n for n in [c <-:Teaches:<-] if jid(n) != nid];
        if not others {
            remove_concept(c);
        }
    }
    remove(note);
    return True;
}

impl process_note(note_id: str) -> Iterator[Progress] {
    note = my_note(note_id);
    course = course_of_note(note);
    nid = jid(note);
    busy = False;
    with running_lock {
        if nid in running {
            busy = True;
        } else {
            running.add(nid);
        }
    }
    if busy {
        yield Progress(
            stage="busy",
            label="These notes are already being processed.",
            percent=0,
            note=note_info(note),
        );
        return;
    }
    try {
        note.error = "";
        note.status = "reading";
        commit();
        yield Progress(
            stage="reading", label="Reading your notes…", percent=10, note=note_info(note)
        );
        if note.kind != "text" {
            src = note.source;
            if src is None {
                yield fail_note(
                    note, "The uploaded file is missing. Delete this note and upload it again."
                );
                return;
            }
            try {
                note.text = read_document(src, note.title).strip();
            } except ByError as e {
                yield fail_note(note, friendly(e));
                return;
            }
        }
        if note.text.strip() == "" {
            yield fail_note(note, "No readable text was found in these notes.");
            return;
        }
        note.status = "extracting";
        commit();
        yield Progress(
            stage="extracting", label="Finding the key concepts…", percent=35, note=note_info(note)
        );
        known = sorted([c.name for c in [course ->:Covers:->]])[:200];
        found: ConceptList | None = None;
        try {
            found = find_concepts(note.title, note.text[:40000], known);
        } except ByError as e {
            yield fail_note(note, friendly(e));
            return;
        }
        if found is None or not found.concepts {
            yield fail_note(note, "No concepts could be found in these notes.");
            return;
        }
        before = len([course ->:Covers:->]);
        touched = merge_concepts(course, note, found.concepts);
        made = len([course ->:Covers:->]) - before;
        note.status = "linking";
        commit();
        merged = len(touched) - made;
        label = f"Found {len(touched)} concepts ({made} new, {merged} merged). Linking them…";
        yield Progress(stage="linking", label=label, percent=70, note=note_info(note));
        everything = [course ->:Covers:->];
        warning = "";
        if len(everything) > 1 {
            try {
                links = find_links(briefs_of(everything), [c.name for c in touched]);
                add_links(course, links.links, False);
            } except ByError as e {
                warning = "Concepts were saved, but linking failed: try “Suggest links” on the "
                    "concept map.";
            }
        }
        note.status = "ready";
        note.error = warning;
        commit();
        yield Progress(
            stage="done",
            label="Done: concepts added to your map.",
            percent=100,
            error=warning,
            note=note_info(note),
        );
    } finally {
        with running_lock {
            running.discard(nid);
        }
    }
}

impl concept_map(course_id: str) -> ConceptMap {
    course = my_course(course_id);
    concepts = [course ->:Covers:->];
    links: list[LinkInfo] = [];
    for c in concepts {
        for e in [edge c ->:Link:->] {
            for t in [e -->] {
                links.append(
                    LinkInfo(source=jid(c), target=jid(t), kind=e.kind, suggested=e.suggested)
                );
            }
        }
    }
    return ConceptMap(concepts=[concept_info(c) for c in concepts], links=links);
}

impl concept_detail(concept_id: str) -> ConceptDetail {
    c = my_concept(concept_id);
    linked: list[LinkedConcept] = [];
    for e in [edge c ->:Link:->] {
        for t in [e -->] {
            linked.append(
                LinkedConcept(
                    id=jid(t), name=t.name, kind=e.kind, outgoing=True, level=level_of(t.mastery)
                ),
            );
        }
    }
    for e in [edge c <-:Link:<-] {
        for s in [e <--] {
            linked.append(
                LinkedConcept(
                    id=jid(s), name=s.name, kind=e.kind, outgoing=False, level=level_of(s.mastery)
                ),
            );
        }
    }
    sources = [NoteRef(id=jid(n), title=n.title) for n in [c <-:Teaches:<-]];
    return ConceptDetail(info=concept_info(c), linked=linked, sources=sources);
}

impl suggest_missing_links(course_id: str) -> SuggestResult {
    course = my_course(course_id);
    concepts = [course ->:Covers:->];
    if len(concepts) < 2 {
        return SuggestResult(
            error="Add more notes first: there are fewer than two concepts to link."
        );
    }
    by_id: dict[str, Concept] = {jid(c): c for c in concepts};
    by_key: dict[str, Concept] = {c.key: c for c in concepts};
    existing: list[str] = [];
    for c in concepts {
        for link in [edge c ->:Link:->] {
            for t in [link -->] {
                existing.append(c.name + " -> " + link.kind + " -> " + t.name);
            }
        }
    }
    found: SuggestionList | None = None;
    try {
        found = suggest_links(briefs_of(concepts), existing[:400]);
    } except ByError as err {
        return SuggestResult(error=friendly(err));
    }
    out: list[LinkSuggestion] = [];
    if found is not None {
        for s in found.suggestions {
            a: Concept | None = by_key.get(key_of(s.source));
            b: Concept | None = by_key.get(key_of(s.target));
            if a is None or b is None or jid(a) == jid(b) or has_link(a, b) {
                continue;
            }
            out.append(
                LinkSuggestion(
                    source_id=jid(a),
                    source=a.name,
                    target_id=jid(b),
                    target=b.name,
                    kind=link_kind_name(s.kind),
                    reason=s.reason,
                ),
            );
        }
    }
    if not out and by_id {
        return SuggestResult(error="", suggestions=[]);
    }
    return SuggestResult(suggestions=out);
}

impl accept_link(source_id: str, target_id: str, kind: str) -> LinkInfo {
    a = my_concept(source_id);
    b = my_concept(target_id);
    if jid(course_of_concept(a)) != jid(course_of_concept(b)) {
        raise RemoteRejected(detail="Both concepts must be in one course.");
    }
    clean = kind if kind in ["prerequisite_of", "part_of", "related_to"] else "related_to";
    if not has_link(a, b) and jid(a) != jid(b) {
        a +>:Link(kind=clean, suggested=True):+> b;
    }
    return LinkInfo(source=jid(a), target=jid(b), kind=clean, suggested=True);
}

impl start_quiz(course_id: str) -> QuizStart {
    course = my_course(course_id);
    concepts = [course ->:Covers:->];
    if not concepts {
        return QuizStart(error="There are no concepts yet. Upload your notes first.");
    }
    t = now();
    due = [c for c in concepts if c.due <= t];
    due.sort(key=lambda (c: Concept) -> float { c.mastery * 1000000000000.0 + c.due });
    picked = due[:10];
    practice = False;
    if not picked {
        rest = list(concepts);
        rest.sort(key=lambda (c: Concept) -> float { c.mastery * 1000000000000.0 + c.due });
        picked = rest[:10];
        practice = True;
    }
    sources = [
        QuizSource(concept=c.name, definition=c.definition, excerpt=excerpt_for(c))
        for c in picked
    ];
    mc = (len(picked) + 1) // 2;
    written: WrittenQuiz | None = None;
    try {
        written = write_quiz(sources, mc, len(picked) - mc);
    } except ByError as e {
        return QuizStart(error=friendly(e));
    }
    if written is None or not written.questions {
        return QuizStart(error="The AI did not write any questions. Try again.");
    }
    by_key: dict[str, Concept] = {c.key: c for c in picked};
    items: list[QuizItem] = [];
    used: set[str] = set();
    for (i, q) in enumerate(written.questions) {
        target: Concept | None = by_key.get(key_of(q.concept));
        if target is None or jid(target) in used {
            spare = [c for c in picked if jid(c) not in used];
            if not spare {
                continue;
            }
            target = spare[0];
        }
        if target is None {
            continue;
        }
        used.add(jid(target));
        kind = "short_answer";
        choices: list[str] = [];
        answer_index = -1;
        if q.kind == QuestionKind.MULTIPLE_CHOICE
            and len(q.choices) >= 2
            and 0 <= q.answer_index < len(q.choices)
        {
            kind = "multiple_choice";
            choices = q.choices;
            answer_index = q.answer_index;
        }
        items.append(
            QuizItem(
                concept_id=jid(target),
                concept=target.name,
                kind=kind,
                prompt=q.prompt,
                choices=choices,
                answer_index=answer_index,
                model_answer=q.model_answer,
                explanation=q.explanation,
                excerpt=excerpt_for(target, 2000),
            ),
        );
    }
    quiz = course +>:Took:+> Quiz(created=t, practice=practice, items=items);
    return QuizStart(
        quiz_id=jid(quiz),
        questions=[question_view(i, it) for (i, it) in enumerate(items)],
        practice=practice,
    );
}

impl answer_question(quiz_id: str, index: int, answer: str) -> GradeView {
    quiz = my_quiz(quiz_id);
    if index < 0 or index >= len(quiz.items) {
        raise RemoteRejected(detail="There is no such question.");
    }
    it = quiz.items[index];
    concept_found = jobj(it.concept_id);
    concept: Concept | None = concept_found if isinstance(concept_found, Concept) else None;
    if it.answered {
        return grade_view(index, it, concept.mastery if concept is not None else 0.0);
    }
    given = answer.strip();
    score = 0.0;
    right = "";
    missing = "";
    feedback = "";
    if it.kind == "multiple_choice" {
        picked = -1;
        if given.isdigit() {
            picked = int(given);
        }
        if picked == it.answer_index {
            score = 1.0;
            right = "You chose the correct answer.";
            feedback = it.explanation;
        } else {
            missing = "The correct answer was: " + it.choices[it.answer_index];
            feedback = it.explanation;
        }
        if 0 <= picked < len(it.choices) {
            given = it.choices[picked];
        }
    } elif given == "" {
        missing = "No answer was given.";
        feedback = "Here is what your notes say: " + it.model_answer;
    } else {
        try {
            g = grade_answer(it.prompt, it.model_answer, it.excerpt, given[:3000]);
            score = round(min(1.0, max(0.0, g.score)), 2);
            right = g.right;
            missing = g.missing;
            feedback = g.feedback;
        } except ByError as e {
            return GradeView(index=index, error=friendly(e));
        }
    }
    done = QuizItem(
        concept_id=it.concept_id,
        concept=it.concept,
        kind=it.kind,
        prompt=it.prompt,
        choices=it.choices,
        answer_index=it.answer_index,
        model_answer=it.model_answer,
        explanation=it.explanation,
        excerpt=it.excerpt,
        answered=True,
        answer=given,
        score=score,
        right=right,
        missing=missing,
        feedback=feedback,
    );
    items = list(quiz.items);
    items[index] = done;
    quiz.items = items;
    mastery = 0.0;
    if concept is not None {
        review_concept(concept, score);
        mastery = concept.mastery;
    }
    mark_active();
    return grade_view(index, done, mastery);
}

impl finish_quiz(quiz_id: str) -> QuizResult {
    quiz = my_quiz(quiz_id);
    if quiz.finished == 0.0 {
        quiz.finished = now();
    }
    grades: list[GradeView] = [];
    total = 0.0;
    answered = 0;
    weak_ids: list[str] = [];
    for (i, it) in enumerate(quiz.items) {
        found = jobj(it.concept_id);
        m = found.mastery if isinstance(found, Concept) else 0.0;
        if it.answered {
            answered += 1;
            total += it.score;
            grades.append(grade_view(i, it, m));
        }
        if not it.answered or it.score < 0.8 {
            weak_ids.append(it.concept_id);
        }
    }
    course: Course | None = None;
    for owner in [quiz <-:Took:<-] {
        course = owner;
    }
    review: list[ReviewItem] = [];
    if course is not None {
        pool = [c for c in [course ->:Covers:->]];
        pool.sort(
            key=lambda (c: Concept) -> float { (0.0 if jid(c) in weak_ids else 10.0) + c.mastery }
        );
        for k in pool[:6] {
            if k.mastery < 0.75 or jid(k) in weak_ids {
                review.append(
                    ReviewItem(
                        id=jid(k),
                        name=k.name,
                        mastery=k.mastery,
                        level=level_of(k.mastery),
                        due=k.due,
                    ),
                );
            }
        }
    }
    return QuizResult(
        quiz_id=jid(quiz),
        score=round(total / answered, 3) if answered else 0.0,
        answered=answered,
        total=len(quiz.items),
        grades=grades,
        questions=[question_view(i, it) for (i, it) in enumerate(quiz.items)],
        review_next=review,
    );
}

impl chat_history(course_id: str) -> list[ChatTurn] {
    course = my_course(course_id);
    return chat_of(course).turns;
}

impl clear_chat(course_id: str) -> bool {
    course = my_course(course_id);
    chat_of(course).turns = [];
    return True;
}

impl ask_tutor(course_id: str, question: str) -> Iterator[ChatPiece] {
    course = my_course(course_id);
    chat = chat_of(course);
    asked = question.strip()[:2000];
    if asked == "" {
        yield ChatPiece(kind="error", text="Type a question first.");
        return;
    }
    recent = [Turn(role=t.role, text=t.text[:1500]) for t in chat.turns[-6:] if not t.failed];
    chat.turns = chat.turns + [ChatTurn(role="user", text=asked, at=now())];
    mark_active();
    commit();
    ready = [n for n in [course ->:Holds:->] if n.text != ""];
    if not ready {
        text = "I can only answer from your notes, and this course has no notes yet. Upload your "
            "notes in the Notes tab and ask me again.";
        chat.turns = chat.turns + [ChatTurn(role="assistant", text=text, at=now())];
        yield ChatPiece(kind="text", text=text);
        yield ChatPiece(kind="done");
        return;
    }
    context = gather_context(
        course, asked + " " + " ".join([t.text for t in recent[-2:] if t.role == "user"])
    );
    concept_lines = "\n".join([c.name + ": " + c.definition for c in [course ->:Covers:->][:120]]);
    answer = "";
    try {
        for event in tutor(asked, context, concept_lines, recent) {
            if event.kind == ByEventKind.TEXT {
                answer += event.text;
                yield ChatPiece(kind="text", text=event.text);
            }
        }
    } except ByError as e {
        turns = list(chat.turns);
        if turns and turns[-1].role == "user" {
            turns = turns[:-1];
        }
        chat.turns = turns;
        yield ChatPiece(kind="error", text=friendly(e));
        return;
    }
    sources = sources_in(course, answer);
    chat.turns = chat.turns + [ChatTurn(role="assistant", text=answer, sources=sources, at=now())];
    yield ChatPiece(kind="done", sources=sources);
}

impl progress(course_id: str) -> ProgressInfo {
    course = my_course(course_id);
    concepts = sorted([course ->:Covers:->], key=lambda (c: Concept) -> float { c.mastery });
    infos = [concept_info(c) for c in concepts];
    profile = [root --> [?:Profile]];
    active: dict[str, int] = profile[0].days if profile else {};
    quizzes = [q for q in [course ->:Took:->] if q.finished > 0.0];
    t = now();
    days: list[DayCount] = [];
    for back = 13 while back >= 0 with back -= 1 {
        d = day_of(t - back * 86400.0);
        those = [q for q in quizzes if day_of(q.finished) == d];
        scores: list[float] = [];
        for q in those {
            got = [it.score for it in q.items if it.answered];
            if got {
                scores.append(sum(got) / len(got));
            }
        }
        days.append(
            DayCount(
                day=d,
                quizzes=len(those),
                average=round(sum(scores) / len(scores), 3) if scores else 0.0,
                active=active.get(d, 0) > 0,
            ),
        );
    }
    return ProgressInfo(
        course=course_info(course),
        concepts=infos,
        weak=len([i for i in infos if i.level == "weak"]),
        learning=len([i for i in infos if i.level == "learning"]),
        strong=len([i for i in infos if i.level == "strong"]),
        streak=streak_of(active),
        quizzes_total=len(quizzes),
        days=days,
        courses=[
            course_info(c)
            for c in sorted([root --> [?:Course]], key=lambda (c: Course) -> float { c.created })
        ],
        summary=course.summary,
    );
}

impl weekly_summary(course_id: str) -> SummaryResult {
    course = my_course(course_id);
    concepts = [course ->:Covers:->];
    if not concepts {
        return SummaryResult(
            error="Upload notes and take a quiz first: there is nothing to summarise yet."
        );
    }
    t = now();
    week = [q for q in [course ->:Took:->] if q.finished > 0.0 and q.finished >= t - 7 * 86400.0];
    scores: list[float] = [];
    for q in week {
        got = [it.score for it in q.items if it.answered];
        if got {
            scores.append(sum(got) / len(got));
        }
    }
    stats = [
        ConceptStat(name=c.name, mastery=c.mastery, reviews=c.reviews, difficulty=c.difficulty)
        for c in concepts[:150]
    ];
    try {
        r = write_report(
            course.name, stats, len(week), round(sum(scores) / len(scores), 3) if scores else 0.0
        );
        made = SummaryInfo(
            headline=r.headline, strong=r.strong, weak=r.weak, next_steps=r.next_steps, made=t
        );
        course.summary = made;
        return SummaryResult(summary=made);
    } except ByError as e {
        return SummaryResult(error=friendly(e));
    }
}

impl quiz_status(course_id: str) -> QuizStatus {
    course = my_course(course_id);
    concepts = [course ->:Covers:->];
    t = now();
    due = [c for c in concepts if c.due <= t];
    later = [c.due for c in concepts if c.due > t];
    quizzes = sorted([course ->:Took:->], key=lambda (q: Quiz) -> float { -q.created });
    open: QuizStart | None = None;
    open_answered = 0;
    for q in quizzes {
        if q.finished == 0.0 and q.items and t - q.created < 2 * 86400.0 {
            open = QuizStart(
                quiz_id=jid(q),
                questions=[question_view(i, it) for (i, it) in enumerate(q.items)],
                practice=q.practice,
            );
            open_answered = len([it for it in q.items if it.answered]);
            break;
        }
    }
    recent: list[RecentQuiz] = [];
    for q in quizzes {
        if q.finished > 0.0 {
            got = [it.score for it in q.items if it.answered];
            recent.append(
                RecentQuiz(
                    id=jid(q),
                    finished=q.finished,
                    score=round(sum(got) / len(got), 3) if got else 0.0,
                    answered=len(got),
                    total=len(q.items),
                ),
            );
        }
        if len(recent) >= 5 {
            break;
        }
    }
    return QuizStatus(
        due=len(due),
        total=len(concepts),
        next_due=min(later) if later else 0.0,
        open=open,
        open_answered=open_answered,
        recent=recent,
    );
}
