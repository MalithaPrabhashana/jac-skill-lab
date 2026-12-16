impl pick_concepts(course: Course) -> list[Concept] {
    every = [course ->:HasConcept:->];
    t = now();
    due = sorted(
        [k for k in every if k.due <= t], key=lambda (k: Concept) -> float { weakness_key(k) }
    );
    chosen = due[:QUIZ_SIZE];
    if len(chosen) < QUIZ_SIZE {
        rest = sorted([k for k in every if k.due > t], key=lambda (k: Concept) -> float { k.due });
        chosen = chosen + rest[:QUIZ_SIZE - len(chosen)];
    }
    return chosen;
}

impl note_excerpts(k: Concept, wide: int) -> list[str] {
    out: list[str] = [];
    for n in [k ->:FromNote:->][:3] {
        low = n.text.lower();
        at = low.find(k.name.lower());
        if at < 0 {
            out.append(n.text[:wide]);
        } else {
            start = max(0, at - wide // 3);
            out.append(n.text[start:start + wide]);
        }
    }
    return out;
}

impl schedule(k: Concept, score: float) {
    t = now();
    k.reviews += 1;
    if k.reviews == 1 {
        k.mastery = score;
    } else {
        k.mastery = round(0.6 * k.mastery + 0.4 * score, 3);
    }
    k.last_score = score;
    if score >= 0.8 {
        k.interval_days = 1.0 if k.interval_days < 1.0 else min(k.interval_days * 2.5, 90.0);
        k.due = t + k.interval_days * DAY;
    } elif score >= 0.6 {
        k.interval_days = 1.0 if k.interval_days < 1.0 else min(k.interval_days * 1.5, 60.0);
        k.due = t + k.interval_days * DAY;
    } elif score >= 0.3 {
        k.interval_days = 0.5;
        k.due = t + 0.5 * DAY;
    } else {
        k.interval_days = 0.0;
        k.due = t + 600.0;
    }
}

impl result_of(index: int, item: QuizItem) -> AnswerResult {
    correct_answer = item.model_answer;
    if item.kind == "mcq" and 0 <= item.answer_index < len(item.options) {
        correct_answer = item.options[item.answer_index];
    }
    return AnswerResult(
        index=index,
        correct=item.score >= 0.6,
        score=item.score,
        your_answer=item.your_answer,
        correct_answer=correct_answer,
        explanation=item.explanation,
        right=item.right,
        missing=item.missing,
        feedback=item.feedback,
        mastery=item.mastery,
        next_review=item.next_review,
    );
}

impl quiz_view(q: Quiz) -> QuizView {
    shown: list[QuestionView] = [];
    for (i, item) in enumerate(q.items) {
        shown.append(
            QuestionView(
                index=i,
                concept_id=item.concept_id,
                concept_name=item.concept_name,
                kind=item.kind,
                prompt=item.prompt,
                options=item.options,
                result=result_of(i, item) if item.answered else None,
            ),
        );
    }
    return QuizView(
        id=jid(q),
        created=q.created,
        finished=q.finished > 0.0,
        due_count=q.due_count,
        questions=shown,
    );
}

impl course_quiz(course: Course, quiz_id: str) -> Quiz {
    for q in [course ->:HasQuiz:->] {
        if jid(q) == quiz_id {
            return q;
        }
    }
    raise RemoteRejected(detail="That quiz was not found.");
}

impl quiz_summary(q: Quiz) -> QuizSummary {
    answered = [i for i in q.items if i.answered];
    score = sum([i.score for i in answered]) / len(answered) if answered else 0.0;
    return QuizSummary(
        id=jid(q), created=q.created, finished=q.finished, score=score, total=len(answered)
    );
}

impl quiz_home(course_id: str) -> QuizHome {
    c = my_course(course_id);
    every = [c ->:HasConcept:->];
    t = now();
    active: QuizView | None = None;
    done: list[Quiz] = [];
    for q in [c ->:HasQuiz:->] {
        if q.finished == 0.0 {
            active = quiz_view(q);
        } else {
            done.append(q);
        }
    }
    done = sorted(done, key=lambda (q: Quiz) -> float { -q.finished });
    return QuizHome(
        concepts=len(every),
        due=len([k for k in every if k.due <= t]),
        active=active,
        recent=[quiz_summary(q) for q in done[:8]],
    );
}

impl start_quiz(course_id: str) -> QuizView {
    c = my_course(course_id);
    chosen = pick_concepts(c);
    if len(chosen) == 0 {
        raise RemoteRejected(
            detail="This course has no concepts yet. Upload notes first, then start a quiz."
        );
    }
    t = now();
    due_count = len([k for k in chosen if k.due <= t]);
    materials = [
        QuizMaterial(concept=k.name, definition=k.definition, excerpts=note_excerpts(k, 700))
        for k in chosen
    ];
    shorts = max(1, round(len(chosen) * 0.4));
    try {
        written = write_quiz(materials, shorts);
    } except ByError as err {
        raise RemoteRejected(
            detail="The AI could not write your quiz right now. Please try again in a moment."
        );
    }
    by_name: dict[str, Concept] = {k.name.lower(): k for k in chosen};
    items: list[QuizItem] = [];
    used: list[str] = [];
    for wq in written.questions {
        k = by_name.get(wq.concept.strip().lower(), None);
        if k is None or jid(k) in used or wq.question.strip() == "" {
            continue;
        }
        used.append(jid(k));
        is_mcq = wq.kind == QuestionKind.MULTIPLE_CHOICE
            and len(wq.options) >= 2
            and 0 <= wq.correct_option < len(wq.options);
        items.append(
            QuizItem(
                concept_id=jid(k),
                concept_name=k.name,
                kind="mcq" if is_mcq else "short",
                prompt=wq.question.strip(),
                options=[o.strip() for o in wq.options] if is_mcq else [],
                answer_index=wq.correct_option if is_mcq else -1,
                model_answer=wq.model_answer.strip(),
                explanation=wq.explanation.strip(),
                excerpts=note_excerpts(k, 900),
            ),
        );
    }
    if len(items) == 0 {
        raise RemoteRejected(detail="The AI wrote an unusable quiz. Please try again.");
    }
    for old in [c ->:HasQuiz:->] {
        if old.finished == 0.0 {
            del old;
        }
    }
    q = c +>:HasQuiz:+> Quiz(created=t, due_count=due_count, items=items);
    return quiz_view(q);
}

impl answer_question(
    course_id: str, quiz_id: str, index: int, choice: int, text: str
) -> AnswerResult {
    c = my_course(course_id);
    q = course_quiz(c, quiz_id);
    if index < 0 or index >= len(q.items) {
        raise RemoteRejected(detail="That question does not exist.");
    }
    item = q.items[index];
    if item.answered {
        return result_of(index, item);
    }
    if item.kind == "mcq" {
        if choice < 0 or choice >= len(item.options) {
            raise RemoteRejected(detail="Pick one of the options.");
        }
        item.your_answer = item.options[choice];
        item.score = 1.0 if choice == item.answer_index else 0.0;
        item.feedback = "Correct!" if item.score == 1.0 else "Not quite.";
    } else {
        answer = text.strip()[:2000];
        if answer == "" {
            raise RemoteRejected(detail="Write an answer first, or skip the question.");
        }
        try {
            g = grade_answer(item.prompt, item.model_answer, item.excerpts, answer);
        } except ByError as err {
            raise RemoteRejected(
                detail="The AI could not grade your answer right now. Your answer was not lost: "
                    "press Retry.",
            );
        }
        item.your_answer = answer;
        item.score = round(min(max(g.score, 0.0), 1.0), 2);
        item.right = g.right;
        item.missing = g.missing;
        item.feedback = g.feedback;
    }
    item.answered = True;
    for k in [c ->:HasConcept:->] {
        if jid(k) == item.concept_id {
            schedule(k, item.score);
            item.mastery = k.mastery;
            item.next_review = k.due;
        }
    }
    items = list(q.items);
    items[index] = item;
    q.items = items;
    mark_studied();
    return result_of(index, item);
}

impl skip_question(course_id: str, quiz_id: str, index: int) -> AnswerResult {
    c = my_course(course_id);
    q = course_quiz(c, quiz_id);
    if index < 0 or index >= len(q.items) {
        raise RemoteRejected(detail="That question does not exist.");
    }
    item = q.items[index];
    if not item.answered {
        item.answered = True;
        item.your_answer = "";
        item.score = 0.0;
        item.feedback = "Skipped. Review this concept and it will come back soon.";
        for k in [c ->:HasConcept:->] {
            if jid(k) == item.concept_id {
                schedule(k, 0.0);
                item.mastery = k.mastery;
                item.next_review = k.due;
            }
        }
        items = list(q.items);
        items[index] = item;
        q.items = items;
    }
    return result_of(index, item);
}

impl finish_quiz(course_id: str, quiz_id: str) -> QuizResult {
    c = my_course(course_id);
    q = course_quiz(c, quiz_id);
    if q.finished == 0.0 {
        q.finished = now();
        mark_studied();
    }
    view = quiz_view(q);
    answered = [i for i in q.items if i.answered];
    score = sum([i.score for i in answered]) / len(answered) if answered else 0.0;
    every = [c ->:HasConcept:->];
    weakest = sorted(every, key=lambda (k: Concept) -> float { weakness_key(k) })[:6];
    return QuizResult(
        id=jid(q),
        score=score,
        correct=len([i for i in answered if i.score >= 0.6]),
        total=len(answered),
        questions=view.questions,
        review_next=[concept_view(k) for k in weakest],
    );
}

impl weakness_key(k: Concept) -> float {
    return k.mastery * 10.0 + (0.0 if k.reviews > 0 else 0.5) + k.due / 1e11;
}
