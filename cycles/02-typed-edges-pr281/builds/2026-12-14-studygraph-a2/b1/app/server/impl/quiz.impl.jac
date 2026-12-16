impl excerpt_for(c: Course, x: Concept, most: int = 1400) -> str {
    words = [w for w in re.split(r"[^a-z0-9]+", x.name.lower()) if len(w) > 2];
    texts: list[str] = [];
    for n in notes_of(c) {
        if jid(n) in x.sources and n.text != "" {
            texts.append(n.text);
        }
    }
    picked: list[str] = [];
    total = 0;
    for t in texts {
        for para in re.split(r"\n\s*\n", t) {
            low = para.lower();
            hit = x.name.lower() in low or (len(words) > 0 and all([w in low for w in words]));
            if hit and total < most {
                picked.append(para.strip()[:700]);
                total += min(len(para), 700);
            }
        }
    }
    if len(picked) == 0 and len(texts) > 0 {
        picked.append(texts[0][:most]);
    }
    return "\n\n".join(picked)[:most];
}

impl view_of(q: Quiz) -> QuizView {
    out: list[QuestionView] = [];
    for (i, it) in enumerate(q.items) {
        correct = "";
        if it.answered {
            if it.kind == "mcq" and 0 <= it.correct_choice and it.correct_choice < len(it.choices) {
                correct = it.choices[it.correct_choice];
            } else {
                correct = it.model_answer;
            }
        }
        out.append(
            QuestionView(
                index=i,
                concept_id=it.concept_id,
                concept=it.concept,
                kind=it.kind,
                prompt=it.prompt,
                choices=list(it.choices),
                answered=it.answered,
                answer=it.answer,
                score=it.score,
                feedback=it.feedback,
                correct=correct,
            ),
        );
    }
    return QuizView(
        id=jid(q), created=q.created, questions=out, finished=q.finished, extra=q.extra
    );
}

impl review_item(x: Concept, score: float = 0.0) -> ReviewItem {
    return ReviewItem(
        concept_id=jid(x),
        name=x.name,
        mastery=x.mastery,
        reviews=x.reviews,
        next_review=x.next_review,
        score=score,
    );
}

impl review_next(c: Course, most: int = 6) -> list[ReviewItem] {
    found = concepts_of(c);
    ranked = sorted(
        found,
        key=lambda (x: Concept) -> float {
            x.mastery * 10.0 + max(x.next_review - now(), 0.0) / 86400.0
        },
    );
    return [review_item(x) for x in ranked[:most]];
}

impl results_of(c: Course, q: Quiz) -> QuizResults {
    by_id: dict[str, Concept] = {};
    for x in concepts_of(c) {
        by_id[jid(x)] = x;
    }
    items: list[ReviewItem] = [];
    scores: list[float] = [];
    for it in q.items {
        if it.answered {
            scores.append(it.score);
        }
        x = by_id.get(it.concept_id, None);
        if x is not None {
            items.append(review_item(x, it.score));
        } else {
            items.append(ReviewItem(concept_id=it.concept_id, name=it.concept, score=it.score));
        }
    }
    avg = round(sum(scores) / len(scores), 3) if len(scores) > 0 else 0.0;
    return QuizResults(
        quiz_id=jid(q),
        created=q.created,
        score=avg,
        answered=len(scores),
        total=len(q.items),
        items=items,
        review_next=review_next(c),
    );
}

impl owned_quiz(c: Course, id: str) -> Quiz {
    for q in quizzes_of(c) {
        if jid(q) == id {
            return q;
        }
    }
    raise RemoteRejected(detail="That quiz does not exist in this course.");
}

impl active_quiz(c: Course) -> Quiz | None {
    for q in quizzes_of(c) {
        if not q.finished {
            return q;
        }
    }
    return None;
}

impl quiz_overview(course_id: str) -> QuizOverview {
    c = owned_course(course_id);
    found = concepts_of(c);
    t = now();
    done = [q for q in quizzes_of(c) if q.finished];
    act = active_quiz(c);
    return QuizOverview(
        due=len([x for x in found if x.next_review <= t]),
        total=len(found),
        taken=len(done),
        active=view_of(act) if act is not None else None,
        last=results_of(c, done[-1]) if len(done) > 0 else None,
    );
}

impl start_quiz(course_id: str) -> QuizStart {
    c = owned_course(course_id);
    act = active_quiz(c);
    if act is not None {
        return QuizStart(quiz=view_of(act));
    }
    found = concepts_of(c);
    if len(found) == 0 {
        return QuizStart(error="This course has no concepts yet. Upload and process notes first.");
    }
    t = now();
    due = sorted(
        [x for x in found if x.next_review <= t],
        key=lambda (x: Concept) -> float { x.mastery + (0.0 if x.reviews > 0 else -0.01) },
    );
    picked = due[:QUIZ_SIZE];
    extra = 0;
    if len(picked) < QUIZ_SIZE {
        rest = sorted(
            [x for x in found if x.next_review > t],
            key=lambda (x: Concept) -> float { x.mastery * 10.0 + (x.next_review - t) / 86400.0 },
        );
        top_up = rest[:QUIZ_SIZE - len(picked)];
        extra = len(top_up);
        picked = picked + top_up;
    }
    seeds: list[Seed] = [];
    excerpts: list[str] = [];
    for (i, x) in enumerate(picked) {
        ex = excerpt_for(c, x);
        excerpts.append(ex);
        kind = QKind.SHORT_ANSWER if i % 2 == 1 else QKind.MULTIPLE_CHOICE;
        seeds.append(Seed(concept=x.name, definition=x.definition, excerpt=ex, kind=kind));
    }
    try {
        written = write_questions(seeds);
    } except ByError as e {
        return QuizStart(error=ai_failure(e, "write your quiz"));
    }
    by_name: dict[str, Written] = {};
    for w in written.questions {
        by_name[name_key(w.concept)] = w;
    }
    items: list[QuizItem] = [];
    for (i, x) in enumerate(picked) {
        w: Written | None = by_name.get(x.key, None);
        if w is None and i < len(written.questions) {
            w = written.questions[i];
        }
        if w is None or w.prompt.strip() == "" {
            continue;
        }
        mcq = seeds[i].kind == QKind.MULTIPLE_CHOICE
            and len(w.choices) >= 3
            and 0 <= w.correct_choice
            and w.correct_choice < len(w.choices);
        choices: list[str] = [];
        right = 0;
        if mcq {
            order = list(range(len(w.choices)));
            random.shuffle(order);
            choices = [w.choices[k] for k in order];
            right = order.index(w.correct_choice);
        }
        items.append(
            QuizItem(
                concept_id=jid(x),
                concept=x.name,
                kind="mcq" if mcq else "short",
                prompt=w.prompt.strip(),
                choices=choices,
                correct_choice=right,
                model_answer=w.model_answer.strip(),
                explanation=w.explanation.strip(),
                source=excerpts[i],
            ),
        );
    }
    if len(items) == 0 {
        return QuizStart(error="The AI did not write any usable questions. Please try again.");
    }
    made = Quiz(created=now(), items=items, extra=extra);
    c ++> made;
    return QuizStart(quiz=view_of(made));
}

impl answer_question(course_id: str, quiz_id: str, index: int, answer: str) -> AnswerResult {
    c = owned_course(course_id);
    q = owned_quiz(c, quiz_id);
    if q.finished {
        return AnswerResult(error="This quiz is already finished.");
    }
    if index < 0 or index >= len(q.items) {
        return AnswerResult(error="That question is not in this quiz.");
    }
    it = q.items[index];
    if it.answered {
        return AnswerResult(question=view_of(q).questions[index]);
    }
    given = answer.strip()[:4000];
    score = 0.0;
    feedback = "";
    if it.kind == "mcq" {
        picked = -1;
        try {
            picked = int(given);
        } except ValueError {
            picked = -1;
        }
        if picked == it.correct_choice {
            score = 1.0;
            feedback = it.explanation;
        } else {
            feedback = it.explanation;
        }
        if 0 <= picked and picked < len(it.choices) {
            given = it.choices[picked];
        } else {
            given = "";
        }
    } elif given == "" {
        feedback = "No answer was given. " + it.explanation;
    } else {
        try {
            marked = grade_answer(it.prompt, it.model_answer, it.source, given);
        } except ByError as e {
            return AnswerResult(error=ai_failure(e, "grade your answer"));
        }
        score = round(min(max(marked.score, 0.0), 1.0), 2);
        feedback = marked.feedback.strip();
    }
    for x in concepts_of(c) {
        if jid(x) == it.concept_id {
            apply_review(x, score);
        }
    }
    updated = QuizItem(
        concept_id=it.concept_id,
        concept=it.concept,
        kind=it.kind,
        prompt=it.prompt,
        choices=it.choices,
        correct_choice=it.correct_choice,
        model_answer=it.model_answer,
        explanation=it.explanation,
        source=it.source,
        answered=True,
        answer=given,
        score=score,
        feedback=feedback,
        answered_at=now(),
    );
    items = list(q.items);
    items[index] = updated;
    q.items = items;
    return AnswerResult(question=view_of(q).questions[index]);
}

impl finish_quiz(course_id: str, quiz_id: str) -> QuizResults {
    c = owned_course(course_id);
    q = owned_quiz(c, quiz_id);
    if not q.finished {
        q.finished = True;
        q.finished_at = now();
    }
    return results_of(c, q);
}

impl abandon_quiz(course_id: str, quiz_id: str) -> bool {
    c = owned_course(course_id);
    q = owned_quiz(c, quiz_id);
    if len([it for it in q.items if it.answered]) == 0 {
        remove(q);
    } else {
        q.finished = True;
        q.finished_at = now();
    }
    return True;
}
