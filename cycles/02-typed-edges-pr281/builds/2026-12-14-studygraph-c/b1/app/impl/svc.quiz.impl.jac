impl find_quiz(quiz_id: str) -> tuple[Course, Quiz] {
    for c in [root ->:HasCourse:->] {
        for q in [c ->:HasQuiz:->] {
            if q.uid == quiz_id {
                return (c, q);
            }
        }
    }
    raise RemoteRejected(detail="That quiz was not found.");
}

impl question_view(s: StoredQuestion) -> QuizQuestion {
    answer = "";
    if s.answered {
        if s.kind == "mcq" and s.answer_index >= 0 and s.answer_index < len(s.options) {
            answer = s.options[s.answer_index];
        } else {
            answer = s.model_answer;
        }
    }
    return QuizQuestion(
        id=s.id,
        concept_id=s.concept_id,
        concept_name=s.concept_name,
        kind=s.kind,
        prompt=s.prompt,
        options=s.options,
        answered=s.answered,
        choice=s.choice,
        response=s.response,
        score=s.score,
        feedback=s.feedback,
        correct_points=s.correct_points,
        missing_points=s.missing_points,
        correct_answer=answer,
    );
}

impl quiz_view(q: Quiz) -> QuizView {
    return QuizView(
        id=q.uid,
        status=q.status,
        practice=q.practice,
        created=q.created,
        finished=q.finished,
        score=q.score,
        questions=[question_view(s) for s in q.questions],
    );
}

impl quiz_brief(q: Quiz) -> QuizBrief {
    return QuizBrief(
        id=q.uid,
        created=q.created,
        finished=q.finished,
        score=q.score,
        count=len(q.questions),
        practice=q.practice,
    );
}

impl pick_concepts(c: Course, most: int) -> tuple[list[Concept], bool] {
    t = now();
    concepts = course_concepts(c);
    rank = lambda (k: Concept) -> tuple[float, float, int] {
        (k.mastery, k.next_review, k.reviews)
    };
    due = sorted([k for k in concepts if k.next_review <= t], key=rank);
    if len(due) > 0 {
        return (due[:most], False);
    }
    return (sorted(concepts, key=rank)[:most], True);
}

impl notes_for(concepts: list[Concept], most: int) -> str {
    seen: list[str] = [];
    parts: list[str] = [];
    for k in concepts {
        for n in [k ->:FromNote:->] {
            if n.uid not in seen and n.text != "" {
                seen.append(n.uid);
                parts.append(f"# {n.title}\n{n.text}");
            }
        }
    }
    if len(parts) == 0 {
        return "";
    }
    share = max(1500, most // len(parts));
    return "\n\n".join([p[:share] for p in parts])[:most];
}

impl schedule(k: Concept, score: float) {
    q = max(0.0, min(1.0, score));
    if k.reviews == 0 {
        k.mastery = q * 0.7;
    } else {
        k.mastery = k.mastery * 0.5 + q * 0.5;
    }
    if q >= 0.8 {
        k.interval = 1.0 if k.interval < 1.0 else min(60.0, k.interval * 2.5);
    } elif q >= 0.5 {
        k.interval = 1.0 if k.interval < 1.0 else min(30.0, k.interval * 1.2);
    } else {
        k.interval = 0.0;
    }
    k.reviews += 1;
    k.last_score = q;
    if k.interval > 0.0 {
        k.next_review = now() + k.interval * 86400.0;
    } else {
        k.next_review = now() + 600.0;
    }
}

impl quiz_home(course_id: str) -> QuizHome {
    c = find_course(course_id);
    t = now();
    concepts = course_concepts(c);
    quizzes = sorted([c ->:HasQuiz:->], key=lambda (q: Quiz) -> float { -q.created });
    active: QuizView | None = None;
    for q in quizzes {
        if q.status == "active" and active is None {
            active = quiz_view(q);
        }
    }
    return QuizHome(
        due_count=len([k for k in concepts if k.next_review <= t]),
        concept_count=len(concepts),
        active=active,
        recent=[quiz_brief(q) for q in quizzes if q.status == "done"][:8],
    );
}

impl start_quiz(course_id: str) -> QuizStart {
    c = find_course(course_id);
    for q in [c ->:HasQuiz:->] {
        if q.status == "active" {
            return QuizStart(quiz=quiz_view(q));
        }
    }
    (chosen, practice) = pick_concepts(c, 10);
    if len(chosen) == 0 {
        return QuizStart(error="This course has no concepts yet. Upload notes first.");
    }
    listed = [f"{k.name}: {k.definition}" for k in chosen];
    try {
        made = write_quiz(listed, notes_for(chosen, 24000));
    } except ByError as e {
        return QuizStart(error="The AI could not write your quiz right now. " + ai_reason(e));
    }
    by_key: dict[str, Concept] = {};
    for k in chosen {
        by_key[concept_key(k.name)] = k;
    }
    stored: list[StoredQuestion] = [];
    used: list[str] = [];
    for (gi, g) in enumerate(made.questions) {
        k: Concept | None = by_key.get(concept_key(g.concept));
        if k is None {
            k = by_key.get(concept_key(g.concept.split(":")[0]));
        }
        if (k is None or k.uid in used) and gi < len(chosen) and chosen[gi].uid not in used {
            k = chosen[gi];
        }
        if k is None or k.uid in used or g.prompt.strip() == "" {
            continue;
        }
        used.append(k.uid);
        is_mcq = g.kind == QuestionKind.MULTIPLE_CHOICE
            and len(g.options) >= 3
            and g.correct_option >= 0
            and g.correct_option < len(g.options);
        if is_mcq {
            right = g.options[g.correct_option];
            options = list(g.options[:5]);
            if right not in options {
                options = options[:-1] + [right];
            }
            random.shuffle(options);
            stored.append(
                StoredQuestion(
                    id=new_id(),
                    concept_id=k.uid,
                    concept_name=k.name,
                    kind="mcq",
                    prompt=g.prompt.strip(),
                    options=options,
                    answer_index=options.index(right),
                    model_answer=g.model_answer,
                    explanation=g.explanation,
                ),
            );
        } else {
            stored.append(
                StoredQuestion(
                    id=new_id(),
                    concept_id=k.uid,
                    concept_name=k.name,
                    kind="short",
                    prompt=g.prompt.strip(),
                    model_answer=g.model_answer,
                    explanation=g.explanation,
                ),
            );
        }
    }
    if len(stored) == 0 {
        return QuizStart(error="The AI's quiz could not be used. Please try again.");
    }
    q = Quiz(uid=new_id(), created=now(), practice=practice, questions=stored);
    c +>:HasQuiz:+> q;
    return QuizStart(quiz=quiz_view(q));
}

impl answer_question(
    quiz_id: str, question_id: str, choice: int = -1, response: str = ""
) -> QuizQuestion {
    (c, q) = find_quiz(quiz_id);
    if q.status != "active" {
        raise RemoteRejected(detail="This quiz is already finished.");
    }
    target: StoredQuestion | None = None;
    for s in q.questions {
        if s.id == question_id {
            target = s;
        }
    }
    if target is None {
        raise RemoteRejected(detail="That question was not found.");
    }
    if target.answered {
        return question_view(target);
    }
    if target.kind == "mcq" {
        if choice < 0 or choice >= len(target.options) {
            raise RemoteRejected(detail="Pick one of the options.");
        }
        target.choice = choice;
        target.score = 1.0 if choice == target.answer_index else 0.0;
        right = target.options[target.answer_index];
        target.feedback = (
            "Correct! " if target.score == 1.0 else f"Not quite. The answer is “{right}”. "
        )
            + target.explanation;
    } else {
        text = response.strip()[:3000];
        concept: Concept | None = None;
        for k in course_concepts(c) {
            if k.uid == target.concept_id {
                concept = k;
            }
        }
        notes = notes_for([concept], 8000) if concept is not None else "";
        try {
            g = grade_answer(target.prompt, target.model_answer, notes, text or "(no answer)");
        } except ByError as e {
            view = question_view(target);
            view.error = "The AI could not grade your answer right now. " + ai_reason(e);
            return view;
        }
        target.response = text;
        target.score = round(max(0.0, min(1.0, g.score)), 2);
        target.feedback = g.feedback;
        target.correct_points = g.correct_points[:6];
        target.missing_points = g.missing_points[:6];
    }
    target.answered = True;
    target.answered_at = now();
    for k in course_concepts(c) {
        if k.uid == target.concept_id {
            schedule(k, target.score);
        }
    }
    q.questions = list(q.questions);
    return question_view(target);
}

impl summarize(c: Course, q: Quiz) -> QuizSummary {
    by_id: dict[str, Concept] = {};
    for k in course_concepts(c) {
        by_id[k.uid] = k;
    }
    results: list[ConceptResult] = [];
    for s in q.questions {
        if s.answered and s.concept_id in by_id {
            k = by_id[s.concept_id];
            results.append(
                ConceptResult(
                    concept_id=k.uid,
                    name=k.name,
                    score=s.score,
                    mastery=k.mastery,
                    reviews=k.reviews,
                    next_review=k.next_review,
                ),
            );
        }
    }
    weak = sorted(
        [k for k in by_id.values()],
        key=lambda (k: Concept) -> tuple[float, float] { (k.next_review, k.mastery) },
    );
    missed = [
        by_id[s.concept_id]
        for s in q.questions
        if s.answered and s.score < 0.6 and s.concept_id in by_id
    ];
    review: list[Concept] = list(missed);
    for k in weak {
        if len(review) >= 6 {
            break;
        }
        if k not in review and k.mastery < 0.75 {
            review.append(k);
        }
    }
    return QuizSummary(
        quiz=quiz_view(q), results=results, review_next=[concept_info(k) for k in review[:6]]
    );
}

impl finish_quiz(quiz_id: str) -> QuizSummary {
    (c, q) = find_quiz(quiz_id);
    if q.status == "active" {
        answered = [s for s in q.questions if s.answered];
        q.score = sum([s.score for s in answered]) / len(answered) if len(answered) > 0 else 0.0;
        q.status = "done";
        q.finished = now();
    }
    return summarize(c, q);
}

impl quiz_summary(quiz_id: str) -> QuizSummary {
    (c, q) = find_quiz(quiz_id);
    return summarize(c, q);
}

impl abandon_quiz(quiz_id: str) -> Outcome {
    (c, q) = find_quiz(quiz_id);
    if q.status == "active" {
        if len([s for s in q.questions if s.answered]) > 0 {
            answered = [s for s in q.questions if s.answered];
            q.score = sum([s.score for s in answered]) / len(answered);
            q.status = "done";
            q.finished = now();
        } else {
            del q;
        }
    }
    return Outcome(ok=True);
}
