impl my_quiz(c: Course, id: str) -> QuizSession {
    for q in [c --> [?:QuizSession]] {
        if jid(q) == id {
            return q;
        }
    }
    raise RemoteRejected(detail="That quiz was not found.");
}

impl pick_concepts(c: Course, most: int) -> list[Concept] {
    concepts = course_concepts(c);
    due = [k for k in concepts if is_due(k)];
    jitter: dict[str, float] = {};
    for k in due {
        jitter[k.key] = random.random() * 0.0005;
    }
    due = sorted(
        due,
        key=lambda (k: Concept) -> float {
            k.mastery + 0.001 * float(k.reviews) + jitter.get(k.key, 0.0)
        },
    );
    picked = due[:most];
    if len(picked) < most {
        later = [k for k in concepts if not is_due(k)];
        later = sorted(later, key=lambda (k: Concept) -> str { k.due + f"{k.mastery:.3f}" });
        picked = picked + later[:most - len(picked)];
    }
    return picked;
}

impl answer_of(item: QuizItem, index: int) -> AnswerResult {
    return AnswerResult(
        index=index,
        given=item.given,
        score=round(item.score, 2),
        correct=item.score >= 0.6,
        explanation=item.feedback if item.feedback != "" else item.explanation,
        right_points=item.right_points,
        missing_points=item.missing_points,
        correct_answer=item.model_answer,
        correct_index=item.answer_index,
        mastery=round(item.mastery, 3),
        next_due=item.next_due,
    );
}

impl quiz_start(q: QuizSession) -> QuizStart {
    questions: list[QuizQuestion] = [];
    answers: list[AnswerResult] = [];
    for (i, item) in enumerate(q.items) {
        questions.append(
            QuizQuestion(
                index=i,
                concept_id=item.concept_id,
                concept_name=item.concept_name,
                kind=item.kind,
                question=item.question,
                choices=item.choices,
            ),
        );
        if item.answered {
            answers.append(answer_of(item, i));
        }
    }
    return QuizStart(
        id=jid(q),
        started=q.started,
        questions=questions,
        answers=answers,
        due_count=q.due_count,
        practice_count=q.practice_count,
    );
}

impl quiz_overview(course_id: str) -> QuizOverview {
    c = my_course(course_id);
    concepts = course_concepts(c);
    upcoming = sorted([k.due for k in concepts if not is_due(k)]);
    sessions = sorted(
        [c --> [?:QuizSession]], key=lambda (q: QuizSession) -> str { q.started }, reverse=True
    );
    history: list[QuizHistoryRow] = [];
    open: QuizStart | None = None;
    for q in sessions {
        answered = len([i for i in q.items if i.answered]);
        if q.finished != "" {
            history.append(
                QuizHistoryRow(id=jid(q), finished=q.finished, score=q.score, answered=answered)
            );
        } elif open is None {
            open = quiz_start(q);
        }
    }
    return QuizOverview(
        total=len(concepts),
        due_now=len([k for k in concepts if is_due(k)]),
        unreviewed=len([k for k in concepts if k.reviews == 0]),
        next_due=upcoming[0] if len(upcoming) > 0 else "",
        history=history[:20],
        open_quiz=open,
    );
}

impl start_quiz(course_id: str) -> QuizStart {
    c = my_course(course_id);
    picked = pick_concepts(c, 10);
    if len(picked) == 0 {
        raise RemoteRejected(
            detail="There are no concepts to quiz yet. Upload and process some notes first."
        );
    }
    due_count = len([k for k in picked if is_due(k)]);
    inputs: list[QuizConcept] = [];
    for (i, k) in enumerate(picked) {
        short = k.difficulty == "hard" or i % 3 == 1;
        inputs.append(
            QuizConcept(
                name=k.name,
                definition=k.definition,
                difficulty=k.difficulty,
                ask_as=QuestionKind.SHORT_ANSWER if short else QuestionKind.MULTIPLE_CHOICE,
                notes=concept_excerpt(k, 1200),
            ),
        );
    }
    try {
        draft = write_quiz(inputs);
    } except ByError as e {
        raise RemoteRejected(detail="The AI could not write your quiz right now. " + str(e));
    }
    items: list[QuizItem] = [];
    for (i, k) in enumerate(picked) {
        d: QuestionDraft | None = None;
        for candidate in draft.questions {
            if d is None and concept_key(candidate.concept) == k.key {
                d = candidate;
            }
        }
        if d is None and i < len(draft.questions) {
            d = draft.questions[i];
        }
        if d is not None and d.question.strip() != "" {
            multiple = d.kind == QuestionKind.MULTIPLE_CHOICE
                and len(d.choices) >= 2
                and 0 <= d.correct_choice
                and d.correct_choice < len(d.choices);
            choices: list[str] = [];
            answer_index = -1;
            if multiple {
                right = d.choices[d.correct_choice];
                choices = list(d.choices);
                random.shuffle(choices);
                answer_index = choices.index(right);
            }
            items.append(
                QuizItem(
                    concept_id=jid(k),
                    concept_name=k.name,
                    kind="mcq" if multiple else "short",
                    question=d.question.strip(),
                    choices=choices,
                    answer_index=answer_index,
                    model_answer=choices[answer_index] if multiple else d.model_answer,
                    explanation=d.explanation,
                ),
            );
        }
    }
    if len(items) == 0 {
        raise RemoteRejected(detail="The AI returned no usable questions. Please try again.");
    }
    q = QuizSession(
        started=now_iso(), items=items, due_count=due_count, practice_count=len(items) - due_count
    );
    c ++> q;
    return quiz_start(q);
}

impl answer_question(course_id: str, quiz_id: str, index: int, answer: str) -> AnswerResult {
    c = my_course(course_id);
    q = my_quiz(c, quiz_id);
    if index < 0 or index >= len(q.items) {
        raise RemoteRejected(detail="That question is not part of this quiz.");
    }
    item = q.items[index];
    if item.answered {
        return answer_of(item, index);
    }
    given = answer.strip();
    score = 0.0;
    feedback = "";
    right: list[str] = [];
    missing: list[str] = [];
    if item.kind == "mcq" {
        picked = -1;
        if given.isdigit() {
            picked = int(given);
        }
        score = 1.0 if picked == item.answer_index else 0.0;
        if 0 <= picked and picked < len(item.choices) {
            given = item.choices[picked];
        }
        feedback = item.explanation;
    } elif given == "" {
        score = 0.0;
        feedback = "No answer was given. Here is what the notes say.";
        missing = [item.model_answer];
    } else {
        notes = "";
        for k in course_concepts(c) {
            if jid(k) == item.concept_id {
                notes = concept_excerpt(k, 1500);
            }
        }
        try {
            grade = grade_answer(item.question, item.model_answer, notes, given);
        } except ByError as e {
            raise RemoteRejected(detail="The AI could not grade your answer right now. " + str(e));
        }
        score = max(0.0, min(1.0, grade.score));
        feedback = grade.feedback;
        right = grade.right;
        missing = grade.missing;
    }
    mastery = 0.0;
    due = "";
    for k in course_concepts(c) {
        if jid(k) == item.concept_id {
            review(k, score);
            mastery = k.mastery;
            due = k.due;
        }
    }
    updated = QuizItem(
        concept_id=item.concept_id,
        concept_name=item.concept_name,
        kind=item.kind,
        question=item.question,
        choices=item.choices,
        answer_index=item.answer_index,
        model_answer=item.model_answer,
        explanation=item.explanation,
        answered=True,
        given=given,
        score=score,
        feedback=feedback,
        right_points=right,
        missing_points=missing,
        mastery=mastery,
        next_due=due,
    );
    items = list(q.items);
    items[index] = updated;
    q.items = items;
    mark_active();
    return answer_of(updated, index);
}

impl summary_of(c: Course, q: QuizSession) -> QuizSummary {
    done = [i for i in q.items if i.answered];
    results = [
        ResultRow(
            concept_id=i.concept_id,
            concept_name=i.concept_name,
            score=round(i.score, 2),
            mastery=round(i.mastery, 3),
            next_due=i.next_due,
        )
        for i in done
    ];
    review_next: list[ReviewItem] = [];
    seen: list[str] = [];
    for i in sorted(done, key=lambda (x: QuizItem) -> float { x.score }) {
        if i.score < 0.6 and len(review_next) < 6 {
            review_next.append(
                ReviewItem(
                    concept_id=i.concept_id,
                    concept_name=i.concept_name,
                    mastery=round(i.mastery, 3),
                    due=i.next_due,
                    reason="Missed in this quiz",
                ),
            );
            seen.append(i.concept_id);
        }
    }
    upcoming = sorted(
        course_concepts(c),
        key=lambda (k: Concept) -> str { (k.due if k.due != "" else "0000") + f"{k.mastery:.3f}" },
    );
    for k in upcoming {
        if len(review_next) < 6 and jid(k) not in seen and k.mastery < 0.75 {
            review_next.append(
                ReviewItem(
                    concept_id=jid(k),
                    concept_name=k.name,
                    mastery=round(k.mastery, 3),
                    due=k.due,
                    reason="Not quizzed yet" if k.reviews == 0 else f"Due {k.due}",
                ),
            );
            seen.append(jid(k));
        }
    }
    return QuizSummary(
        id=jid(q),
        started=q.started,
        finished=q.finished,
        score=q.score,
        answered=len(done),
        total=len(q.items),
        results=results,
        review_next=review_next,
    );
}

impl finish_quiz(course_id: str, quiz_id: str) -> QuizSummary {
    c = my_course(course_id);
    q = my_quiz(c, quiz_id);
    if q.finished == "" {
        done = [i for i in q.items if i.answered];
        q.score = round(sum([i.score for i in done]) / len(done), 3) if len(done) > 0 else 0.0;
        q.finished = now_iso();
        mark_active();
    }
    return summary_of(c, q);
}

impl quiz_summary(course_id: str, quiz_id: str) -> QuizSummary {
    c = my_course(course_id);
    return summary_of(c, my_quiz(c, quiz_id));
}
