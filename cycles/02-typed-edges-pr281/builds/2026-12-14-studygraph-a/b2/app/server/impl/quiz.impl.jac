impl words_of(text: str) -> list[str] {
    return [w for w in re.findall(r"[a-z0-9]+", text.lower()) if len(w) > 2];
}

impl excerpt_for(concept: Concept, most: int = 1200) -> str {
    keys = words_of(concept.name);
    lines: list[str] = [];
    for n in [concept <-:Covers:<-] {
        pieces: list[str] = re.split(r"(?<=[.!?])\s+|\n+", n.text);
        for raw in pieces {
            line = raw.strip();
            if line != "" {
                lines.append(line);
            }
        }
    }
    scored: list[tuple[int, int]] = [];
    for (i, line) in enumerate(lines) {
        low = line.lower();
        hits = len([k for k in keys if k in low]);
        if concept.name.lower() in low {
            hits += 3;
        }
        if hits > 0 {
            scored.append((hits, i));
        }
    }
    scored.sort(key=lambda (p: tuple[int, int]) -> int { -p[0] });
    chosen = sorted([p[1] for p in scored[0:8]]);
    out = "";
    for i in chosen {
        if len(out) + len(lines[i]) > most {
            break;
        }
        out += lines[i] + " ";
    }
    return out.strip();
}

impl review_item(c: Concept) -> ReviewItem {
    return ReviewItem(
        concept_id=jid(c),
        name=c.name,
        mastery=c.mastery,
        band=mastery_band(c.mastery),
        next_review=c.next_review,
        last_score=c.last_score,
    );
}

impl apply_review(c: Concept, score: float) {
    now = time.time();
    q = max(0.0, min(1.0, score));
    c.mastery = round(c.mastery * 0.6 + q * 0.4, 4);
    if q >= 0.6 {
        if c.interval_days <= 0.0 {
            c.interval_days = 1.0;
        } elif q >= 0.85 {
            c.interval_days = min(MAX_INTERVAL_DAYS, c.interval_days * 2.5);
        } else {
            c.interval_days = min(MAX_INTERVAL_DAYS, c.interval_days * 1.6);
        }
        c.next_review = now + c.interval_days * DAY;
    } else {
        c.interval_days = 0.0;
        c.next_review = now + RETRY_SOON;
    }
    c.reviews += 1;
    c.last_score = q;
    c.last_reviewed = now;
}

impl question_view(i: int, it: QuizItem) -> QuestionView {
    return QuestionView(
        index=i,
        concept_id=it.concept_id,
        concept_name=it.concept_name,
        kind=it.kind,
        prompt=it.prompt,
        options=it.options,
        answered=it.answered,
        answer=it.answer,
        chosen=it.chosen,
        correct_index=it.correct_index if it.answered else -1,
        score=it.score,
        feedback=it.feedback if it.answered else "",
        missing=it.missing if it.answered else "",
        model_answer=it.model_answer if it.answered else "",
    );
}

impl quiz_view(q: QuizSession) -> QuizView {
    return QuizView(
        id=jid(q),
        created=q.created,
        finished=q.finished,
        questions=[question_view(i, it) for (i, it) in enumerate(q.items)],
    );
}

impl owned_quiz(course: Course, quiz_id: str) -> QuizSession {
    for q in [course --> [?:QuizSession]] {
        if jid(q) == quiz_id {
            return q;
        }
    }
    raise RemoteRejected(detail="That quiz was not found.");
}

impl active_quiz(course: Course) -> QuizSession | None {
    for q in [course --> [?:QuizSession]] {
        if not q.finished {
            return q;
        }
    }
    return None;
}

impl pick_concepts(course: Course, practice: bool) -> list[Concept] {
    now = time.time();
    concepts = course_concepts(course);
    pool = concepts if practice else [c for c in concepts if c.next_review <= now];
    ranked = sorted(
        pool, key=lambda (c: Concept) -> tuple[float, float] { (c.mastery, c.next_review) }
    );
    return ranked[0:QUIZ_SIZE];
}

impl build_items(picked: list[Concept]) -> list[QuizItem] {
    sources = [
        QuizSource(
            concept=c.name,
            definition=c.definition,
            difficulty=c.difficulty,
            excerpts=excerpt_for(c),
        )
        for c in picked
    ];
    shorts = max(1, round(len(picked) * 0.4));
    written = write_quiz(sources, shorts);
    by_key: dict[str, Concept] = {concept_key(c.name): c for c in picked};
    items: list[QuizItem] = [];
    used: list[str] = [];
    for (i, w) in enumerate(written.questions) {
        c = by_key.get(concept_key(w.concept), None);
        if c is None and i < len(picked) {
            c = picked[i];
        }
        if c is None or w.question.strip() == "" {
            continue;
        }
        cid = jid(c);
        if cid in used {
            continue;
        }
        used.append(cid);
        opts = [o.strip() for o in w.options if o.strip() != ""];
        if w.kind == QuestionKind.MULTIPLE_CHOICE
            and len(opts) >= 2
            and 0 <= w.correct_option
            and w.correct_option < len(opts)
        {
            right = opts[w.correct_option];
            random.shuffle(opts);
            items.append(
                QuizItem(
                    concept_id=cid,
                    concept_name=c.name,
                    kind="mcq",
                    prompt=w.question.strip(),
                    options=opts,
                    correct_index=opts.index(right),
                    model_answer=w.model_answer.strip() or right,
                    explanation=w.explanation.strip(),
                ),
            );
        } else {
            items.append(
                QuizItem(
                    concept_id=cid,
                    concept_name=c.name,
                    kind="short",
                    prompt=w.question.strip(),
                    model_answer=w.model_answer.strip(),
                    explanation=w.explanation.strip(),
                ),
            );
        }
    }
    return items;
}

impl quiz_status(course_id: str) -> QuizStatus {
    c = owned_course(course_id);
    now = time.time();
    concepts = course_concepts(c);
    later = sorted([k.next_review for k in concepts if k.next_review > now]);
    found = active_quiz(c);
    return QuizStatus(
        total=len(concepts),
        due=len([k for k in concepts if k.next_review <= now]),
        next_due=later[0] if len(later) > 0 else 0.0,
        active=quiz_view(found) if found is not None else None,
    );
}

impl start_quiz(course_id: str, practice: bool = False) -> QuizView {
    c = owned_course(course_id);
    found = active_quiz(c);
    if found is not None {
        if len([it for it in found.items if it.answered]) > 0 {
            return quiz_view(found);
        }
        remove(found);
    }
    picked = pick_concepts(c, practice);
    if len(picked) == 0 {
        if len(course_concepts(c)) == 0 {
            raise RemoteRejected(detail="This course has no concepts yet. Upload notes first.");
        }
        raise RemoteRejected(detail="Nothing is due for review right now.");
    }
    try {
        items = build_items(picked);
    } except Exception as e {
        raise RemoteRejected(
            detail=f"The AI could not write your quiz: {ai_problem(e)}. Please retry."
        );
    }
    if len(items) == 0 {
        raise RemoteRejected(detail="The AI did not write any usable questions. Please retry.");
    }
    q = QuizSession(created=time.time(), items=items);
    c ++> q;
    return quiz_view(q);
}

impl abandon_quiz(course_id: str, quiz_id: str) -> bool {
    c = owned_course(course_id);
    q = owned_quiz(c, quiz_id);
    if q.finished {
        return False;
    }
    if len([it for it in q.items if it.answered]) == 0 {
        remove(q);
    } else {
        q.items = [it for it in q.items if it.answered];
        q.finished = True;
        q.finished_at = time.time();
        q.score = sum([it.score for it in q.items]) / len(q.items);
    }
    return True;
}

impl answer_question(
    course_id: str, quiz_id: str, index: int, answer: str = "", chosen: int = -1
) -> QuestionView {
    c = owned_course(course_id);
    q = owned_quiz(c, quiz_id);
    if q.finished {
        raise RemoteRejected(detail="This quiz is already finished.");
    }
    if index < 0 or index >= len(q.items) {
        raise RemoteRejected(detail="That question does not exist.");
    }
    it = q.items[index];
    if it.answered {
        return question_view(index, it);
    }
    text = answer.strip()[0:2000];
    if it.kind == "mcq" {
        if chosen < 0 or chosen >= len(it.options) {
            raise RemoteRejected(detail="Pick one of the options.");
        }
        it.chosen = chosen;
        it.answer = it.options[chosen];
        it.score = 1.0 if chosen == it.correct_index else 0.0;
        it.feedback = it.explanation;
        if it.score < 1.0 {
            it.missing = f"The correct answer is: {it.options[it.correct_index]}";
        }
    } else {
        if text == "" {
            raise RemoteRejected(detail="Write an answer first, or skip the question.");
        }
        concept: Concept | None = None;
        for k in course_concepts(c) {
            if jid(k) == it.concept_id {
                concept = k;
            }
        }
        excerpts = excerpt_for(concept) if concept is not None else "";
        try {
            g = grade_answer(it.prompt, it.model_answer, excerpts, text);
        } except Exception as e {
            raise RemoteRejected(
                detail=f"The AI could not grade your answer: {ai_problem(e)}. Please retry."
            );
        }
        it.answer = text;
        it.score = round(max(0.0, min(1.0, g.score)), 2);
        right = g.right.strip();
        it.feedback = g.feedback.strip() or right;
        it.missing = g.missing.strip();
    }
    it.answered = True;
    for k in course_concepts(c) {
        if jid(k) == it.concept_id {
            apply_review(k, it.score);
        }
    }
    q.items = list(q.items);
    return question_view(index, it);
}

impl skip_question(course_id: str, quiz_id: str, index: int) -> QuestionView {
    c = owned_course(course_id);
    q = owned_quiz(c, quiz_id);
    if q.finished or index < 0 or index >= len(q.items) {
        raise RemoteRejected(detail="That question cannot be skipped.");
    }
    it = q.items[index];
    if not it.answered {
        it.answered = True;
        it.answer = "";
        it.score = 0.0;
        it.feedback = it.explanation;
        it.missing = "Skipped.";
        for k in course_concepts(c) {
            if jid(k) == it.concept_id {
                apply_review(k, 0.0);
            }
        }
        q.items = list(q.items);
    }
    return question_view(index, it);
}

impl finish_quiz(course_id: str, quiz_id: str) -> QuizResult {
    c = owned_course(course_id);
    q = owned_quiz(c, quiz_id);
    done = [it for it in q.items if it.answered];
    if not q.finished {
        if len(done) == 0 {
            raise RemoteRejected(detail="Answer at least one question first.");
        }
        q.items = done;
        q.finished = True;
        q.finished_at = time.time();
        q.score = round(sum([it.score for it in done]) / len(done), 4);
    }
    quizzed = [it.concept_id for it in q.items];
    concepts = course_concepts(c);
    reviewed = [review_item(k) for k in concepts if jid(k) in quizzed];
    missed = [k for k in concepts if jid(k) in quizzed and k.last_score < 0.6];
    missed_ids = [jid(k) for k in missed];
    rest = sorted(
        [k for k in concepts if jid(k) not in missed_ids and mastery_band(k.mastery) != "strong"],
        key=lambda (k: Concept) -> tuple[float, float] { (k.mastery, k.next_review) },
    );
    upcoming = sorted(missed, key=lambda (k: Concept) -> float { k.mastery }) + rest;
    return QuizResult(
        quiz=quiz_view(q),
        score=q.score,
        correct=len([it for it in q.items if it.score >= 0.6]),
        review_next=[review_item(k) for k in upcoming][0:6],
        reviewed=reviewed,
    );
}

impl quiz_history(course_id: str) -> list[QuizSummary] {
    c = owned_course(course_id);
    done = [q for q in [c --> [?:QuizSession]] if q.finished];
    out = [
        QuizSummary(
            id=jid(q),
            created=q.created,
            finished_at=q.finished_at,
            score=q.score,
            count=len(q.items),
        )
        for q in done
    ];
    return sorted(out, key=lambda (s: QuizSummary) -> float { -s.finished_at });
}
