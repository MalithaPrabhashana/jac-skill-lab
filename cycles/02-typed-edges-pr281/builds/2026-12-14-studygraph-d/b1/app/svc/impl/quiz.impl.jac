impl course_quiz(course: Course, quiz_id: str) -> Quiz {
    for q in [course --> [?:Quiz]] {
        if jid(q) == quiz_id {
            return q;
        }
    }
    raise RemoteRejected(detail="That quiz was not found in this course.");
}

impl questions_of(quiz: Quiz) -> list[Question] {
    return sorted([quiz --> [?:Question]], key=lambda (q: Question) -> int { q.order });
}

impl tested(q: Question) -> Concept | None {
    found = [q ->:Tests:->];
    return found[0] if found else None;
}

impl pick_concepts(course: Course) -> list[Concept] {
    t = now();
    concepts = concepts_of(course);
    due = sorted(
        [c for c in concepts if c.next_review <= t],
        key=lambda (c: Concept) -> tuple[float, float] { (c.mastery, c.next_review) },
    );
    later = sorted(
        [c for c in concepts if c.next_review > t],
        key=lambda (c: Concept) -> tuple[float, float] { (c.mastery, c.next_review) },
    );
    return (due + later)[:QUIZ_SIZE];
}

impl excerpts_for(concepts: list[Concept], most: int) -> list[Excerpt] {
    out: list[Excerpt] = [];
    used = 0;
    seen: set[str] = set();
    for c in concepts {
        words = [w for w in c.name.lower().split() if len(w) > 3] or [c.name.lower()];
        for n in [c ->:FromNote:->] {
            for para in n.text.split("\n\n") {
                chunk = para.strip();
                low = chunk.lower();
                if chunk == "" or chunk in seen {
                    continue;
                }
                if any([w in low for w in words]) {
                    piece = chunk[:900];
                    if used + len(piece) > most {
                        return out;
                    }
                    seen.add(chunk);
                    out.append(Excerpt(note=n.title, text=piece));
                    used += len(piece);
                    break;
                }
            }
        }
    }
    return out;
}

impl apply_review(c: Concept, score: float) -> float {
    t = now();
    c.reviews += 1;
    c.last_score = score;
    c.last_reviewed = t;
    c.mastery = round(min(1.0, max(0.0, c.mastery + 0.45 * (score - c.mastery))), 3);
    if score >= PASS {
        c.reps += 1;
        if c.reps == 1 {
            c.interval_days = 1.0;
        } elif c.reps == 2 {
            c.interval_days = 3.0;
        } else {
            c.interval_days = round(c.interval_days * (1.5 + c.mastery), 1);
        }
    } else {
        c.reps = 0;
        c.interval_days = 0.0;
    }
    c.next_review = t + c.interval_days * DAY;
    return c.mastery;
}

impl view_of(quiz: Quiz) -> QuizView {
    questions: list[QuestionView] = [];
    changes: list[MasteryChange] = [];
    concepts: list[Concept] = [];
    for q in questions_of(quiz) {
        c = tested(q);
        cid = jid(c) if c is not None else "";
        correct = "";
        if q.answered {
            correct = q.choices[q.correct_choice]
                if q.kind == "mcq" and 0 <= q.correct_choice < len(q.choices)
                else q.reference;
        }
        questions.append(
            QuestionView(
                index=q.order,
                concept_id=cid,
                concept=q.concept,
                kind=q.kind,
                prompt=q.prompt,
                choices=q.choices,
                answered=q.answered,
                answer=q.answer,
                score=q.score,
                verdict=q.verdict,
                right=q.right,
                missing=q.missing,
                correct_answer=correct,
            ),
        );
        if q.answered and c is not None {
            changes.append(
                MasteryChange(
                    concept_id=cid,
                    concept=q.concept,
                    before=q.before,
                    after=q.after,
                    level=level_of(c.mastery),
                    next_review=c.next_review,
                ),
            );
            if jid(c) not in [jid(x) for x in concepts] {
                concepts.append(c);
            }
        }
    }
    review: list[ConceptInfo] = [];
    if quiz.status == "done" {
        ordered = sorted(
            concepts, key=lambda (c: Concept) -> tuple[float, float] { (c.mastery, c.next_review) }
        );
        review = [concept_info(c) for c in ordered if c.mastery < 0.75][:5];
        if not review {
            review = [concept_info(c) for c in ordered][:3];
        }
    }
    return QuizView(
        id=jid(quiz),
        status=quiz.status,
        created=quiz.created,
        questions=questions,
        current=quiz.current,
        score=quiz.score,
        changes=changes,
        review_next=review,
    );
}

impl active_quiz(course_id: str) -> QuizView | None {
    course = my_course(course_id);
    for q in [course --> [?:Quiz]] {
        if q.status == "active" {
            return view_of(q);
        }
    }
    return None;
}

impl start_quiz(course_id: str) -> QuizReply {
    course = my_course(course_id);
    for q in [course --> [?:Quiz]] {
        if q.status == "active" {
            return QuizReply(quiz=view_of(q));
        }
    }
    picked = pick_concepts(course);
    if not picked {
        return QuizReply(
            error="There are no concepts to quiz yet. Upload notes in the Notes tab first."
        );
    }
    targets: list[QuizTarget] = [];
    for (i, c) in enumerate(picked) {
        targets.append(
            QuizTarget(
                concept=c.name,
                definition=c.definition,
                difficulty=c.difficulty,
                kind=QuestionKind.MULTIPLE_CHOICE if i % 2 == 0 else QuestionKind.SHORT_ANSWER,
            ),
        );
    }
    try {
        draft = write_quiz(targets, excerpts_for(picked, 14000));
    } except ByError as e {
        return QuizReply(
            error="The AI couldn't write your quiz right now (" + ai_reason(e) + "). Please retry."
        );
    }
    by_key: dict[str, Concept] = {};
    for c in picked {
        by_key[concept_key(c.name)] = c;
    }
    quiz = Quiz(created=now());
    made = 0;
    used: set[str] = set();
    for (i, d) in enumerate(draft.questions) {
        c = by_key.get(concept_key(d.concept));
        if c is None and i < len(picked) {
            c = picked[i];
        }
        if c is None or jid(c) in used or d.prompt.strip() == "" {
            continue;
        }
        used.add(jid(c));
        kind = "mcq" if d.kind == QuestionKind.MULTIPLE_CHOICE else "short";
        choices = [x.strip() for x in d.choices if x.strip() != ""];
        correct = -1;
        if kind == "mcq" and (len(choices) < 2 or not (0 <= d.correct_choice < len(choices))) {
            kind = "short";
        }
        if kind == "mcq" {
            right_text = choices[d.correct_choice];
            random.shuffle(choices);
            correct = choices.index(right_text);
        }
        made_q = quiz ++> Question(
            order=made,
            concept=c.name,
            kind=kind,
            prompt=d.prompt.strip(),
            choices=choices if kind == "mcq" else [],
            correct_choice=correct,
            reference=d.reference_answer.strip(),
        );
        made_q +>:Tests:+> c;
        made += 1;
    }
    if made == 0 {
        return QuizReply(error="The AI returned no usable questions. Please retry.");
    }
    course ++> quiz;
    return QuizReply(quiz=view_of(quiz));
}

impl finish(quiz: Quiz) {
    qs = questions_of(quiz);
    total = sum([q.score for q in qs]);
    quiz.status = "done";
    quiz.finished = now();
    quiz.score = round(total / len(qs), 3) if qs else 0.0;
    act = today_activity();
    act.quizzes += 1;
    act.questions += len(qs);
    act.score_total += total;
}

impl answer_question(course_id: str, quiz_id: str, index: int, answer: str) -> QuizReply {
    course = my_course(course_id);
    quiz = course_quiz(course, quiz_id);
    if quiz.status != "active" {
        return QuizReply(quiz=view_of(quiz), error="This quiz is already finished.");
    }
    qs = questions_of(quiz);
    if index < 0 or index >= len(qs) {
        raise RemoteRejected(detail="That question is not part of this quiz.");
    }
    q = qs[index];
    if q.answered {
        return QuizReply(quiz=view_of(quiz));
    }
    given = answer.strip()[:2000];
    score = 0.0;
    verdict = "";
    right = "";
    missing = "";
    if q.kind == "mcq" {
        correct_text = q.choices[q.correct_choice];
        if given == correct_text {
            score = 1.0;
            verdict = "Correct!";
            right = q.reference;
        } else {
            verdict = "Not quite. The right answer is: " + correct_text;
            missing = q.reference;
        }
    } elif given == "" {
        verdict = "No answer given.";
        missing = q.reference;
    } else {
        c = tested(q);
        try {
            g = grade_answer(
                q.prompt,
                q.concept,
                q.reference,
                excerpts_for([c], 3000) if c is not None else [],
                given,
            );
        } except ByError as e {
            return QuizReply(
                quiz=view_of(quiz),
                error="The AI grader is unavailable right now ("
                    + ai_reason(e)
                    + "). Your answer is kept: retry to grade it.",
            );
        }
        score = round(min(1.0, max(0.0, g.score)), 2);
        verdict = g.verdict;
        right = g.right;
        missing = g.missing;
    }
    q.answer = given;
    q.score = score;
    q.verdict = verdict;
    q.right = right;
    q.missing = missing;
    q.answered = True;
    c = tested(q);
    if c is not None {
        q.before = c.mastery;
        q.after = apply_review(c, score);
    }
    quiz.current = index + 1;
    if all([x.answered for x in qs]) {
        finish(quiz);
    }
    return QuizReply(quiz=view_of(quiz));
}

impl get_quiz(course_id: str, quiz_id: str) -> QuizView {
    return view_of(course_quiz(my_course(course_id), quiz_id));
}

impl abandon_quiz(course_id: str, quiz_id: str) -> bool {
    course = my_course(course_id);
    quiz = course_quiz(course, quiz_id);
    if quiz.status != "active" {
        return False;
    }
    if any([q.answered for q in questions_of(quiz)]) {
        finish(quiz);
        return True;
    }
    for q in questions_of(quiz) {
        remove(q);
    }
    remove(quiz);
    return True;
}

impl quiz_history(course_id: str) -> list[QuizSummary] {
    course = my_course(course_id);
    done = [q for q in [course --> [?:Quiz]] if q.status == "done"];
    ordered = sorted(done, key=lambda (q: Quiz) -> float { -q.created });
    return [
        QuizSummary(
            id=jid(q),
            created=q.created,
            status=q.status,
            score=q.score,
            questions=len([q --> [?:Question]]),
        )
        for q in ordered
    ];
}
