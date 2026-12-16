impl now_stamp -> str {
    return datetime.datetime.now().isoformat(timespec="seconds");
}

impl today -> str {
    return datetime.date.today().isoformat();
}

impl ai_problem(e: Exception) -> str {
    text = str(e);
    if "401" in text or "API key" in text or "api key" in text {
        return "The AI service rejected the request (its API key is missing or invalid).";
    }
    if "429" in text {
        return "The AI service is busy or over its limit right now. Wait a moment and try again.";
    }
    if "timed out" in text or "timeout" in text {
        return "The AI service took too long to answer. Please try again.";
    }
    if len(text) > 220 {
        text = text[0:220] + "...";
    }
    return "The AI service had a problem: " + text;
}

impl find_course(course_id: str) -> Course {
    for c in [root --> [?:Course]] {
        if jid(c) == course_id {
            return c;
        }
    }
    raise RemoteRejected(detail="That course was not found.");
}

impl find_note(course: Course, note_id: str) -> Note {
    for n in [course ->:HasNote:->] {
        if jid(n) == note_id {
            return n;
        }
    }
    raise RemoteRejected(detail="That note was not found.");
}

impl find_concept(course: Course, concept_id: str) -> Concept {
    for c in [course ->:HasConcept:->] {
        if jid(c) == concept_id {
            return c;
        }
    }
    raise RemoteRejected(detail="That concept was not found.");
}

impl concept_key(name: str) -> str {
    words = re.sub(r"[^a-z0-9]+", " ", name.lower()).split();
    if len(words) == 0 {
        return "";
    }
    last = words[-1];
    if len(last) > 4 and last.endswith("ies") {
        last = last[0:len(last) - 3] + "y";
    } elif len(last) > 3
        and last.endswith("s")
        and not last.endswith("ss")
        and not last.endswith("is")
        and not last.endswith("us")
    {
        last = last[0:len(last) - 1];
    }
    words[-1] = last;
    return " ".join(words);
}

impl is_due(c: Concept, on: str) -> bool {
    return c.reviews == 0 or c.due == "" or c.due <= on;
}

impl concept_view(c: Concept) -> ConceptView {
    return ConceptView(
        id=jid(c),
        name=c.name,
        definition=c.definition,
        difficulty=c.difficulty,
        mastery=c.mastery,
        reviews=c.reviews,
        due=c.due,
        note_count=len([c ->:FromNote:->]),
    );
}

impl course_view(c: Course) -> CourseView {
    notes = [c ->:HasNote:->];
    concepts = [c ->:HasConcept:->];
    avg = 0.0;
    if len(concepts) > 0 {
        avg = sum([k.mastery for k in concepts]) / len(concepts);
    }
    on = today();
    return CourseView(
        id=jid(c),
        name=c.name,
        note_count=len(notes),
        concept_count=len(concepts),
        mastery=round(avg, 3),
        due_count=len([k for k in concepts if is_due(k, on)]),
    );
}

impl note_view(n: Note) -> NoteView {
    url = "";
    d = n.doc;
    if d is not None {
        url = d.url();
    }
    return NoteView(
        id=jid(n),
        title=n.title,
        source=n.source,
        status=n.status,
        error=n.error,
        created=n.created,
        concept_count=len([n <-:FromNote:<-]),
        chars=len(n.text),
        file_url=url,
    );
}

impl clean_name(name: str, what: str) -> str {
    cleaned = " ".join(name.split());
    if cleaned == "" {
        raise RemoteRejected(detail=f"Give the {what} a name.");
    }
    if len(cleaned) > 120 {
        raise RemoteRejected(detail=f"That {what} name is too long (120 characters at most).");
    }
    return cleaned;
}

impl chunks_of(text: str, most: int) -> list[str] {
    parts: list[str] = [];
    current = "";
    for para in text.split("\n\n") {
        if len(current) + len(para) + 2 > most and current != "" {
            parts.append(current);
            current = "";
        }
        while len(para) > most {
            parts.append(para[0:most]);
            para = para[most:];
        }
        current = current + "\n\n" + para if current != "" else para;
    }
    if current.strip() != "" {
        parts.append(current);
    }
    return parts;
}

impl excerpt_for(text: str, name: str) -> str {
    want = name.lower();
    first_word = want.split()[0] if len(want.split()) > 0 else want;
    pieces = re.split(r"(?<=[.!?])\s+|\n+", text);
    best = "";
    for p in pieces {
        low = p.lower();
        if want in low {
            best = p.strip();
            break;
        }
        if best == "" and len(first_word) > 3 and first_word in low {
            best = p.strip();
        }
    }
    best = best.lstrip("#*- ").strip();
    if len(best) > 300 {
        best = best[0:300] + "...";
    }
    return best;
}

impl has_link(a: Concept, b: Concept) -> bool {
    return len([edge a ->:Relates:-> b]) > 0 or len([edge b ->:Relates:-> a]) > 0;
}

impl link_view(e: Relates, a: Concept, b: Concept) -> LinkView {
    return LinkView(id=jid(e), source=jid(a), target=jid(b), kind=e.kind);
}

impl by_name(course: Course) -> dict[str, Concept] {
    table: dict[str, Concept] = {};
    for c in [course ->:HasConcept:->] {
        table[c.name.lower()] = c;
        table[c.key] = c;
    }
    return table;
}

impl briefs(course: Course) -> list[ConceptBrief] {
    return [
        ConceptBrief(name=c.name, definition=c.definition[0:200])
        for c in [course ->:HasConcept:->]
    ];
}

impl add_links(course: Course, found: list[FoundLink]) -> int {
    table = by_name(course);
    added = 0;
    for f in found {
        a = table.get(f.source.lower(), None) or table.get(concept_key(f.source), None);
        b = table.get(f.target.lower(), None) or table.get(concept_key(f.target), None);
        if a is None or b is None or jid(a) == jid(b) {
            continue;
        }
        if has_link(a, b) {
            continue;
        }
        a +>:Relates(kind=KIND_NAMES.get(f.kind.name, "related_to"), reason=f.reason):+> b;
        added += 1;
    }
    return added;
}

impl merge_concept(course: Course, note: Note, f: FoundConcept) -> Concept | None {
    name = " ".join(f.name.split());
    if name == "" or len(name) > 80 {
        return None;
    }
    key = concept_key(name);
    target: Concept | None = None;
    alias = concept_key(f.same_as) if f.same_as.strip() != "" else "";
    for c in [course ->:HasConcept:->] {
        if c.key == key or (alias != "" and c.key == alias) {
            target = c;
            break;
        }
    }
    if target is None {
        made = course +>:HasConcept:+> Concept(
            name=name,
            key=key,
            definition=f.definition.strip(),
            difficulty=f.difficulty.name.lower(),
            created=now_stamp(),
        );
        made +>:FromNote:+> note;
        return made;
    }
    found_c: Concept = target;
    if found_c.definition == "" {
        found_c.definition = f.definition.strip();
    }
    if len([edge found_c ->:FromNote:-> note]) == 0 {
        found_c +>:FromNote:+> note;
    }
    return found_c;
}

impl drop_orphans(course: Course, note: Note, keep: set[str]) {
    for c in [note <-:FromNote:<-] {
        if jid(c) in keep {
            continue;
        }
        c del ->:FromNote:-> note;
        if len([c ->:FromNote:->]) == 0 {
            remove(c);
        }
    }
}

impl list_courses -> list[CourseView] {
    courses = sorted([root --> [?:Course]], key=lambda (c: Course) -> str { c.created });
    return [course_view(c) for c in courses];
}

impl create_course(name: str) -> CourseView {
    c = root ++> Course(name=clean_name(name, "course"), created=now_stamp());
    return course_view(c);
}

impl rename_course(course_id: str, name: str) -> CourseView {
    c = find_course(course_id);
    c.name = clean_name(name, "course");
    return course_view(c);
}

impl delete_course(course_id: str) -> bool {
    c = find_course(course_id);
    for log in [c ->:HasChat:->] {
        remove(log);
    }
    for w in [c ->:HasSummary:->] {
        remove(w);
    }
    for z in [c ->:HasQuiz:->] {
        for q in [z ->:Asks:->] {
            remove(q);
        }
        remove(z);
    }
    for k in [c ->:HasConcept:->] {
        remove(k);
    }
    for n in [c ->:HasNote:->] {
        remove(n);
    }
    remove(c);
    return True;
}

impl list_notes(course_id: str) -> list[NoteView] {
    c = find_course(course_id);
    notes = sorted([c ->:HasNote:->], key=lambda (n: Note) -> str { n.created }, reverse=True);
    return [note_view(n) for n in notes];
}

impl note_body(course_id: str, note_id: str) -> NoteBody {
    n = find_note(find_course(course_id), note_id);
    return NoteBody(id=jid(n), title=n.title, text=n.text);
}

impl add_text_note(course_id: str, title: str, text: str) -> NoteView {
    c = find_course(course_id);
    body = text.strip();
    if body == "" {
        raise RemoteRejected(detail="The note is empty.");
    }
    if len(body) > 400000 {
        raise RemoteRejected(
            detail="That note is too long (400,000 characters at most). Split it into several "
                "notes.",
        );
    }
    n = c +>:HasNote:+> Note(
        title=clean_name(title, "note"), source="text", text=body, status="new", created=now_stamp()
    );
    return note_view(n);
}

impl upload_note(course_id: str, title: str, doc: File) -> NoteView {
    c = find_course(course_id);
    source = "text";
    text = "";
    if doc.ctype == "application/pdf" {
        source = "pdf";
    } elif doc.ctype.startswith("image/") {
        source = "image";
    } else {
        text = doc.read().decode("utf-8", errors="replace").strip();
        if text == "" {
            raise RemoteRejected(detail="That file has no text in it.");
        }
        if len(text) > 400000 {
            raise RemoteRejected(
                detail="That file is too long (400,000 characters at most). Split it into several "
                    "notes.",
            );
        }
    }
    n = c +>:HasNote:+> Note(
        title=clean_name(title, "note"),
        source=source,
        doc=doc if source != "text" else None,
        text=text,
        status="new",
        created=now_stamp(),
    );
    return note_view(n);
}

impl delete_note(course_id: str, note_id: str) -> bool {
    c = find_course(course_id);
    n = find_note(c, note_id);
    drop_orphans(c, n, set());
    remove(n);
    return True;
}

impl process_note(course_id: str, note_id: str) -> Iterator[Step] {
    c = find_course(course_id);
    n = find_note(c, note_id);
    n.status = "processing";
    n.error = "";
    try {
        d = n.doc;
        if n.source != "text" and d is not None {
            what = "photo" if n.source == "image" else "PDF";
            yield Step(stage="reading", message=f"Reading your {what}...", percent=8);
            got = transcribe_document(d, n.title);
            n.text = got.text.strip();
            if n.text == "" {
                raise ByError("No readable text was found in that file.");
            }
            commit();
        }
        yield Step(stage="reading", message=f"Read {len(n.text)} characters.", percent=20);
        parts = chunks_of(n.text, 14000);
        touched: list[Concept] = [];
        keep: set[str] = set();
        for (i, part) in enumerate(parts) {
            label = f" (part {i + 1} of {len(parts)})" if len(parts) > 1 else "";
            yield Step(
                stage="concepts",
                message=f"Finding key concepts{label}...",
                percent=25 + int(45 * i / len(parts)),
            );
            known = [k.name for k in [c ->:HasConcept:->]];
            found = extract_concepts(c.name, n.title, part, known[0:300]);
            for f in found {
                merged = merge_concept(c, n, f);
                if merged is not None and jid(merged) not in keep {
                    keep.add(jid(merged));
                    touched.append(merged);
                }
            }
        }
        drop_orphans(c, n, keep);
        commit();
        yield Step(
            stage="linking",
            message=f"Found {len(touched)} concepts. Linking them together...",
            percent=75,
        );
        added = 0;
        link_note = "";
        try {
            links = link_concepts(c.name, briefs(c)[0:300], [k.name for k in touched]);
            added = add_links(c, links);
        } except ByError as e {
            link_note = " Linking the concepts failed, so use 'Suggest links' on the map to try "
                "again.";
        }
        n.status = "ready";
        yield Step(
            stage="done",
            message=f"Done: {len(touched)} concepts and {added} new links.{link_note}",
            percent=100,
            done=True,
        );
    } except ByError as e {
        n.status = "failed";
        n.error = ai_problem(e);
        yield Step(stage="failed", message=n.error, percent=100, failed=True);
    }
}

impl concept_map(course_id: str) -> MapData {
    c = find_course(course_id);
    concepts = [c ->:HasConcept:->];
    links: list[LinkView] = [];
    for a in concepts {
        for e in [edge a ->:Relates:->] {
            b = [e -->][0];
            links.append(LinkView(id=jid(e), source=jid(a), target=jid(b), kind=e.kind));
        }
    }
    return MapData(concepts=[concept_view(k) for k in concepts], links=links);
}

impl concept_detail(course_id: str, concept_id: str) -> ConceptDetail {
    c = find_course(course_id);
    k = find_concept(c, concept_id);
    linked: list[LinkedConcept] = [];
    for e in [edge k ->:Relates:->] {
        for b in [e -->] {
            if isinstance(b, Concept) {
                linked.append(LinkedConcept(id=jid(b), name=b.name, kind=e.kind, outgoing=True));
            }
        }
    }
    for e in [edge k <-:Relates:<-] {
        for a in [e <--] {
            if isinstance(a, Concept) {
                linked.append(LinkedConcept(id=jid(a), name=a.name, kind=e.kind, outgoing=False));
            }
        }
    }
    sources = [
        NoteRef(id=jid(n), title=n.title, excerpt=excerpt_for(n.text, k.name))
        for n in [k ->:FromNote:->]
    ];
    return ConceptDetail(concept=concept_view(k), linked=linked, sources=sources);
}

impl suggest_missing_links(course_id: str) -> list[LinkSuggestion] {
    c = find_course(course_id);
    concepts = [c ->:HasConcept:->];
    if len(concepts) < 2 {
        raise RemoteRejected(
            detail="Add notes with at least two concepts before asking for links."
        );
    }
    existing: list[str] = [];
    for a in concepts {
        for e in [edge a ->:Relates:->] {
            for b in [e -->] {
                if isinstance(b, Concept) {
                    existing.append(f"{a.name} -> {e.kind} -> {b.name}");
                }
            }
        }
    }
    context = "";
    for n in [c ->:HasNote:->] {
        if len(context) > 16000 {
            break;
        }
        context += f"\n\n## {n.title}\n" + n.text[0:6000];
    }
    try {
        found = suggest_links(c.name, briefs(c)[0:300], existing[0:400], context);
    } except ByError as err {
        raise RemoteRejected(detail=ai_problem(err));
    }
    table = by_name(c);
    out: list[LinkSuggestion] = [];
    for f in found {
        a = table.get(f.source.lower(), None) or table.get(concept_key(f.source), None);
        b = table.get(f.target.lower(), None) or table.get(concept_key(f.target), None);
        if a is None or b is None or jid(a) == jid(b) or has_link(a, b) {
            continue;
        }
        out.append(
            LinkSuggestion(
                source_id=jid(a),
                source=a.name,
                target_id=jid(b),
                target=b.name,
                kind=KIND_NAMES.get(f.kind.name, "related_to"),
                reason=f.reason,
            ),
        );
    }
    return out;
}

impl add_link(
    course_id: str, source_id: str, target_id: str, kind: str, reason: str = ""
) -> LinkView {
    c = find_course(course_id);
    a = find_concept(c, source_id);
    b = find_concept(c, target_id);
    if jid(a) == jid(b) {
        raise RemoteRejected(detail="A concept cannot link to itself.");
    }
    if kind not in ["prerequisite_of", "part_of", "related_to"] {
        raise RemoteRejected(detail="Unknown kind of link.");
    }
    for e in [edge a ->:Relates:-> b] {
        return LinkView(id=jid(e), source=jid(a), target=jid(b), kind=e.kind);
    }
    a +>:Relates(kind=kind, reason=reason):+> b;
    made = [edge a ->:Relates:-> b][0];
    return LinkView(id=jid(made), source=jid(a), target=jid(b), kind=made.kind);
}

impl remove_link(course_id: str, source_id: str, target_id: str) -> bool {
    c = find_course(course_id);
    a = find_concept(c, source_id);
    b = find_concept(c, target_id);
    a del ->:Relates:-> b;
    return True;
}

impl find_quiz(course: Course, quiz_id: str) -> Quiz {
    for z in [course ->:HasQuiz:->] {
        if jid(z) == quiz_id {
            return z;
        }
    }
    raise RemoteRejected(detail="That quiz was not found.");
}

impl questions_of(z: Quiz) -> list[Question] {
    return sorted([z ->:Asks:->], key=lambda (q: Question) -> int { q.idx });
}

impl question_view(q: Question) -> QuestionView {
    tested = [q ->:Tests:->];
    name = tested[0].name if len(tested) > 0 else "(removed concept)";
    cid = jid(tested[0]) if len(tested) > 0 else "";
    view = QuestionView(
        id=jid(q),
        idx=q.idx,
        kind=q.kind,
        prompt=q.prompt,
        options=q.options,
        concept=name,
        concept_id=cid,
        answered=q.answered,
    );
    if q.answered {
        view.response = q.response;
        view.score = q.score;
        view.feedback = q.feedback;
        view.got_right = q.got_right;
        view.missing = q.missing;
        view.answer_index = q.answer_index;
        view.model_answer = q.model_answer;
        view.explanation = q.explanation;
    }
    return view;
}

impl quiz_view(z: Quiz) -> QuizView {
    return QuizView(
        id=jid(z),
        created=z.created,
        status=z.status,
        questions=[question_view(q) for q in questions_of(z)],
        note=z.note,
    );
}

impl quiz_summary(z: Quiz) -> QuizSummary {
    qs = questions_of(z);
    done = [q for q in qs if q.answered];
    return QuizSummary(
        id=jid(z), created=z.created, score=z.score, answered=len(done), total=len(qs)
    );
}

impl concept_excerpts(k: Concept, most: int) -> str {
    want = k.name.lower();
    words = [w for w in k.key.split() if len(w) > 3];
    picked: list[str] = [];
    size = 0;
    for n in [k ->:FromNote:->] {
        lines = [l.strip() for l in n.text.split("\n") if l.strip() != ""];
        for (i, line) in enumerate(lines) {
            low = line.lower();
            hit = want in low or (len(words) > 0 and words[0] in low);
            if hit and size < most {
                piece = line if len(line) < 700 else line[0:700];
                if piece not in picked {
                    picked.append(piece);
                    size += len(piece);
                }
                if i + 1 < len(lines)
                    and size < most
                    and len(lines[i + 1]) < 400
                    and lines[i + 1] not in picked
                {
                    picked.append(lines[i + 1]);
                    size += len(lines[i + 1]);
                }
            }
        }
    }
    if len(picked) == 0 {
        return k.definition;
    }
    return "\n".join(picked)[0:most];
}

impl apply_review(k: Concept, score: float) {
    r = next_review(k.mastery, k.reviews, k.streak, k.interval, score, today());
    k.mastery = r.mastery;
    k.streak = r.streak;
    k.interval = r.interval;
    k.due = r.due;
    k.reviews = k.reviews + 1;
    k.last_reviewed = now_stamp();
}

impl active_quiz(course: Course) -> Quiz | None {
    for z in [course ->:HasQuiz:->] {
        if z.status == "active" {
            return z;
        }
    }
    return None;
}

impl quiz_home(course_id: str) -> QuizHome {
    c = find_course(course_id);
    concepts = [c ->:HasConcept:->];
    on = today();
    z = active_quiz(c);
    finished = sorted(
        [q for q in [c ->:HasQuiz:->] if q.status == "finished"],
        key=lambda (q: Quiz) -> str { q.created },
        reverse=True,
    );
    return QuizHome(
        due_count=len([k for k in concepts if is_due(k, on)]),
        concept_count=len(concepts),
        active=quiz_view(z) if z is not None else None,
        recent=[quiz_summary(q) for q in finished[0:8]],
    );
}

impl start_quiz(course_id: str) -> QuizView {
    c = find_course(course_id);
    existing = active_quiz(c);
    if existing is not None {
        return quiz_view(existing);
    }
    concepts = [c ->:HasConcept:->];
    if len(concepts) == 0 {
        raise RemoteRejected(
            detail="There are no concepts to quiz you on yet. Upload and process some notes first."
        );
    }
    on = today();
    order = pick_order(
        [SrsItem(mastery=k.mastery, reviews=k.reviews, due=k.due) for k in concepts], on, 10
    );
    chosen = [concepts[i] for i in order];
    due_n = len([k for k in chosen if is_due(k, on)]);
    note = "";
    if due_n < len(chosen) {
        note = f"Only {due_n} concepts were due for review, so {len(chosen) - due_n} others you "
            f"know less well were added."
            if due_n > 0
            else "Nothing is due for review right now, so this is a practice round of your weakest "
                "concepts.";
    }
    sources = [
        QuizSource(concept=k.name, definition=k.definition, excerpts=concept_excerpts(k, 1400))
        for k in chosen
    ];
    mcq = (len(chosen) + 1) // 2;
    try {
        drafts = write_quiz(c.name, sources, mcq, len(chosen) - mcq);
    } except ByError as err {
        raise RemoteRejected(detail=ai_problem(err));
    }
    table: dict[str, Concept] = {};
    for k in chosen {
        table[k.name.lower()] = k;
        table[k.key] = k;
    }
    used: set[str] = set();
    z = c +>:HasQuiz:+> Quiz(created=now_stamp(), note=note);
    idx = 0;
    for (i, d) in enumerate(drafts) {
        k = table.get(d.concept.lower(), None) or table.get(concept_key(d.concept), None);
        if k is None or jid(k) in used {
            spare = [x for x in chosen if jid(x) not in used];
            if len(spare) == 0 {
                continue;
            }
            k = spare[0];
        }
        target: Concept = k;
        kind = "mcq" if d.kind == QKind.MULTIPLE_CHOICE else "short";
        options = [o.strip() for o in d.options if o.strip() != ""];
        if kind == "mcq"
            and (len(options) < 2 or d.answer_index < 0 or d.answer_index >= len(options))
        {
            if d.model_answer.strip() == "" {
                continue;
            }
            kind = "short";
        }
        if d.prompt.strip() == "" {
            continue;
        }
        q = z +>:Asks:+> Question(
            idx=idx,
            kind=kind,
            prompt=d.prompt.strip(),
            options=options if kind == "mcq" else [],
            answer_index=d.answer_index if kind == "mcq" else -1,
            model_answer=d.model_answer.strip()
                if d.model_answer.strip() != ""
                else (options[d.answer_index] if kind == "mcq" else ""),
            explanation=d.explanation.strip(),
        );
        q +>:Tests:+> target;
        used.add(jid(target));
        idx += 1;
    }
    if idx == 0 {
        remove(z);
        raise RemoteRejected(
            detail="The AI could not write a usable quiz this time. Please try again."
        );
    }
    return quiz_view(z);
}

impl answer_question(
    course_id: str, quiz_id: str, question_id: str, response: str
) -> QuestionView {
    c = find_course(course_id);
    z = find_quiz(c, quiz_id);
    found = [q for q in [z ->:Asks:->] if jid(q) == question_id];
    if len(found) == 0 {
        raise RemoteRejected(detail="That question was not found.");
    }
    q = found[0];
    if q.answered {
        return question_view(q);
    }
    tested = [q ->:Tests:->];
    answer = response.strip();
    if q.kind == "mcq" {
        picked = -1;
        if answer.isdigit() {
            picked = int(answer);
        }
        if picked < 0 or picked >= len(q.options) {
            raise RemoteRejected(detail="Pick one of the options first.");
        }
        right = picked == q.answer_index;
        q.score = 1.0 if right else 0.0;
        q.feedback = "Correct!"
            if right
            else f"Not quite. The right answer is “{q.options[q.answer_index]}”.";
        q.got_right = [];
        q.missing = [];
    } elif answer == "" {
        q.score = 0.0;
        q.feedback = "No answer was given. Here is what your notes say.";
        q.got_right = [];
        q.missing = [q.model_answer];
    } else {
        notes = concept_excerpts(tested[0], 1600) if len(tested) > 0 else "";
        concept = tested[0].name if len(tested) > 0 else "";
        try {
            g = grade_answer(concept, q.prompt, q.model_answer, notes, answer);
        } except ByError as err {
            raise RemoteRejected(detail=ai_problem(err));
        }
        q.score = round(min(max(g.score, 0.0), 1.0), 2);
        q.feedback = g.feedback;
        q.got_right = g.got_right;
        q.missing = g.missing;
    }
    q.response = answer;
    q.answered = True;
    q.answered_at = now_stamp();
    if len(tested) > 0 {
        apply_review(tested[0], q.score);
    }
    return question_view(q);
}

impl result_of(c: Course, z: Quiz) -> QuizResult {
    qs = questions_of(z);
    items: list[ResultItem] = [];
    seen: set[str] = set();
    for q in qs {
        tested = [q ->:Tests:->];
        if len(tested) == 0 {
            continue;
        }
        k = tested[0];
        seen.add(jid(k));
        items.append(
            ResultItem(
                concept_id=jid(k),
                concept=k.name,
                score=q.score,
                answered=q.answered,
                mastery=k.mastery,
                reviews=k.reviews,
                due=k.due,
            ),
        );
    }
    weak_ids: set[str] = set();
    for it in items {
        if it.answered and (it.score < 0.6 or it.mastery < 0.6) {
            weak_ids.add(it.concept_id);
        }
    }
    everything = [c ->:HasConcept:->];
    weak = sorted(
        [k for k in everything if jid(k) in weak_ids],
        key=lambda (k: Concept) -> float { k.mastery },
    );
    others = sorted(
        [k for k in everything if jid(k) not in weak_ids and is_due(k, today())],
        key=lambda (k: Concept) -> tuple[float, int] { (k.mastery, k.reviews) },
    );
    nxt = weak + others;
    done = [q for q in qs if q.answered];
    return QuizResult(
        id=jid(z),
        created=z.created,
        score=z.score,
        answered=len(done),
        total=len(qs),
        items=items,
        review_next=[concept_view(k) for k in nxt[0:6]],
    );
}

impl finish_quiz(course_id: str, quiz_id: str) -> QuizResult {
    c = find_course(course_id);
    z = find_quiz(c, quiz_id);
    qs = questions_of(z);
    done = [q for q in qs if q.answered];
    if len(done) == 0 {
        remove(z);
        raise RemoteRejected(
            detail="Answer at least one question before finishing. The empty quiz was discarded."
        );
    }
    if z.status != "finished" {
        z.status = "finished";
        z.finished = now_stamp();
        z.score = round(sum([q.score for q in done]) / len(done), 3);
    }
    return result_of(c, z);
}

impl quiz_result(course_id: str, quiz_id: str) -> QuizResult {
    c = find_course(course_id);
    return result_of(c, find_quiz(c, quiz_id));
}

impl abandon_quiz(course_id: str, quiz_id: str) -> bool {
    c = find_course(course_id);
    z = find_quiz(c, quiz_id);
    if z.status == "active" {
        if len([q for q in [z ->:Asks:->] if q.answered]) == 0 {
            for q in [z ->:Asks:->] {
                remove(q);
            }
            remove(z);
        } else {
            z.status = "finished";
            z.finished = now_stamp();
            done = [q for q in [z ->:Asks:->] if q.answered];
            z.score = round(sum([q.score for q in done]) / len(done), 3);
        }
    }
    return True;
}

impl words_of(text: str) -> list[str] {
    return [w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOP and len(w) > 1];
}

impl stem(w: str) -> str {
    if len(w) > 4 and w.endswith("ies") {
        return w[0:len(w) - 3] + "y";
    }
    if len(w) > 3 and w.endswith("s") and not w.endswith("ss") {
        return w[0:len(w) - 1];
    }
    return w;
}

impl chunks_for(course: Course) -> list[Chunk] {
    out: list[Chunk] = [];
    for n in [course ->:HasNote:->] {
        if n.text == "" {
            continue;
        }
        current = "";
        for para in n.text.split("\n") {
            p = para.strip();
            if p == "" {
                continue;
            }
            if len(current) + len(p) > 900 and current != "" {
                out.append(Chunk(note_id=jid(n), note=n.title, text=current));
                current = "";
            }
            current = current + "\n" + p if current != "" else p;
        }
        if current != "" {
            out.append(Chunk(note_id=jid(n), note=n.title, text=current));
        }
    }
    return out;
}

impl retrieve(course: Course, query: str, most: int) -> list[Chunk] {
    chunks = chunks_for(course);
    if len(chunks) == 0 {
        return [];
    }
    total = 0;
    for ch in chunks {
        total += len(ch.text);
    }
    if total <= 9000 {
        return chunks;
    }
    q = set([stem(w) for w in words_of(query)]);
    df: dict[str, int] = {};
    bags: list[list[str]] = [];
    for ch in chunks {
        bag = [stem(w) for w in words_of(ch.text)];
        bags.append(bag);
        for w in set(bag) {
            df[w] = df.get(w, 0) + 1;
        }
    }
    scored: list[tuple[float, int]] = [];
    for (i, bag) in enumerate(bags) {
        score = 0.0;
        for w in q {
            tf = bag.count(w);
            if tf > 0 {
                idf = math.log(1.0 + len(chunks) / (1.0 + df.get(w, 0)));
                score += idf * (1.0 + math.log(tf));
            }
        }
        scored.append((score, i));
    }
    ranked = sorted(scored, key=lambda (t: tuple[float, int]) -> float { -t[0] });
    picked: list[Chunk] = [];
    size = 0;
    for (score, i) in ranked {
        if score <= 0.0 or len(picked) >= most or size > 8000 {
            break;
        }
        picked.append(chunks[i]);
        size += len(chunks[i].text);
    }
    return picked;
}

impl chat_of(course: Course) -> ChatLog {
    found = [course ->:HasChat:->];
    if len(found) > 0 {
        return found[0];
    }
    return course +>:HasChat:+> ChatLog();
}

impl turn_view(course: Course, t: TurnRecord) -> ChatTurnView {
    refs: list[NoteRef] = [];
    for nid in t.cite_ids {
        for n in [course ->:HasNote:->] {
            if jid(n) == nid {
                refs.append(NoteRef(id=nid, title=n.title));
            }
        }
    }
    return ChatTurnView(role=t.role, text=t.text, cites=refs, covered=t.covered, at=t.at);
}

impl chat_history(course_id: str) -> list[ChatTurnView] {
    c = find_course(course_id);
    found = [c ->:HasChat:->];
    if len(found) == 0 {
        return [];
    }
    return [turn_view(c, t) for t in found[0].turns];
}

impl clear_chat(course_id: str) -> bool {
    c = find_course(course_id);
    for log in [c ->:HasChat:->] {
        log.turns = [];
    }
    return True;
}

impl ask_tutor(course_id: str, message: str) -> Iterator[ChatPiece] {
    c = find_course(course_id);
    question = message.strip();
    if question == "" {
        raise RemoteRejected(detail="Type a question first.");
    }
    if len(question) > 4000 {
        raise RemoteRejected(detail="That question is too long (4,000 characters at most).");
    }
    log = chat_of(c);
    prior = log.turns[-6:];
    log.turns = log.turns + [TurnRecord(role="user", text=question, at=now_stamp())];
    commit();
    last_user = "";
    for t in prior {
        if t.role == "user" {
            last_user = t.text;
        }
    }
    found = retrieve(c, question + " " + question + " " + last_user, 8);
    if len(found) == 0 {
        text = "I couldn't find this in your notes. This course has no processed notes yet, so "
            "upload some in the Notes tab first.";
        log.turns = log.turns + [
            TurnRecord(role="assistant", text=text, covered=False, at=now_stamp()),
        ];
        yield ChatPiece(kind="text", text=text);
        yield ChatPiece(kind="done", text=text, covered=False);
        return;
    }
    passages = [Passage(ref=i + 1, note=ch.note, text=ch.text) for (i, ch) in enumerate(found)];
    names = [k.name for k in [c ->:HasConcept:->]][0:200];
    recent = [PastTurn(role=t.role, text=t.text[0:1500]) for t in prior];
    answer = "";
    try {
        for ev in tutor(c.name, question, passages, names, recent) {
            if ev.kind == ByEventKind.TEXT {
                answer += ev.text;
                yield ChatPiece(kind="text", text=ev.text);
            }
        }
    } except ByError as err {
        log.turns = log.turns[0:len(log.turns) - 1];
        yield ChatPiece(kind="error", text=ai_problem(err));
        return;
    }
    covered = not answer.strip().startswith("I couldn't find this in your notes");
    cite_ids: list[str] = [];
    for m in re.findall(r"\[(\d+)\]", answer) {
        i = int(m) - 1;
        if i >= 0 and i < len(found) and found[i].note_id not in cite_ids {
            cite_ids.append(found[i].note_id);
        }
    }
    if not covered {
        cite_ids = [];
    }
    rec = TurnRecord(
        role="assistant", text=answer, cite_ids=cite_ids, covered=covered, at=now_stamp()
    );
    log.turns = log.turns + [rec];
    view = turn_view(c, rec);
    yield ChatPiece(kind="done", text=answer, cites=view.cites, covered=covered);
}

impl week_start(day: str) -> str {
    d = datetime.date.fromisoformat(day);
    return (d - datetime.timedelta(days=d.weekday())).isoformat();
}

impl answered_in(c: Course) -> list[Question] {
    found: list[Question] = [];
    for z in [c ->:HasQuiz:->] {
        for q in [z ->:Asks:->] {
            if q.answered and q.answered_at != "" {
                found.append(q);
            }
        }
    }
    return found;
}

impl course_days(c: Course) -> set[str] {
    days: set[str] = set();
    for q in answered_in(c) {
        days.add(q.answered_at[:10]);
    }
    for n in [c ->:HasNote:->] {
        if n.created != "" {
            days.add(n.created[:10]);
        }
    }
    for log in [c ->:HasChat:->] {
        for t in log.turns {
            if t.role == "user" and t.at != "" {
                days.add(t.at[:10]);
            }
        }
    }
    return days;
}

impl streaks(days: set[str], on: str) -> tuple[int, int] {
    current = 0;
    d = datetime.date.fromisoformat(on);
    if d.isoformat() not in days {
        d = d - datetime.timedelta(days=1);
    }
    while d.isoformat() in days {
        current += 1;
        d = d - datetime.timedelta(days=1);
    }
    best = 0;
    run = 0;
    prev: datetime.date | None = None;
    for day in sorted(days) {
        cur = datetime.date.fromisoformat(day);
        if prev is not None and (cur - prev).days == 1 {
            run += 1;
        } else {
            run = 1;
        }
        best = max(best, run);
        prev = cur;
    }
    return (current, max(best, current));
}

impl course_progress(c: Course) -> CourseProgress {
    concepts = [c ->:HasConcept:->];
    on = today();
    strong = 0;
    learning = 0;
    weak = 0;
    fresh = 0;
    for k in concepts {
        if k.reviews == 0 {
            fresh += 1;
        } elif k.mastery < 0.4 {
            weak += 1;
        } elif k.mastery < 0.75 {
            learning += 1;
        } else {
            strong += 1;
        }
    }
    avg = 0.0;
    if len(concepts) > 0 {
        avg = sum([k.mastery for k in concepts]) / len(concepts);
    }
    return CourseProgress(
        id=jid(c),
        name=c.name,
        mastery=round(avg, 3),
        concept_count=len(concepts),
        strong=strong,
        learning=learning,
        weak=weak,
        fresh=fresh,
        due_count=len([k for k in concepts if is_due(k, on)]),
    );
}

impl summary_view(r: SummaryRecord) -> WeeklySummary {
    return WeeklySummary(
        week_of=r.week_of,
        generated=r.generated,
        overview=r.overview,
        strong=list(r.strong),
        weak=list(r.weak),
        next_steps=list(r.next_steps),
    );
}

impl progress(course_id: str) -> ProgressView {
    c = find_course(course_id);
    on = today();
    all_days: set[str] = set();
    for other in [root --> [?:Course]] {
        all_days = all_days | course_days(other);
    }
    (current, best) = streaks(all_days, on);
    answered = answered_in(c);
    by_day: dict[str, list[float]] = {};
    for q in answered {
        day = q.answered_at[:10];
        if day not in by_day {
            by_day[day] = [];
        }
        by_day[day].append(q.score);
    }
    finished = [z for z in [c ->:HasQuiz:->] if z.status == "finished" and z.finished != ""];
    quiz_days: dict[str, int] = {};
    for z in finished {
        quiz_days[z.finished[:10]] = quiz_days.get(z.finished[:10], 0) + 1;
    }
    start = datetime.date.fromisoformat(on) - datetime.timedelta(days=27);
    days: list[DayStat] = [];
    for i in range(28) {
        day = (start + datetime.timedelta(days=i)).isoformat();
        scores = by_day.get(day, []);
        avg = -1.0;
        if len(scores) > 0 {
            avg = round(sum(scores) / len(scores), 3);
        }
        days.append(
            DayStat(
                day=day,
                answered=len(scores),
                quizzes=quiz_days.get(day, 0),
                score=avg,
                active=day in all_days,
            ),
        );
    }
    ordered = sorted(finished, key=lambda (z: Quiz) -> str { z.finished });
    points: list[ScorePoint] = [];
    for z in ordered[-12:] {
        points.append(
            ScorePoint(
                id=jid(z),
                day=z.finished[:10],
                score=z.score,
                answered=len([q for q in [z ->:Asks:->] if q.answered]),
            ),
        );
    }
    overall = -1.0;
    if len(answered) > 0 {
        overall = round(sum([q.score for q in answered]) / len(answered), 3);
    }
    concepts = sorted(
        [c ->:HasConcept:->],
        key=lambda (k: Concept) -> tuple[bool, float, str] {
            (k.reviews == 0, k.mastery, k.name.lower())
        },
    );
    week = week_start(on);
    summary: WeeklySummary | None = None;
    for r in [c ->:HasSummary:->] {
        summary = summary_view(r);
    }
    return ProgressView(
        course=course_progress(c),
        concepts=[concept_view(k) for k in concepts],
        days=days,
        scores=points,
        streak=current,
        best_streak=best,
        studied_today=on in all_days,
        quizzes_total=len(finished),
        answered_total=len(answered),
        avg_score=overall,
        courses=[course_progress(o) for o in [root --> [?:Course]]],
        summary=summary,
        week_of=week,
    );
}

impl weekly_report(course_id: str, refresh: bool = False) -> WeeklySummary {
    c = find_course(course_id);
    on = today();
    week = week_start(on);
    found = [c ->:HasSummary:->];
    if len(found) > 0 and not refresh and found[0].week_of == week {
        return summary_view(found[0]);
    }
    concepts = [c ->:HasConcept:->];
    if len(concepts) == 0 {
        raise RemoteRejected(
            detail="Add and process some notes first: the summary needs concepts to talk about."
        );
    }
    since = (datetime.date.fromisoformat(on) - datetime.timedelta(days=6)).isoformat();
    recent = [q for q in answered_in(c) if q.answered_at[:10] >= since];
    quizzes = [z for z in [c ->:HasQuiz:->] if z.status == "finished" and z.finished[:10] >= since];
    asked = 0;
    for log in [c ->:HasChat:->] {
        asked += len([t for t in log.turns if t.role == "user" and t.at[:10] >= since]);
    }
    days = len([d for d in course_days(c) if d >= since]);
    avg = 0.0;
    if len(recent) > 0 {
        avg = round(sum([q.score for q in recent]) / len(recent), 2);
    }
    activity = WeekActivity(
        quizzes=len(quizzes),
        questions_answered=len(recent),
        average_score=avg,
        days_studied=days,
        notes_added=len([n for n in [c ->:HasNote:->] if n.created[:10] >= since]),
        tutor_questions=asked,
    );
    standings = [
        ConceptStanding(
            name=k.name,
            mastery=round(k.mastery, 2),
            reviews=k.reviews,
            difficulty=k.difficulty,
            due=k.due,
        )
        for k in concepts
    ];
    try {
        made = weekly_summary(c.name, standings, activity, on);
    } except ByError as err {
        raise RemoteRejected(detail=ai_problem(err));
    }
    rec: SummaryRecord;
    if len(found) > 0 {
        rec = found[0];
    } else {
        rec = c +>:HasSummary:+> SummaryRecord();
    }
    rec.week_of = week;
    rec.generated = now_stamp();
    rec.overview = made.overview;
    rec.strong = [honest_strength(s, concepts) for s in made.strong];
    rec.weak = list(made.weak);
    rec.next_steps = list(made.next_steps);
    commit();
    return summary_view(rec);
}

impl honest_strength(item: str, concepts: list[Concept]) -> str {
    low = item.lower();
    if "getting there" in low {
        return item;
    }
    for k in sorted(concepts, key=lambda (k: Concept) -> int { -len(k.name) }) {
        if low.startswith(k.name.lower()) and k.mastery < 0.75 {
            return item + " (getting there)";
        }
    }
    return item;
}
