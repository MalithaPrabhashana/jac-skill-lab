impl friendly_error(e: Exception) -> str {
    msg = str(e);
    low = msg.lower();
    if "api_key" in low or "401" in low or "unauthorized" in low {
        return "The AI service rejected our credentials. Please contact the app's administrator.";
    }
    if "429" in low or "rate" in low {
        return "The AI service is busy right now. Please wait a moment and try again.";
    }
    if "timed out" in low or "timeout" in low {
        return "The AI took too long to answer. Please try again.";
    }
    if "doesn't fit" in low or "does not fit" in low {
        return "The AI gave an answer we couldn't read. Please try again.";
    }
    if len(msg) > 240 {
        msg = msg[:240] + "...";
    }
    return "The AI request failed: " + msg;
}

impl list_courses -> list[CourseInfo] {
    out = [course_info(c) for c in [root --> [?:Course]]];
    return sorted(out, key=lambda (c: CourseInfo) -> str { c.created });
}

impl create_course(name: str) -> CourseInfo {
    clean = name.strip();
    if clean == "" {
        raise RemoteRejected(detail="Give the course a name.");
    }
    if len(clean) > 80 {
        clean = clean[:80];
    }
    c = Course(id=new_id(), name=clean, created=now_iso());
    root ++> c;
    return course_info(c);
}

impl rename_course(course_id: str, name: str) -> CourseInfo {
    c = find_course(course_id);
    clean = name.strip();
    if clean == "" {
        raise RemoteRejected(detail="Give the course a name.");
    }
    c.name = clean[:80];
    return course_info(c);
}

impl delete_course(course_id: str) -> bool {
    c = find_course(course_id);
    for k in course_concepts(c) {
        del k;
    }
    for n in course_notes(c) {
        del n;
    }
    for q in course_quizzes(c) {
        del q;
    }
    for ch in [c --> [?:Chat]] {
        del ch;
    }
    del c;
    return True;
}

impl concept_counts(c: Course) -> dict[str, int] {
    counts: dict[str, int] = {};
    for k in course_concepts(c) {
        for i in k.source_ids {
            counts[i] = counts.get(i, 0) + 1;
        }
    }
    return counts;
}

impl list_notes(course_id: str) -> list[NoteInfo] {
    c = find_course(course_id);
    counts = concept_counts(c);
    out = [note_info(n, c.id, counts.get(n.id, 0)) for n in course_notes(c)];
    return sorted(out, key=lambda (n: NoteInfo) -> str { n.created }, reverse=True);
}

impl kind_of(ctype: str) -> str {
    if ctype == "application/pdf" {
        return "pdf";
    }
    if ctype.startswith("image/") {
        return "image";
    }
    return "text";
}

impl add_note(course_id: str, title: str, upload: File) -> NoteInfo {
    c = find_course(course_id);
    kind = kind_of(upload.ctype);
    clean = title.strip();
    if clean == "" {
        clean = "Untitled notes";
    }
    n = Note(
        id=new_id(),
        title=clean[:120],
        kind=kind,
        status="queued",
        stage="Waiting to be read",
        created=now_iso(),
        file=upload,
        ctype=upload.ctype,
        size=upload.size,
    );
    if kind == "text" {
        n.text = upload.read().decode("utf-8", errors="replace").strip();
        if n.text == "" {
            raise RemoteRejected(detail="That file is empty.");
        }
    }
    c ++> n;
    return note_info(n, c.id, 0);
}

impl add_text_note(course_id: str, title: str, text: str) -> NoteInfo {
    c = find_course(course_id);
    body = text.strip();
    if body == "" {
        raise RemoteRejected(detail="Paste some notes first.");
    }
    clean = title.strip();
    if clean == "" {
        clean = "Pasted notes";
    }
    n = Note(
        id=new_id(),
        title=clean[:120],
        kind="text",
        status="queued",
        stage="Waiting to be read",
        created=now_iso(),
        text=body,
        ctype="text/plain",
        size=len(body),
    );
    c ++> n;
    return note_info(n, c.id, 0);
}

impl get_note(course_id: str, note_id: str) -> NoteDetail {
    c = find_course(course_id);
    n = find_note(c, note_id);
    refs: list[NoteRef] = [];
    for k in course_concepts(c) {
        if n.id in k.source_ids {
            refs.append(NoteRef(id=k.id, title=k.name));
        }
    }
    return NoteDetail(info=note_info(n, c.id, len(refs)), text=n.text, concepts=refs);
}

impl delete_note(course_id: str, note_id: str) -> bool {
    c = find_course(course_id);
    n = find_note(c, note_id);
    with merging {
        for k in course_concepts(c) {
            if n.id in k.source_ids {
                k.source_ids = [i for i in k.source_ids if i != n.id];
                if len(k.source_ids) == 0 {
                    del k;
                }
            }
        }
    }
    del n;
    return True;
}

impl set_stage(n: Note, status: str, progress: int, stage: str) -> Progress {
    n.status = status;
    n.progress = progress;
    n.stage = stage;
    n.error = "";
    commit();
    return Progress(note_id=n.id, status=status, progress=progress, message=stage);
}

impl merge_concepts(c: Course, n: Note, found: list[ExtractedConcept]) -> int {
    made = 0;
    with merging {
        by_key: dict[str, Concept] = {};
        for k in course_concepts(c) {
            by_key[k.key] = k;
        }
        for x in found {
            name = x.name.strip();
            if name == "" {
                continue;
            }
            key = norm_key(name);
            if key == "" {
                continue;
            }
            if key in by_key {
                k = by_key[key];
                if n.id not in k.source_ids {
                    k.source_ids = k.source_ids + [n.id];
                }
                if k.definition == "" {
                    k.definition = x.definition;
                }
            } else {
                k = Concept(
                    id=new_id(),
                    name=name[:80],
                    key=key,
                    definition=x.definition.strip(),
                    difficulty=x.difficulty.name.lower(),
                    due=today(),
                    source_ids=[n.id],
                );
                c ++> k;
                by_key[key] = k;
                made += 1;
            }
        }
    }
    return made;
}

impl link_concepts(c: Course, n: Note) -> int {
    concepts = course_concepts(c);
    if len(concepts) < 2 {
        return 0;
    }
    mine = [k for k in concepts if n.id in k.source_ids];
    others = [k for k in concepts if n.id not in k.source_ids];
    chosen = mine + others[:max(0, 60 - len(mine))];
    briefs = [ConceptBrief(name=k.name, definition=k.definition) for k in chosen];
    rels = find_relations(briefs, n.text[:9000]);
    by_key: dict[str, Concept] = {};
    for k in chosen {
        by_key[norm_key(k.name)] = k;
    }
    added = 0;
    with merging {
        for r in rels {
            a = by_key.get(norm_key(r.source), None);
            b = by_key.get(norm_key(r.target), None);
            if a is not None and b is not None {
                if add_relation(a, b, r.kind.name.lower()) {
                    added += 1;
                }
            }
        }
    }
    return added;
}

impl process_note(course_id: str, note_id: str) -> Iterator[Progress] {
    c = find_course(course_id);
    n = find_note(c, note_id);
    if n.status == "ready" {
        yield Progress(note_id=n.id, status="ready", progress=100, message="Ready", done=True);
        return;
    }
    try {
        if n.text == "" {
            what = "PDF" if n.kind == "pdf" else "image";
            yield set_stage(n, "reading", 10, f"Reading your {what} with AI...");
            if n.file is None {
                raise RemoteRejected(detail="This note has no file to read.");
            }
            t = transcribe(n.file, n.title);
            n.text = t.text.strip();
            if n.text == "" {
                raise RemoteRejected(detail="No readable text was found in this file.");
            }
            commit();
        }
        yield set_stage(n, "extracting", 35, "Finding key concepts...");
        chunks = chunk_text(n.text, 12000);
        found: list[ExtractedConcept] = [];
        for (i, chunk) in enumerate(chunks[:8]) {
            existing = [k.name for k in course_concepts(c)] + [x.name for x in found];
            part = extract_concepts(n.title, chunk, existing[:150]);
            found = found + part;
            if len(chunks) > 1 {
                yield set_stage(
                    n,
                    "extracting",
                    35 + int(30 * (i + 1) / min(len(chunks), 8)),
                    f"Finding key concepts ({i + 1} of {min(len(chunks), 8)})...",
                );
            }
        }
        made = merge_concepts(c, n, found);
        yield set_stage(
            n, "linking", 70, f"Linking {len(found)} concepts ({made} new) into your map..."
        );
        link_concepts(c, n);
        yield set_stage(n, "ready", 100, "Ready");
        yield Progress(note_id=n.id, status="ready", progress=100, message="Ready", done=True);
    } except RemoteRejected as e {
        n.status = "error";
        n.error = e.detail;
        n.stage = "Failed";
        commit();
        yield Progress(
            note_id=n.id,
            status="error",
            progress=n.progress,
            message="Failed",
            done=True,
            error=e.detail,
        );
    } except Exception as e {
        n.status = "error";
        n.error = friendly_error(e);
        n.stage = "Failed";
        print("process_note failed:", e);
        commit();
        yield Progress(
            note_id=n.id,
            status="error",
            progress=n.progress,
            message="Failed",
            done=True,
            error=n.error,
        );
    }
}

impl get_graph(course_id: str) -> GraphData {
    c = find_course(course_id);
    notes = notes_by_id(c);
    concepts = course_concepts(c);
    links: list[LinkInfo] = [];
    for k in concepts {
        for (e, t) in relations_of(k) {
            links.append(LinkInfo(source=k.id, target=t.id, kind=e.kind));
        }
    }
    return GraphData(concepts=[concept_info(k, notes) for k in concepts], links=links);
}

impl get_concept(course_id: str, concept_id: str) -> ConceptDetail {
    c = find_course(course_id);
    k = find_concept(c, concept_id);
    notes = notes_by_id(c);
    linked: list[LinkedConcept] = [];
    for (e, t) in relations_of(k) {
        linked.append(
            LinkedConcept(id=t.id, name=t.name, kind=e.kind, outgoing=True, mastery=t.mastery)
        );
    }
    for other in course_concepts(c) {
        if other.id == k.id {
            continue;
        }
        for (e, t) in relations_of(other) {
            if t.id == k.id {
                linked.append(
                    LinkedConcept(
                        id=other.id,
                        name=other.name,
                        kind=e.kind,
                        outgoing=False,
                        mastery=other.mastery,
                    ),
                );
            }
        }
    }
    excerpt = "";
    for i in k.source_ids {
        if i in notes {
            excerpt = excerpt_for(notes[i].text, k.name, 600);
            break;
        }
    }
    return ConceptDetail(concept=concept_info(k, notes), linked=linked, excerpt=excerpt);
}

impl notes_sample(c: Course, most: int) -> str {
    parts: list[str] = [];
    total = 0;
    notes = [n for n in course_notes(c) if n.text != ""];
    if len(notes) == 0 {
        return "";
    }
    each = max(800, most // len(notes));
    for n in notes {
        piece = n.title + ":\n" + n.text[:each];
        parts.append(piece);
        total += len(piece);
        if total > most {
            break;
        }
    }
    return "\n\n".join(parts)[:most];
}

impl suggest_missing_links(course_id: str) -> list[LinkSuggestion] {
    c = find_course(course_id);
    concepts = course_concepts(c);
    if len(concepts) < 3 {
        raise RemoteRejected(detail="Add more notes first: the map needs at least three concepts.");
    }
    chosen = concepts[:90];
    by_key: dict[str, Concept] = {};
    for k in chosen {
        by_key[norm_key(k.name)] = k;
    }
    existing: list[str] = [];
    for k in chosen {
        for (rel, t) in relations_of(k) {
            existing.append(f"{k.name} -> {rel.kind} -> {t.name}");
        }
    }
    try {
        found = suggest_links(
            [ConceptBrief(name=k.name, definition=k.definition) for k in chosen],
            existing,
            notes_sample(c, 9000),
        );
    } except Exception as e {
        print("suggest_missing_links failed:", e);
        raise RemoteRejected(detail=friendly_error(e));
    }
    out: list[LinkSuggestion] = [];
    seen: set[str] = set();
    for s in found {
        a = by_key.get(norm_key(s.source), None);
        b = by_key.get(norm_key(s.target), None);
        if a is None or b is None or a.id == b.id or has_relation(a, b) {
            continue;
        }
        pair = a.id + ":" + b.id;
        if pair in seen {
            continue;
        }
        seen.add(pair);
        out.append(
            LinkSuggestion(
                source_id=a.id,
                source_name=a.name,
                target_id=b.id,
                target_name=b.name,
                kind=s.kind.name.lower(),
                reason=s.reason,
            ),
        );
    }
    return out;
}

impl accept_link(course_id: str, source_id: str, target_id: str, kind: str) -> bool {
    c = find_course(course_id);
    a = find_concept(c, source_id);
    b = find_concept(c, target_id);
    k = kind if kind in ["prerequisite_of", "part_of", "related_to"] else "related_to";
    with merging {
        return add_relation(a, b, k);
    }
}

impl remove_link(course_id: str, source_id: str, target_id: str) -> bool {
    c = find_course(course_id);
    a = find_concept(c, source_id);
    b = find_concept(c, target_id);
    a del ->:Relates:-> b;
    b del ->:Relates:-> a;
    return True;
}

impl question_of(i: int, item: QuizItem) -> QuizQuestion {
    return QuizQuestion(
        index=i,
        concept_id=item.concept_id,
        concept_name=item.concept_name,
        kind=item.kind,
        prompt=item.prompt,
        choices=item.choices,
        answered=item.answered,
        result=item.result,
    );
}

impl quiz_info(q: Quiz) -> QuizInfo {
    return QuizInfo(
        id=q.id,
        created=q.created,
        status=q.status,
        questions=[question_of(i, it) for (i, it) in enumerate(q.items)],
        score=q.score,
        finished=q.finished,
    );
}

impl get_active_quiz(course_id: str) -> QuizInfo | None {
    c = find_course(course_id);
    for q in course_quizzes(c) {
        if q.status == "active" {
            return quiz_info(q);
        }
    }
    return None;
}

impl source_text(k: Concept, notes: dict[str, Note], width: int) -> str {
    parts: list[str] = [];
    for i in k.source_ids {
        if i in notes and notes[i].text != "" {
            parts.append(excerpt_for(notes[i].text, k.name, width));
        }
        if len(parts) >= 2 {
            break;
        }
    }
    return "\n...\n".join(parts);
}

impl start_quiz(course_id: str) -> QuizInfo {
    c = find_course(course_id);
    for q in course_quizzes(c) {
        if q.status == "active" {
            return quiz_info(q);
        }
    }
    concepts = course_concepts(c);
    if len(concepts) == 0 {
        raise RemoteRejected(detail="There is nothing to quiz yet. Upload notes first.");
    }
    due = sorted(
        [k for k in concepts if is_due(k)],
        key=lambda (k: Concept) -> float { k.mastery + 0.001 * k.reviews },
    );
    later = sorted(
        [k for k in concepts if not is_due(k)],
        key=lambda (k: Concept) -> str { k.due + f"{k.mastery:.3f}" },
    );
    picked = (due + later)[:10];
    notes = notes_by_id(c);
    contexts = [
        QuizContext(
            concept=k.name,
            definition=k.definition,
            difficulty=k.difficulty.upper(),
            mastery=k.mastery,
            notes_excerpt=source_text(k, notes, 1400),
        )
        for k in picked
    ];
    try {
        drafts = write_quiz(contexts);
    } except Exception as e {
        print("start_quiz failed:", e);
        raise RemoteRejected(detail=friendly_error(e));
    }
    by_key: dict[str, DraftQuestion] = {};
    for d in drafts {
        by_key[norm_key(d.concept)] = d;
    }
    items: list[QuizItem] = [];
    for (i, k) in enumerate(picked) {
        d: DraftQuestion | None = by_key.get(norm_key(k.name), None);
        if d is None and i < len(drafts) {
            d = drafts[i];
        }
        if d is None {
            continue;
        }
        kind = "mcq" if d.kind == QuestionKind.MCQ else "short";
        raw = [ch.strip() for ch in d.choices];
        answer_index = d.answer_index;
        if kind == "mcq"
            and (
                len(raw) < 2
                or answer_index < 0
                or answer_index >= len(raw)
                or raw[answer_index] == ""
            )
        {
            kind = "short";
        }
        choices: list[str] = [];
        if kind == "mcq" {
            right = raw[answer_index];
            choices = [ch for ch in raw if ch != ""];
            random.shuffle(choices);
            answer_index = choices.index(right);
        } else {
            answer_index = 0;
        }
        items.append(
            QuizItem(
                concept_id=k.id,
                concept_name=k.name,
                kind=kind,
                prompt=d.prompt,
                choices=choices,
                answer_index=answer_index,
                model_answer=d.model_answer,
                explanation=d.explanation,
                source_excerpt=source_text(k, notes, 1400),
            ),
        );
    }
    if len(items) == 0 {
        raise RemoteRejected(
            detail="The AI could not write questions from these notes. Please try again."
        );
    }
    q = Quiz(id=new_id(), created=now_iso(), items=items);
    c ++> q;
    return quiz_info(q);
}

impl answer_question(course_id: str, quiz_id: str, index: int, answer: str) -> QuizQuestion {
    c = find_course(course_id);
    q = find_quiz(c, quiz_id);
    if index < 0 or index >= len(q.items) {
        raise RemoteRejected(detail="That question is not in this quiz.");
    }
    items = list(q.items);
    item = items[index];
    if item.answered {
        return question_of(index, item);
    }
    res = QuestionResult(your_answer=answer.strip(), correct_answer=item.model_answer);
    if item.kind == "mcq" {
        picked = -1;
        try {
            picked = int(answer);
        } except ValueError {
            picked = -1;
        }
        right = picked == item.answer_index;
        res.score = 1.0 if right else 0.0;
        res.correct = right;
        res.correct_answer = item.choices[item.answer_index];
        res.your_answer = item.choices[picked]
            if picked >= 0 and picked < len(item.choices)
            else "";
        res.feedback = item.explanation
            if right
            else "The correct answer is “" + res.correct_answer + "”. " + item.explanation;
    } elif answer.strip() == "" {
        res.score = 0.0;
        res.feedback = "You left this blank. " + item.explanation;
        res.missing_points = ["No answer given"];
    } else {
        try {
            g = grade_answer(item.prompt, item.model_answer, answer.strip(), item.source_excerpt);
        } except Exception as e {
            print("grade_answer failed:", e);
            raise RemoteRejected(detail=friendly_error(e));
        }
        res.score = round(max(0.0, min(1.0, g.score)), 2);
        res.correct = res.score >= 0.6;
        res.feedback = g.feedback;
        res.right_points = g.right_points;
        res.missing_points = g.missing_points;
    }
    item.answered = True;
    item.result = res;
    items[index] = item;
    q.items = items;
    for k in course_concepts(c) {
        if k.id == item.concept_id {
            apply_review(k, res.score);
        }
    }
    log_activity("answer");
    return question_of(index, item);
}

impl quiz_results(c: Course, q: Quiz) -> QuizResults {
    notes = notes_by_id(c);
    in_quiz: dict[str, float] = {};
    for it in q.items {
        if it.answered {
            in_quiz[it.concept_id] = it.result.score;
        }
    }
    concepts = course_concepts(c);
    weak_now = sorted(
        [k for k in concepts if k.id in in_quiz and in_quiz[k.id] < 0.75],
        key=lambda (k: Concept) -> float { in_quiz[k.id] },
    );
    rest = sorted(
        [k for k in concepts if k not in weak_now],
        key=lambda (k: Concept) -> str { k.due + f"{k.mastery:.3f}" },
    );
    nxt = (weak_now + rest)[:6];
    return QuizResults(quiz=quiz_info(q), review_next=[concept_info(k, notes) for k in nxt]);
}

impl finish_quiz(course_id: str, quiz_id: str) -> QuizResults {
    c = find_course(course_id);
    q = find_quiz(c, quiz_id);
    if q.status != "done" {
        answered = [it.result.score for it in q.items if it.answered];
        q.score = round(sum(answered) / len(answered), 3) if len(answered) > 0 else 0.0;
        q.status = "done";
        q.finished = now_iso();
        log_activity("quiz");
    }
    return quiz_results(c, q);
}

impl get_quiz_results(course_id: str, quiz_id: str) -> QuizResults {
    c = find_course(course_id);
    return quiz_results(c, find_quiz(c, quiz_id));
}

impl list_quizzes(course_id: str) -> list[QuizSummary] {
    c = find_course(course_id);
    out = [
        QuizSummary(id=q.id, created=q.created, status=q.status, score=q.score, count=len(q.items))
        for q in course_quizzes(c)
        if q.status == "done"
    ];
    return sorted(out, key=lambda (s: QuizSummary) -> str { s.created }, reverse=True);
}

impl get_chat(course_id: str) -> list[ChatEntry] {
    c = find_course(course_id);
    return course_chat(c).entries;
}

impl clear_chat(course_id: str) -> bool {
    c = find_course(course_id);
    chat = course_chat(c);
    chat.entries = [];
    chat.history = [];
    return True;
}

impl pick_sources(c: Course, question: str) -> list[tuple[Note, str]] {
    notes = [n for n in course_notes(c) if n.text != ""];
    qwords = set(words_of(question));
    pieces: list[tuple[Note, str, int]] = [];
    df: dict[str, int] = {};
    for n in notes {
        for (i, ch) in enumerate(chunk_text(n.text, 1400)) {
            pieces.append((n, ch, i));
            for w in set(words_of(ch)) {
                if w in qwords {
                    df[w] = df.get(w, 0) + 1;
                }
            }
        }
    }
    boost: set[str] = set();
    low = question.lower();
    for k in course_concepts(c) {
        if k.name.lower() in low or norm_key(k.name) in norm_key(question) {
            for sid in k.source_ids {
                boost.add(sid);
            }
        }
    }
    total = max(1, len(pieces));
    scored: list[tuple[float, int]] = [];
    for (idx, (n, ch, i)) in enumerate(pieces) {
        ws = words_of(ch);
        s = 0.0;
        for w in qwords {
            tf = ws.count(w);
            if tf > 0 {
                s += (1.0 + min(tf, 5) * 0.3) * (1.0 + total / (1.0 + df.get(w, 0))) ** 0.5;
            }
        }
        if n.id in boost {
            s += 1.5;
        }
        scored.append((s, idx));
    }
    scored = sorted(scored, key=lambda (t: tuple[float, int]) -> float { -t[0] });
    out: list[tuple[Note, str]] = [];
    for (s, idx) in scored[:6] {
        if s > 0.0 {
            out.append((pieces[idx][0], pieces[idx][1]));
        }
    }
    if len(out) == 0 {
        for (n, ch, i) in pieces {
            if i == 0 {
                out.append((n, ch));
            }
            if len(out) >= 4 {
                break;
            }
        }
    }
    return out;
}

impl ask_tutor(course_id: str, message: str, retry: bool = False) -> Iterator[ChatPiece] {
    c = find_course(course_id);
    chat = course_chat(c);
    entries = list(chat.entries);
    text = message.strip();
    if retry {
        while len(entries) > 0 and entries[-1].role == "assistant" and entries[-1].failed {
            entries = entries[:-1];
        }
        if len(entries) > 0 and entries[-1].role == "user" {
            text = entries[-1].text;
        }
    } else {
        if text == "" {
            yield ChatPiece(kind="error", text="Type a question first.");
            return;
        }
        entries = entries + [ChatEntry(id=new_id(), role="user", text=text, created=now_iso())];
    }
    chat.entries = entries;
    commit();
    picked = pick_sources(c, text);
    if len(picked) == 0 {
        reply = "I can't answer that yet because this course has no readable notes. Upload your "
            "notes in the Notes tab and ask me again.";
        chat.entries = chat.entries + [
            ChatEntry(id=new_id(), role="assistant", text=reply, created=now_iso()),
        ];
        yield ChatPiece(kind="text", text=reply);
        yield ChatPiece(kind="final", text=reply);
        return;
    }
    sources = [
        SourceChunk(tag=f"S{i + 1}", note_title=n.title, text=ch)
        for (i, (n, ch)) in enumerate(picked)
    ];
    tag_notes = [NoteRef(id=n.id, title=n.title) for (n, ch) in picked];
    yield ChatPiece(kind="sources", citations=tag_notes);
    trimmed = latest_turns(chat.history, 16000);
    answer = "";
    try {
        for ev in tutor_reply(
            text, sources, [k.name for k in course_concepts(c)][:120], c.name, trimmed
        ) {
            if ev.kind == ByEventKind.TEXT {
                answer += ev.text;
                yield ChatPiece(kind="text", text=ev.text);
            }
        }
    } except Exception as e {
        print("ask_tutor failed:", e);
        err = friendly_error(e);
        chat.entries = chat.entries + [
            ChatEntry(id=new_id(), role="assistant", text=err, created=now_iso(), failed=True),
        ];
        yield ChatPiece(kind="error", text=err);
        return;
    }
    cited: list[NoteRef] = [];
    seen: set[str] = set();
    uncovered = len(answer) < 500
        and re.search(
            r"(don.t|do not|doesn.t|does not) (cover|mention|include|contain|say)", answer.lower()
        )
            is not None;
    tags: list[str] = [] if uncovered else re.findall(r"S(\d+)", answer);
    for m in tags {
        i = int(m) - 1;
        if i >= 0 and i < len(tag_notes) and tag_notes[i].id not in seen {
            seen.add(tag_notes[i].id);
            cited.append(tag_notes[i]);
        }
    }
    final = answer;
    for (i, r) in enumerate(tag_notes) {
        final = final.replace(f"[S{i + 1}]", f"[{r.title}]");
    }
    final = re.sub(r"\[S\d+(?:,\s*S\d+)*\]", "", final);
    chat.history = trimmed;
    chat.entries = chat.entries + [
        ChatEntry(id=new_id(), role="assistant", text=final, citations=cited, created=now_iso()),
    ];
    yield ChatPiece(kind="final", text=final, citations=cited);
}

impl streaks(active: dict[str, int]) -> tuple[int, int] {
    days = sorted([d for (d, n) in active.items() if n > 0]);
    best = 0;
    run = 0;
    prev = "";
    for d in days {
        if prev != "" and (date.fromisoformat(d) - date.fromisoformat(prev)).days == 1 {
            run += 1;
        } else {
            run = 1;
        }
        best = max(best, run);
        prev = d;
    }
    current = 0;
    cursor = date.today();
    if cursor.isoformat() not in active {
        cursor = cursor - timedelta(days=1);
    }
    while active.get(cursor.isoformat(), 0) > 0 {
        current += 1;
        cursor = cursor - timedelta(days=1);
    }
    return (current, best);
}

impl get_progress(course_id: str) -> ProgressData {
    c = find_course(course_id);
    notes = notes_by_id(c);
    log = study_log();
    (current, best) = streaks(log.active);
    days: list[DayStat] = [];
    start = date.today() - timedelta(days=29);
    for i in range(30) {
        d = (start + timedelta(days=i)).isoformat();
        days.append(
            DayStat(
                day=d,
                quizzes=log.quizzes.get(d, 0),
                answers=log.answers.get(d, 0),
                active=log.active.get(d, 0) > 0,
            ),
        );
    }
    done = [q for q in course_quizzes(c) if q.status == "done"];
    avg = sum([q.score for q in done]) / len(done) if len(done) > 0 else 0.0;
    concepts = sorted(course_concepts(c), key=lambda (k: Concept) -> float { k.mastery });
    courses = sorted(
        [course_info(x) for x in [root --> [?:Course]]],
        key=lambda (x: CourseInfo) -> str { x.created },
    );
    return ProgressData(
        courses=courses,
        concepts=[concept_info(k, notes) for k in concepts],
        streak=current,
        best_streak=best,
        days=days,
        total_quizzes=len(done),
        avg_score=round(avg, 3),
        summary=c.summary,
    );
}

impl generate_summary(course_id: str) -> WeeklySummaryInfo {
    c = find_course(course_id);
    concepts = course_concepts(c);
    if len(concepts) == 0 {
        raise RemoteRejected(
            detail="Upload notes and take a quiz first, then I can summarise your week."
        );
    }
    week_ago = (date.today() - timedelta(days=7)).isoformat();
    recent = [q for q in course_quizzes(c) if q.status == "done" and q.finished[:10] >= week_ago];
    avg = sum([q.score for q in recent]) / len(recent) if len(recent) > 0 else 0.0;
    (current, best) = streaks(study_log().active);
    stats = [
        ConceptStat(
            name=k.name, mastery=k.mastery, reviews=k.reviews, last_score=k.last_score, due=k.due
        )
        for k in concepts[:150]
    ];
    try {
        r = weekly_report(c.name, stats, len(recent), round(avg, 2), current);
    } except Exception as e {
        print("generate_summary failed:", e);
        raise RemoteRejected(detail=friendly_error(e));
    }
    c.summary = WeeklySummaryInfo(
        generated=now_iso(),
        overview=r.overview,
        strong=r.strong,
        weak=r.weak,
        next_steps=r.next_steps,
    );
    return c.summary;
}
