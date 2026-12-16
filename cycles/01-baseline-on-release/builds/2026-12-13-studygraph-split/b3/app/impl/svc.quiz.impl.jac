impl excerpt_for(course: Course, c: Concept, most: int) -> str {
    texts: list[str] = [];
    for n in [course --> [?:Note]] {
        if jid(n) in c.source_notes and n.text != "" {
            texts.append(n.text);
        }
    }
    if len(texts) == 0 {
        return "";
    }
    needle = c.name.lower();
    half = most // 2;
    for t in texts {
        low = t.lower();
        at = low.find(needle);
        if at < 0 {
            first = needle.split(" ")[0];
            if len(first) > 3 {
                at = low.find(first);
            }
        }
        if at >= 0 {
            start = max(0, at - half);
            end = min(len(t), at + half);
            return t[start:end];
        }
    }
    return texts[0][:most];
}

impl is_due(c: Concept) -> bool {
    return c.due == "" or c.due <= today();
}

impl owned_quiz(course: Course, quiz_id: str) -> QuizRun {
    for r in [course --> [?:QuizRun]] {
        if jid(r) == quiz_id {
            return r;
        }
    }
    raise RemoteRejected(detail="That quiz was not found in this course.");
}

impl question_view(i: int, q: QuizItem) -> QuestionView {
    return QuestionView(
        index=i,
        concept_id=q.concept_id,
        concept=q.concept,
        kind=q.kind,
        prompt=q.prompt,
        choices=q.choices,
        answered=q.answered,
        answer=q.answer,
        score=q.score,
        feedback=q.feedback,
        right_points=q.right_points,
        missing_points=q.missing_points,
        correct_index=q.correct_index if q.answered else -1,
        expected=q.expected if q.answered else "",
    );
}

impl quiz_view(run: QuizRun) -> QuizView {
    return QuizView(
        id=jid(run),
        created=run.created,
        finished=run.finished,
        questions=[question_view(i, q) for (i, q) in enumerate(run.items)],
    );
}

impl review_next(course: Course) -> list[ConceptInfo] {
    concepts = course_concepts(course);
    ranked = sorted(
        concepts, key=lambda (c: Concept) -> tuple[str, float] { (c.due or "0000", c.mastery) }
    );
    weakest = sorted(concepts, key=lambda (c: Concept) -> float { c.mastery });
    picked: list[Concept] = [];
    seen: set[str] = set();
    for c in weakest[:3] + ranked[:5] {
        cid = jid(c);
        if cid not in seen and c.mastery < 0.75 {
            picked.append(c);
            seen.add(cid);
        }
    }
    return [concept_info(c) for c in picked[:6]];
}

impl schedule(c: Concept, score: float) -> ConceptResult {
    before = c.mastery;
    c.mastery = round(0.5 * c.mastery + 0.5 * score, 3);
    if score >= 0.6 {
        if c.interval_days < 1.0 {
            c.interval_days = 1.0;
        } elif c.interval_days < 3.0 {
            c.interval_days = 3.0;
        } else {
            c.interval_days = min(float(round(c.interval_days * (1.5 + score))), 60.0);
        }
    } else {
        c.interval_days = 1.0;
    }
    days = int(c.interval_days);
    c.due = (date.today() + timedelta(days=days)).isoformat();
    c.reviews += 1;
    c.last_score = score;
    c.last_reviewed = today();
    return ConceptResult(
        concept_id=jid(c),
        name=c.name,
        score=score,
        mastery_before=before,
        mastery=c.mastery,
        next_due=c.due,
        interval_days=days,
    );
}

impl quiz_home(course_id: str) -> QuizHome {
    course = owned_course(course_id);
    concepts = course_concepts(course);
    active: QuizView | None = None;
    finished: list[QuizRun] = [];
    for r in [course --> [?:QuizRun]] {
        if r.finished {
            finished.append(r);
        } elif active is None {
            active = quiz_view(r);
        }
    }
    finished = sorted(finished, key=lambda (r: QuizRun) -> str { r.finished_at }, reverse=True);
    upcoming = sorted([c.due for c in concepts if not is_due(c)]);
    return QuizHome(
        active=active,
        due_count=len([c for c in concepts if is_due(c)]),
        concept_count=len(concepts),
        next_due=upcoming[0] if len(upcoming) > 0 else "",
        recent=[
            QuizSummary(
                id=jid(r),
                created=r.created,
                finished_at=r.finished_at,
                score=r.score,
                count=len([q for q in r.items if q.answered]),
            )
            for r in finished[:8]
        ],
    );
}

impl start_quiz(course_id: str, practice: bool) -> QuizView {
    course = owned_course(course_id);
    for r in [course --> [?:QuizRun]] {
        if not r.finished {
            return quiz_view(r);
        }
    }
    concepts = course_concepts(course);
    if len(concepts) == 0 {
        raise RemoteRejected(
            detail="Upload and process some notes first, so there are concepts to quiz you on."
        );
    }
    due = [c for c in concepts if is_due(c)];
    pool = due;
    if len(pool) == 0 and practice {
        pool = concepts;
    }
    if len(pool) == 0 {
        raise RemoteRejected(detail="Nothing is due for review right now.");
    }
    pool = sorted(pool, key=lambda (c: Concept) -> tuple[float, str] { (c.mastery, c.due) })[:10];
    sources: list[QuizSource] = [];
    for (i, c) in enumerate(pool) {
        wanted = QuestionKind.SHORT_ANSWER if i % 3 == 1 else QuestionKind.MULTIPLE_CHOICE;
        sources.append(
            QuizSource(
                concept=c.name,
                definition=c.definition,
                excerpt=excerpt_for(course, c, 1400),
                kind=wanted,
            ),
        );
    }
    try {
        draft = write_quiz(sources);
    } except ByError as e {
        raise RemoteRejected(detail=friendly_error(e));
    }
    by_name: dict[str, DraftQuestion] = {};
    for d in draft.questions {
        by_name[d.concept.strip().lower()] = d;
    }
    items: list[QuizItem] = [];
    for (i, c) in enumerate(pool) {
        d = by_name.get(c.name.lower());
        if d is None and i < len(draft.questions) {
            d = draft.questions[i];
        }
        if d is None or d.prompt.strip() == "" {
            continue;
        }
        kind = "short";
        choices: list[str] = [];
        correct = -1;
        if d.kind == QuestionKind.MULTIPLE_CHOICE
            and len(d.choices) >= 2
            and 0 <= d.correct_index
            and d.correct_index < len(d.choices)
        {
            kind = "mcq";
            right_text = d.choices[d.correct_index].strip();
            choices = [x.strip() for x in d.choices];
            random.shuffle(choices);
            correct = choices.index(right_text);
        }
        items.append(
            QuizItem(
                concept_id=jid(c),
                concept=c.name,
                kind=kind,
                prompt=d.prompt.strip(),
                choices=choices,
                correct_index=correct,
                expected=d.expected_answer.strip(),
                explanation=d.explanation.strip(),
                excerpt=sources[i].excerpt,
            ),
        );
    }
    if len(items) == 0 {
        raise RemoteRejected(
            detail="The AI could not write questions from these notes. Please try again."
        );
    }
    run = QuizRun(created=now_iso(), items=items);
    course ++> run;
    return quiz_view(run);
}

impl answer_question(course_id: str, quiz_id: str, index: int, answer: str) -> QuestionView {
    course = owned_course(course_id);
    run = owned_quiz(course, quiz_id);
    if run.finished {
        raise RemoteRejected(detail="This quiz is already finished.");
    }
    if index < 0 or index >= len(run.items) {
        raise RemoteRejected(detail="That question is not in this quiz.");
    }
    q = run.items[index];
    if q.answered {
        return question_view(index, q);
    }
    if q.kind == "mcq" {
        picked = -1;
        try {
            picked = int(answer);
        } except ValueError {
            picked = -1;
        }
        right = picked == q.correct_index;
        q.answer = answer;
        q.score = 1.0 if right else 0.0;
        q.feedback = q.explanation;
        if right {
            q.right_points = "You picked the correct answer.";
        } else {
            q.missing_points = "The correct answer was: " + q.choices[q.correct_index];
        }
    } else {
        text = answer.strip();
        q.answer = text;
        if text == "" {
            q.score = 0.0;
            q.missing_points = "No answer was given.";
            q.feedback = q.explanation or q.expected;
        } else {
            try {
                g = grade_answer(q.prompt, q.expected, q.excerpt, text[:2000]);
            } except ByError as e {
                raise RemoteRejected(detail=friendly_error(e));
            }
            q.score = max(0.0, min(1.0, g.score));
            q.right_points = g.right_points;
            q.missing_points = g.missing_points;
            q.feedback = g.feedback;
        }
    }
    q.answered = True;
    run.items = list(run.items);
    return question_view(index, q);
}

impl finish_quiz(course_id: str, quiz_id: str) -> QuizResult {
    course = owned_course(course_id);
    run = owned_quiz(course, quiz_id);
    if run.finished {
        return quiz_result(course_id, quiz_id);
    }
    by_id: dict[str, Concept] = {};
    for c in course_concepts(course) {
        by_id[jid(c)] = c;
    }
    scores: dict[str, list[float]] = {};
    for q in run.items {
        if q.answered {
            got = scores.get(q.concept_id, []);
            scores[q.concept_id] = got + [q.score];
        }
    }
    results: list[ConceptResult] = [];
    total = 0.0;
    count = 0;
    for (cid, vals) in scores.items() {
        avg = sum(vals) / len(vals);
        total += sum(vals);
        count += len(vals);
        c = by_id.get(cid);
        if c is not None {
            results.append(schedule(c, avg));
        }
    }
    run.finished = True;
    run.finished_at = now_iso();
    run.score = total / count if count > 0 else 0.0;
    run.results = results;
    return QuizResult(
        id=jid(run),
        score=run.score,
        finished_at=run.finished_at,
        items=results,
        review_next=review_next(course),
    );
}

impl quiz_result(course_id: str, quiz_id: str) -> QuizResult {
    course = owned_course(course_id);
    run = owned_quiz(course, quiz_id);
    return QuizResult(
        id=jid(run),
        score=run.score,
        finished_at=run.finished_at,
        items=run.results,
        review_next=review_next(course),
    );
}

impl abandon_quiz(course_id: str, quiz_id: str) -> bool {
    course = owned_course(course_id);
    run = owned_quiz(course, quiz_id);
    if run.finished {
        return False;
    }
    remove(run);
    return True;
}
