impl excerpt_for(k: Concept) -> str {
    best = "";
    key = k.name.lower();
    for n in concept_notes(k) {
        text = n.text;
        at = text.lower().find(key);
        if at < 0 {
            words = [w for w in key.split() if len(w) > 3];
            for w in words {
                at = text.lower().find(w);
                if at >= 0 {
                    break;
                }
            }
        }
        if at >= 0 {
            start = max(0, at - 300);
            return text[start:start + 900];
        }
        if best == "" {
            best = text[:900];
        }
    }
    return best;
}

impl pick_concepts(c: Course) -> list[Concept] {
    t = now();
    ks = course_concepts(c);
    due = sorted(
        [k for k in ks if k.next_review <= t],
        key=lambda (k: Concept) -> float { k.mastery * 10.0 + k.next_review / 1e10 },
    );
    picked = due[:QUIZ_SIZE];
    if len(picked) < QUIZ_SIZE {
        rest = sorted(
            [k for k in ks if k.next_review > t], key=lambda (k: Concept) -> float { k.next_review }
        );
        picked = picked + rest[:QUIZ_SIZE - len(picked)];
    }
    return picked;
}

impl item_view(i: int, it: QuizItem) -> QuestionView {
    return QuestionView(
        index=i,
        concept_id=it.concept_id,
        concept=it.concept,
        kind=it.kind,
        prompt=it.prompt,
        options=it.options,
        answered=it.answered,
        given=it.given,
        score=it.score,
        correct=it.correct,
        feedback=it.feedback if it.answered else "",
        correct_answer=(it.reference_answer if it.answered else ""),
    );
}

impl quiz_view(c: Course, q: Quiz) -> QuizView {
    return QuizView(
        id=q.id,
        course_id=c.id,
        created=q.created,
        finished=q.finished,
        questions=[item_view(i, it) for (i, it) in enumerate(q.items)],
    );
}

impl active_quiz(c: Course) -> Quiz | None {
    for q in course_quizzes(c) {
        if not q.finished {
            return q;
        }
    }
    return None;
}

impl find_quiz(c: Course, qid: str) -> Quiz {
    for q in course_quizzes(c) {
        if q.id == qid {
            return q;
        }
    }
    raise RemoteRejected(detail="That quiz was not found.");
}

impl schedule(k: Concept, score: float) {
    k.mastery = round(min(1.0, max(0.0, k.mastery * 0.5 + score * 0.5)), 4);
    k.reviews = k.reviews + 1;
    if score >= 0.6 {
        if k.interval < 1.0 {
            k.interval = 1.0;
        } elif score >= 0.85 {
            k.interval = min(k.interval * 2.5, 120.0);
        } else {
            k.interval = min(k.interval * 1.6, 120.0);
        }
    } else {
        k.interval = 0.0;
    }
    k.next_review = now() + k.interval * DAY;
}

impl get_active_quiz(course_id: str) -> QuizView | None {
    c = find_course(course_id);
    q = active_quiz(c);
    if q is None {
        return None;
    }
    return quiz_view(c, q);
}

impl start_quiz(course_id: str) -> QuizStart {
    c = find_course(course_id);
    open_one = active_quiz(c);
    if open_one is not None {
        return QuizStart(quiz=quiz_view(c, open_one));
    }
    chosen = pick_concepts(c);
    if len(chosen) == 0 {
        return QuizStart(error="There are no concepts to quiz yet. Upload notes first.");
    }
    briefs = [
        QuizConcept(
            name=k.name,
            definition=k.definition,
            difficulty=k.difficulty,
            mastery=k.mastery,
            excerpt=excerpt_for(k),
        )
        for k in chosen
    ];
    mc = int(math.ceil(len(chosen) * 0.6));
    short = len(chosen) - mc;
    try {
        written = write_questions(briefs, mc, short);
    } except ByError as e {
        return QuizStart(error="Could not write your quiz: " + explain(e));
    }
    by_key: dict[str, Concept] = {};
    for k in chosen {
        by_key[concept_key(k.name)] = k;
    }
    used: list[str] = [];
    items: list[QuizItem] = [];
    for w in written {
        k = by_key.get(concept_key(w.concept), None);
        if k is None or k.id in used or w.prompt.strip() == "" {
            continue;
        }
        used.append(k.id);
        is_mc = w.kind == QuestionKind.MULTIPLE_CHOICE
            and len(w.options) >= 2
            and 0 <= w.correct_option < len(w.options);
        if is_mc {
            items.append(
                QuizItem(
                    concept_id=k.id,
                    concept=k.name,
                    kind="mc",
                    prompt=w.prompt,
                    options=w.options,
                    correct_option=w.correct_option,
                    reference_answer=w.options[w.correct_option],
                    explanation=w.explanation,
                ),
            );
        } else {
            items.append(
                QuizItem(
                    concept_id=k.id,
                    concept=k.name,
                    kind="short",
                    prompt=w.prompt,
                    reference_answer=w.reference_answer,
                    explanation=w.explanation,
                ),
            );
        }
    }
    if len(items) == 0 {
        return QuizStart(error="The AI returned no usable questions. Please try again.");
    }
    q = Quiz(id=new_id(), created=now(), items=items);
    c +>:HasQuiz:+> q;
    return QuizStart(quiz=quiz_view(c, q));
}

impl answer_question(course_id: str, quiz_id: str, index: int, answer: str) -> AnswerOutcome {
    c = find_course(course_id);
    q = find_quiz(c, quiz_id);
    if q.finished {
        return AnswerOutcome(error="This quiz is already finished.");
    }
    if index < 0 or index >= len(q.items) {
        return AnswerOutcome(error="No such question.");
    }
    it = q.items[index];
    if it.answered {
        return AnswerOutcome(question=item_view(index, it));
    }
    k: Concept | None = None;
    for x in course_concepts(c) {
        if x.id == it.concept_id {
            k = x;
        }
    }
    score = 0.0;
    feedback = "";
    if it.kind == "mc" {
        picked = -1;
        try {
            picked = int(answer);
        } except Exception {
            picked = -1;
        }
        score = 1.0 if picked == it.correct_option else 0.0;
        given = it.options[picked] if 0 <= picked < len(it.options) else "";
        feedback = it.explanation;
        it.given = given;
    } else {
        if answer.strip() == "" {
            score = 0.0;
            feedback = "No answer was given. " + it.explanation;
        } else {
            brief = QuizConcept(
                name=it.concept,
                definition=k.definition if k is not None else "",
                difficulty=k.difficulty if k is not None else "medium",
                mastery=k.mastery if k is not None else 0.0,
                excerpt=excerpt_for(k) if k is not None else "",
            );
            try {
                g = grade_answer(it.prompt, it.reference_answer, brief, answer.strip()[:2000]);
            } except ByError as e {
                return AnswerOutcome(error="Could not grade your answer: " + explain(e));
            }
            score = min(1.0, max(0.0, g.score));
            feedback = g.feedback;
        }
        it.given = answer.strip()[:2000];
    }
    it.answered = True;
    it.score = round(score, 3);
    it.correct = score >= 0.6;
    it.feedback = feedback;
    if k is not None {
        it.mastery_before = k.mastery;
        schedule(k, score);
        it.mastery_after = k.mastery;
        it.next_review = k.next_review;
    }
    q.items = [x for x in q.items];
    log_activity();
    return AnswerOutcome(question=item_view(index, it));
}

impl finish_quiz(course_id: str, quiz_id: str) -> QuizResult {
    c = find_course(course_id);
    q = find_quiz(c, quiz_id);
    if not q.finished {
        q.finished = True;
        q.finished_at = now();
        q.items = [x for x in q.items];
    }
    done = [it for it in q.items if it.answered];
    avg = sum([it.score for it in done]) / len(done) if len(done) > 0 else 0.0;
    items = [
        ResultItem(
            concept_id=it.concept_id,
            concept=it.concept,
            score=it.score,
            mastery_before=it.mastery_before,
            mastery_after=it.mastery_after,
            next_review=it.next_review,
        )
        for it in done
    ];
    ks = course_concepts(c);
    ranked = sorted(
        ks,
        key=lambda (k: Concept) -> float {
            k.mastery * 10.0
                + (0.0 if k.reviews > 0 else 0.3)
                + max(0.0, k.next_review - now()) / DAY / 100.0
        },
    );
    return QuizResult(
        quiz_id=q.id,
        score=round(avg, 3),
        answered=len(done),
        total=len(q.items),
        items=items,
        review_next=[concept_info(k) for k in ranked[:5]],
    );
}

impl discard_quiz(course_id: str, quiz_id: str) -> bool {
    c = find_course(course_id);
    q = find_quiz(c, quiz_id);
    if q.finished {
        return False;
    }
    if len([it for it in q.items if it.answered]) > 0 {
        q.finished = True;
        q.finished_at = now();
    } else {
        del q;
    }
    return True;
}
