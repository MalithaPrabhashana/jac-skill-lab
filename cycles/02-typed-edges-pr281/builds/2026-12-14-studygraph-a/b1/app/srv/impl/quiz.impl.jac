impl course_quizzes(c: Course) -> list[Quiz] {
    return [c --> [?:Quiz]];
}

impl find_quiz(c: Course, quiz_id: str) -> Quiz {
    for q in course_quizzes(c) {
        if q.id == quiz_id {
            return q;
        }
    }
    raise RemoteRejected(detail="That quiz was not found.");
}

impl review_item(k: Concept) -> ReviewItem {
    return ReviewItem(
        concept_id=k.id,
        name=k.name,
        mastery=k.mastery,
        next_review=k.next_review,
        last_score=k.last_score,
    );
}

impl due_concepts(c: Course) -> list[Concept] {
    now = now_iso();
    due = [k for k in course_concepts(c) if is_due(k, now)];
    return sorted(
        due, key=lambda (k: Concept) -> float { k.mastery + (0.0 if k.reviews > 0 else -0.001) }
    );
}

impl excerpt_for(k: Concept) -> str {
    words = [w for w in re.findall(r"[a-z0-9]+", k.name.lower()) if len(w) > 3];
    picked: list[str] = [];
    total = 0;
    for n in [k <-:Mentions:<-] {
        for para in re.split(r"\n\s*\n|\n(?=[#\-*])", n.text) {
            low = para.lower();
            hit = k.name.lower() in low;
            if not hit and len(words) > 0 {
                hit = all([w in low for w in words]);
            }
            if hit and total < 1400 {
                clean = " ".join(para.split());
                picked.append(clean[:600]);
                total += len(clean[:600]);
            }
        }
    }
    if len(picked) == 0 {
        for n in [k <-:Mentions:<-] {
            picked.append(" ".join(n.text.split())[:500]);
            break;
        }
    }
    return "\n".join(picked);
}

impl question_view(i: int, it: QuizItem) -> QuizQuestion {
    return QuizQuestion(
        index=i, kind=it.kind, concept=it.concept, question=it.question, choices=it.choices
    );
}

impl right_answer(it: QuizItem) -> str {
    if it.kind == "mcq" and it.answer_index >= 0 and it.answer_index < len(it.choices) {
        return it.choices[it.answer_index];
    }
    return it.ideal_answer;
}

impl answer_view(i: int, it: QuizItem) -> AnswerResult {
    return AnswerResult(
        index=i,
        concept=it.concept,
        kind=it.kind,
        question=it.question,
        response=it.response,
        score=it.score,
        feedback=it.feedback,
        right_answer=right_answer(it),
        correct_points=it.correct_points,
        missing_points=it.missing_points,
        mastery_before=it.mastery_before,
        mastery_after=it.mastery_after,
    );
}

impl quiz_state(q: Quiz) -> QuizState {
    return QuizState(
        id=q.id,
        created=q.created,
        practice=q.practice,
        questions=[question_view(i, it) for (i, it) in enumerate(q.items)],
        answers=[answer_view(i, it) for (i, it) in enumerate(q.items) if it.answered],
        finished=q.finished,
    );
}

impl schedule(k: Concept, score: float) {
    k.reviews += 1;
    if k.reviews == 1 {
        k.mastery = round(0.4 * score, 3);
    } else {
        k.mastery = round(0.6 * k.mastery + 0.4 * score, 3);
    }
    if score < 0.6 {
        k.interval_days = 1.0;
    } elif k.interval_days < 1.0 {
        k.interval_days = 2.0 if score >= 0.85 else 1.0;
    } else {
        k.interval_days = min(60.0, round(k.interval_days * (1.4 + score), 1));
    }
    k.last_score = score;
    later = datetime.now(timezone.utc) + timedelta(days=k.interval_days);
    k.next_review = later.isoformat();
}

impl quiz_overview(course_id: str) -> QuizOverview {
    c = my_course(course_id);
    quizzes = sorted(course_quizzes(c), key=lambda (q: Quiz) -> str { q.created }, reverse=True);
    active = "";
    for q in quizzes {
        if not q.finished and active == "" {
            active = q.id;
        }
    }
    due = due_concepts(c);
    return QuizOverview(
        concept_count=len(course_concepts(c)),
        due_count=len(due),
        active=active,
        history=[
            QuizHistoryItem(
                id=q.id, created=q.created, score=q.score, total=len(q.items), finished=q.finished
            )
            for q in quizzes[:20]
        ],
        due=[review_item(k) for k in due[:QUIZ_SIZE]],
    );
}

impl start_quiz(course_id: str, practice: bool = False) -> QuizState {
    c = my_course(course_id);
    concepts = course_concepts(c);
    if len(concepts) == 0 {
        raise RemoteRejected(detail="Upload notes first: a quiz needs concepts to ask about.");
    }
    picked = due_concepts(c)[:QUIZ_SIZE];
    if len(picked) == 0 {
        if not practice {
            raise RemoteRejected(detail="Nothing is due for review right now.");
        }
        picked = sorted(concepts, key=lambda (k: Concept) -> str { k.next_review })[:QUIZ_SIZE];
        picked = sorted(picked, key=lambda (k: Concept) -> float { k.mastery });
    }
    for q in course_quizzes(c) {
        if not q.finished {
            q.finished = True;
            q.finished_at = now_iso();
        }
    }
    asked = [
        QuizConcept(name=k.name, definition=k.definition, notes=excerpt_for(k))
        for k in picked
    ];
    mc = (len(picked) + 1) // 2;
    try {
        drafts = write_quiz(asked, mc, len(picked) - mc);
    } except ByError as failure {
        raise RemoteRejected(
            detail="The AI could not write your quiz just now. Try again in a moment."
        );
    }
    by_name: dict[str, Concept] = {k.name.lower(): k for k in picked};
    items: list[QuizItem] = [];
    used: list[str] = [];
    for d in drafts {
        k: Concept | None = by_name.get(d.concept.lower(), None);
        if k is None {
            for cand in picked {
                if cand.id not in used
                    and (
                        cand.name.lower() in d.concept.lower()
                        or d.concept.lower() in cand.name.lower()
                    )
                {
                    k = cand;
                    break;
                }
            }
        }
        if k is None or d.question.strip() == "" {
            continue;
        }
        kc: Concept = k;
        if kc.id in used {
            continue;
        }
        mcq = d.kind == QuestionKind.MULTIPLE_CHOICE
            and len(d.choices) >= 2
            and d.correct_choice >= 0
            and d.correct_choice < len(d.choices);
        items.append(
            QuizItem(
                concept_id=kc.id,
                concept=kc.name,
                kind="mcq" if mcq else "short",
                question=d.question.strip(),
                choices=d.choices if mcq else [],
                answer_index=d.correct_choice if mcq else -1,
                ideal_answer=d.ideal_answer.strip(),
            ),
        );
        used.append(kc.id);
    }
    if len(items) == 0 {
        raise RemoteRejected(detail="The AI could not write usable questions. Try again.");
    }
    q = Quiz(id=new_id(), created=now_iso(), items=items, practice=practice);
    c ++> q;
    return quiz_state(q);
}

impl get_quiz(course_id: str, quiz_id: str) -> QuizState {
    return quiz_state(find_quiz(my_course(course_id), quiz_id));
}

impl answer_question(course_id: str, quiz_id: str, index: int, response: str) -> AnswerResult {
    c = my_course(course_id);
    q = find_quiz(c, quiz_id);
    if index < 0 or index >= len(q.items) {
        raise RemoteRejected(detail="That question is not in this quiz.");
    }
    it = q.items[index];
    if it.answered {
        return answer_view(index, it);
    }
    concept: Concept | None = None;
    for k in course_concepts(c) {
        if k.id == it.concept_id {
            concept = k;
        }
    }
    score = 0.0;
    feedback = "";
    good: list[str] = [];
    missing: list[str] = [];
    if it.kind == "mcq" {
        chosen = int(response) if response.strip().isdigit() else -1;
        score = 1.0 if chosen == it.answer_index else 0.0;
        picked_text = it.choices[chosen]
            if chosen >= 0 and chosen < len(it.choices)
            else "no answer";
        response = picked_text;
        if score == 1.0 {
            feedback = "Correct! " + it.ideal_answer;
        } else {
            feedback = f"Not quite. The answer is “{right_answer(it)}”. " + it.ideal_answer;
        }
    } elif response.strip() == "" {
        score = 0.0;
        feedback = "No answer was given. " + it.ideal_answer;
        missing = ["An answer"];
    } else {
        notes = excerpt_for(concept) if concept is not None else "";
        try {
            g = grade_answer(it.question, it.ideal_answer, notes, response.strip()[:2000]);
        } except ByError as failure {
            raise RemoteRejected(
                detail="The AI could not grade your answer just now. Your answer is kept: try "
                    "again.",
            );
        }
        score = max(0.0, min(1.0, g.score));
        feedback = g.explanation;
        good = g.correct_points;
        missing = g.missing_points;
    }
    it.answered = True;
    it.response = response;
    it.score = round(score, 2);
    it.feedback = feedback;
    it.correct_points = good;
    it.missing_points = missing;
    if concept is not None {
        kc: Concept = concept;
        it.mastery_before = kc.mastery;
        schedule(kc, score);
        it.mastery_after = kc.mastery;
    }
    q.items = list(q.items);
    if all([x.answered for x in q.items]) {
        close_quiz(c, q);
    }
    return answer_view(index, it);
}

impl close_quiz(c: Course, q: Quiz) {
    answered = [x for x in q.items if x.answered];
    total = 0.0;
    for x in answered {
        total += x.score;
    }
    q.score = round(total / len(answered), 3) if len(answered) > 0 else 0.0;
    if not q.finished {
        q.finished = True;
        q.finished_at = now_iso();
        if len(answered) > 0 {
            log_activity(c, "quiz", f"{len(answered)} questions", q.score);
        }
    }
}

impl finish_quiz(course_id: str, quiz_id: str) -> QuizSummary {
    c = my_course(course_id);
    q = find_quiz(c, quiz_id);
    if not q.finished {
        close_quiz(c, q);
    }
    asked = [x.concept_id for x in q.items if x.answered];
    concepts = {k.id: k for k in course_concepts(c)};
    review: list[ReviewItem] = [];
    weak = sorted(
        [x for x in q.items if x.answered and x.score < 0.75],
        key=lambda (x: QuizItem) -> float { x.score },
    );
    for x in weak {
        if x.concept_id in concepts {
            review.append(review_item(concepts[x.concept_id]));
        }
    }
    for k in due_concepts(c) {
        if len(review) >= 8 {
            break;
        }
        if k.id not in asked {
            review.append(review_item(k));
        }
    }
    if len(review) == 0 {
        upcoming = sorted(
            [k for k in course_concepts(c) if k.next_review != ""],
            key=lambda (k: Concept) -> str { k.next_review },
        );
        review = [review_item(k) for k in upcoming[:5]];
    }
    answers = [answer_view(i, it) for (i, it) in enumerate(q.items) if it.answered];
    return QuizSummary(
        id=q.id, score=q.score, total=len(answers), answers=answers, review_next=review
    );
}
