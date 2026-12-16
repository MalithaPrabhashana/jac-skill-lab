impl apply_review(k: Concept, score: float) -> float {
    s = max(0.0, min(1.0, score));
    k.mastery = round(k.mastery + 0.5 * (s - k.mastery), 4);
    if s < 0.6 {
        k.interval = 0.0;
        k.due = now() + 600.0;
    } elif s < 0.85 {
        k.interval = max(1.0, k.interval * 1.5);
        k.due = now() + k.interval * DAY;
    } else {
        k.interval = max(1.0, k.interval * 2.5);
        k.due = now() + k.interval * DAY;
    }
    k.reviews += 1;
    k.last_score = s;
    k.last_review = now();
    return k.mastery;
}

impl excerpt_for(k: Concept, size: int = 900) -> str {
    notes = [k ->:FromNote:->];
    words = [w for w in re.split(r"\W+", k.name.lower()) if len(w) > 2];
    for n in notes {
        low = n.text.lower();
        at = low.find(k.name.lower());
        if at < 0 and len(words) > 0 {
            at = low.find(words[0]);
        }
        if at >= 0 {
            start = max(0, at - size // 3);
            return n.text[start:start + size];
        }
    }
    if len(notes) > 0 {
        return notes[0].text[:size];
    }
    return "";
}

impl pick_concepts(course: Course) -> list[Concept] {
    t = now();
    all = [course ->:HasConcept:->];
    due = sorted(
        [k for k in all if k.due <= t],
        key=lambda (k: Concept) -> float { k.mastery * 10.0 + k.due / 1e10 },
    );
    chosen = due[:QUIZ_SIZE];
    if len(chosen) < QUIZ_SIZE {
        ids = set([jid(k) for k in chosen]);
        rest = sorted(
            [k for k in all if jid(k) not in ids], key=lambda (k: Concept) -> float { k.due }
        );
        chosen = chosen + rest[:QUIZ_SIZE - len(chosen)];
    }
    return chosen;
}

impl question_view(q: Question, k: Concept | None) -> QuestionView {
    return QuestionView(
        position=q.position,
        concept_id=jid(k) if k is not None else "",
        concept=k.name if k is not None else "",
        difficulty=k.difficulty if k is not None else "medium",
        kind=q.kind,
        prompt=q.prompt,
        options=q.options,
        answered=q.answered,
        user_answer=q.user_answer,
        score=q.score,
        feedback=q.feedback,
        correct_option=q.correct_option if q.answered else -1,
        model_answer=q.model_answer if q.answered else "",
        explanation=q.explanation if q.answered else "",
        mastery_before=q.mastery_before,
        mastery_after=q.mastery_after,
    );
}

impl concept_of_question(q: Question) -> Concept | None {
    found = [q ->:About:->];
    return found[0] if len(found) > 0 else None;
}

impl questions_of(quiz: Quiz) -> list[Question] {
    return sorted([quiz ->:Asks:->], key=lambda (q: Question) -> int { q.position });
}

impl quiz_view(quiz: Quiz) -> QuizView {
    qs = questions_of(quiz);
    answered = [q for q in qs if q.answered];
    score = sum([q.score for q in answered]) / len(answered) if answered else 0.0;
    return QuizView(
        id=jid(quiz),
        status=quiz.status,
        created=quiz.created,
        finished=quiz.finished,
        practice=quiz.practice,
        score=round(score, 3),
        answered=len(answered),
        questions=[question_view(q, concept_of_question(q)) for q in qs],
    );
}

impl quiz_of(course: Course, quiz_id: str) -> Quiz {
    for q in [course ->:HasQuiz:->] {
        if jid(q) == quiz_id {
            return q;
        }
    }
    raise RemoteRejected(detail="That quiz was not found.");
}

impl active_quiz(course: Course) -> Quiz | None {
    for q in [course ->:HasQuiz:->] {
        if q.status == "active" {
            return q;
        }
    }
    return None;
}

impl get_active_quiz(course_id: str) -> QuizView | None {
    q = active_quiz(my_course(course_id));
    return quiz_view(q) if q is not None else None;
}

impl quiz_overview(course_id: str) -> QuizOverview {
    c = my_course(course_id);
    t = now();
    concepts = [c ->:HasConcept:->];
    done = sorted(
        [q for q in [c ->:HasQuiz:->] if q.status == "done"],
        key=lambda (q: Quiz) -> float { -q.finished },
    );
    recent = [
        QuizSummary(
            id=jid(q), finished=q.finished, score=quiz_view(q).score, questions=len([q ->:Asks:->])
        )
        for q in done[:8]
    ];
    return QuizOverview(
        concept_count=len(concepts),
        due_count=len([k for k in concepts if k.due <= t]),
        recent=recent,
    );
}

impl start_quiz(course_id: str) -> QuizView {
    c = my_course(course_id);
    current = active_quiz(c);
    if current is not None {
        return quiz_view(current);
    }
    chosen = pick_concepts(c);
    if len(chosen) == 0 {
        raise RemoteRejected(detail="There are no concepts to quiz yet. Upload notes first.");
    }
    t = now();
    due_count = len([k for k in chosen if k.due <= t]);
    sources: list[QuizSource] = [];
    i = 0;
    for k in chosen {
        qkind = QuestionKind.SHORT_ANSWER if i % 5 in [2, 4] else QuestionKind.MULTIPLE_CHOICE;
        sources.append(
            QuizSource(
                concept_id=jid(k),
                name=k.name,
                definition=k.definition,
                difficulty=k.difficulty,
                excerpt=excerpt_for(k),
                kind=qkind,
            ),
        );
        i += 1;
    }
    try {
        draft = write_quiz(sources);
    } except ByError as e {
        raise RemoteRejected(
            detail="The AI could not write your quiz right now ("
                + ai_reason(e)
                + "). Please retry.",
        );
    }
    by_id: dict[str, Concept] = {};
    for k in chosen {
        by_id[jid(k)] = k;
    }
    quiz = Quiz(created=now(), status="active", practice=due_count == 0);
    position = 0;
    used: set[str] = set();
    for d in draft.questions {
        k: Concept | None = by_id.get(d.concept_id.strip(), None);
        if k is None or d.concept_id in used or d.prompt.strip() == "" {
            continue;
        }
        used.add(d.concept_id);
        kind = "short_answer";
        options: list[str] = [];
        correct = -1;
        if d.kind == QuestionKind.MULTIPLE_CHOICE
            and len(d.options) >= 2
            and 0 <= d.correct_option
            and d.correct_option < len(d.options)
        {
            kind = "multiple_choice";
            raw = [o.strip() for o in d.options][:6];
            right_text = raw[d.correct_option] if d.correct_option < len(raw) else raw[0];
            order = list(range(len(raw)));
            random.shuffle(order);
            options = [raw[j] for j in order];
            correct = options.index(right_text);
        }
        q = Question(
            position=position,
            kind=kind,
            prompt=d.prompt.strip(),
            options=options,
            correct_option=correct,
            model_answer=d.model_answer.strip(),
            explanation=d.explanation.strip(),
        );
        quiz +>:Asks:+> q;
        q +>:About:+> k;
        position += 1;
    }
    if position == 0 {
        raise RemoteRejected(
            detail="The AI returned a quiz with no usable questions. Please retry."
        );
    }
    c +>:HasQuiz:+> quiz;
    return quiz_view(quiz);
}

impl answer_question(course_id: str, quiz_id: str, position: int, answer: str) -> QuestionView {
    c = my_course(course_id);
    quiz = quiz_of(c, quiz_id);
    found = [q for q in questions_of(quiz) if q.position == position];
    if len(found) == 0 {
        raise RemoteRejected(detail="That question was not found.");
    }
    q = found[0];
    k = concept_of_question(q);
    if q.answered {
        return question_view(q, k);
    }
    given = answer.strip();
    if given == "" {
        raise RemoteRejected(detail="Write an answer first, or pick an option.");
    }
    if q.kind == "multiple_choice" {
        picked = -1;
        try {
            picked = int(given);
        } except ValueError {
            raise RemoteRejected(detail="Pick one of the options.");
        }
        q.user_answer = given;
        q.score = 1.0 if picked == q.correct_option else 0.0;
        q.feedback = ("Correct! " if q.score == 1.0 else "Not quite. ") + q.explanation;
    } else {
        excerpt = excerpt_for(k) if k is not None else "";
        try {
            g = grade_answer(q.prompt, q.model_answer, excerpt, given[:2000]);
        } except ByError as e {
            raise RemoteRejected(
                detail="The AI could not grade your answer right now ("
                    + ai_reason(e)
                    + "). Your answer was not lost: press Retry.",
            );
        }
        q.user_answer = given[:2000];
        q.score = round(max(0.0, min(1.0, g.score)), 2);
        parts: list[str] = [];
        if g.correct_points.strip() != "" {
            parts.append("✓ " + g.correct_points.strip());
        }
        if g.missing_points.strip() != "" {
            parts.append("✗ " + g.missing_points.strip());
        }
        parts.append(g.feedback.strip());
        q.feedback = "\n".join(parts);
    }
    q.answered = True;
    if k is not None {
        q.mastery_before = k.mastery;
        q.mastery_after = apply_review(k, q.score);
    }
    return question_view(q, k);
}

impl finish_quiz(course_id: str, quiz_id: str) -> QuizResult {
    c = my_course(course_id);
    quiz = quiz_of(c, quiz_id);
    if quiz.status != "done" {
        quiz.status = "done";
        quiz.finished = now();
    }
    view = quiz_view(quiz);
    answered = [q for q in view.questions if q.answered];
    correct = len([q for q in answered if q.score >= 0.6]);
    changes = [
        MasteryChange(
            concept_id=q.concept_id,
            name=q.concept,
            before=q.mastery_before,
            after=q.mastery_after,
            score=q.score,
        )
        for q in answered
    ];
    t = now();
    concepts = [c ->:HasConcept:->];
    ranked = sorted(
        concepts, key=lambda (k: Concept) -> float { max(k.due - t, 0.0) / DAY + k.mastery * 3.0 }
    );
    review = [
        ReviewItem(
            id=jid(k), name=k.name, mastery=round(k.mastery, 3), due=k.due, reviews=k.reviews
        )
        for k in ranked[:6]
    ];
    return QuizResult(
        quiz=view, correct=correct, total=len(answered), changes=changes, review_next=review
    );
}

impl abandon_quiz(course_id: str, quiz_id: str) -> bool {
    c = my_course(course_id);
    quiz = quiz_of(c, quiz_id);
    answered = len([q for q in questions_of(quiz) if q.answered]);
    if answered > 0 {
        quiz.status = "done";
        quiz.finished = now();
    } else {
        quiz.status = "abandoned";
    }
    return True;
}
