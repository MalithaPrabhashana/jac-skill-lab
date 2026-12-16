impl quiz_state(q: QuizSession) -> QuizState {
    return QuizState(
        id=jid(q),
        created=iso(q.created),
        practice=q.practice,
        questions=[
            QuestionView(
                id=i.id,
                concept_id=i.concept_id,
                concept_name=i.concept_name,
                kind=i.kind,
                prompt=i.prompt,
                choices=i.choices,
            )
            for i in q.items
        ],
        grades=q.grades,
    );
}

impl open_quiz(c: Course) -> QuizSession | None {
    for q in [c ->:HasQuiz:->] {
        if q.finished == 0.0 {
            return q;
        }
    }
    return None;
}

impl close_quiz(q: QuizSession) {
    if len(q.grades) == 0 {
        remove(q);
    } else {
        q.finished = now();
    }
}

impl summary_of(q: QuizSession) -> QuizSummary {
    total = 0.0;
    for g in q.grades {
        total += g.score;
    }
    avg = total / len(q.grades) if len(q.grades) > 0 else 0.0;
    return QuizSummary(
        id=jid(q),
        created=iso(q.created),
        finished=iso(q.finished),
        score=round(avg, 3),
        count=len(q.grades),
    );
}

impl result_of(q: QuizSession) -> QuizResult {
    items: list[ResultItem] = [];
    for g in q.grades {
        for i in q.items {
            if i.id == g.question_id {
                k = jobj(i.concept_id);
                mastery = 0.0;
                next = "";
                if isinstance(k, Concept) {
                    mastery = k.mastery;
                    next = iso(k.due);
                }
                items.append(
                    ResultItem(
                        concept_id=i.concept_id,
                        concept_name=i.concept_name,
                        score=g.score,
                        mastery=mastery,
                        next_review=next,
                    ),
                );
            }
        }
    }
    review: list[ConceptInfo] = [];
    c = course_of_quiz(q);
    if c is not None {
        ranked = sorted(course_concepts(c), key=lambda (k: Concept) -> float { weakness(k) });
        review = [concept_info(k) for k in ranked[:6]];
    }
    s = summary_of(q);
    return QuizResult(
        id=jid(q), created=iso(q.created), score=s.score, items=items, review_next=review
    );
}

impl pick_concepts(c: Course, practice: bool) -> list[Concept] {
    t = now();
    all = course_concepts(c);
    due = [k for k in all if k.due <= t];
    pool = due if len(due) > 0 and not practice else all;
    ranked = sorted(pool, key=lambda (k: Concept) -> float { weakness(k) + k.due / 1e12 });
    return ranked[:10];
}

impl quiz_home(course_id: str) -> QuizHome {
    c = find_course(course_id);
    t = now();
    all = course_concepts(c);
    due = [k for k in all if k.due <= t];
    later = sorted([k.due for k in all if k.due > t]);
    current: QuizState | None = None;
    q = open_quiz(c);
    if q is not None {
        current = quiz_state(q);
    }
    done = [x for x in [c ->:HasQuiz:->] if x.finished > 0.0];
    done = sorted(done, key=lambda (x: QuizSession) -> float { -x.finished });
    return QuizHome(
        due_count=len(due),
        concept_count=len(all),
        next_due=iso(later[0]) if len(later) > 0 else "",
        current=current,
        history=[summary_of(x) for x in done[:20]],
    );
}

impl start_quiz(course_id: str, practice: bool = False) -> QuizStart {
    c = find_course(course_id);
    old = open_quiz(c);
    if old is not None {
        close_quiz(old);
    }
    picked = pick_concepts(c, practice);
    if len(picked) == 0 {
        return QuizStart(error="There are no concepts to quiz yet. Upload notes first.");
    }
    seeds: list[QuizSeed] = [];
    for (i, k) in enumerate(picked) {
        kind = "multiple_choice" if i % 2 == 0 else "short_answer";
        seeds.append(
            QuizSeed(
                concept=k.name, definition=k.definition, kind=kind, excerpt=excerpt_for(k, 1500)
            ),
        );
    }
    draft: DraftQuiz | None = None;
    try {
        draft = write_quiz(seeds);
    } except ByError as e {
        return QuizStart(error="The AI could not write the quiz: " + ai_error(e));
    }
    by_key: dict[str, Concept] = {};
    for k in picked {
        by_key[concept_key(k.name)] = k;
    }
    items: list[QuizItem] = [];
    used: list[str] = [];
    if draft is not None {
        for (n, d) in enumerate(draft.questions) {
            k = by_key.get(concept_key(d.concept));
            if k is None and n < len(picked) {
                k = picked[n];
            }
            if k is None or jid(k) in used or d.prompt.strip() == "" {
                continue;
            }
            used.append(jid(k));
            kind = "short_answer";
            choices: list[str] = [];
            answer_index = -1;
            if d.kind == "multiple_choice"
                and len(d.choices) >= 3
                and d.answer_index >= 0
                and d.answer_index < len(d.choices)
            {
                kind = "multiple_choice";
                right = d.choices[d.answer_index];
                choices = list(d.choices);
                random.shuffle(choices);
                answer_index = choices.index(right);
            }
            expected = d.expected_answer.strip();
            if expected == "" and answer_index >= 0 {
                expected = choices[answer_index];
            }
            items.append(
                QuizItem(
                    id="q" + str(len(items) + 1),
                    concept_id=jid(k),
                    concept_name=k.name,
                    kind=kind,
                    prompt=d.prompt.strip(),
                    choices=choices,
                    answer_index=answer_index,
                    expected=expected,
                    explanation=d.explanation.strip(),
                    excerpt=excerpt_for(k, 1500),
                ),
            );
        }
    }
    if len(items) == 0 {
        return QuizStart(error="The AI did not write any usable questions. Please try again.");
    }
    q = QuizSession(
        created=now(),
        practice=practice or len([k for k in picked if k.due <= now()]) == 0,
        items=items,
    );
    c +>:HasQuiz:+> q;
    return QuizStart(quiz=quiz_state(q));
}

impl answer_question(quiz_id: str, question_id: str, answer: str, choice: int = -1) -> GradeResult {
    q = find_quiz(quiz_id);
    if q.finished > 0.0 {
        raise RemoteRejected(detail="This quiz is already finished.");
    }
    for g in q.grades {
        if g.question_id == question_id {
            return g;
        }
    }
    item: QuizItem | None = None;
    for i in q.items {
        if i.id == question_id {
            item = i;
        }
    }
    if item is None {
        raise RemoteRejected(detail="That question was not found.");
    }
    it: QuizItem = item;
    result = GradeResult(question_id=question_id, answer=answer.strip(), choice=choice);
    if it.kind == "multiple_choice" {
        ok = choice == it.answer_index;
        result.score = 1.0 if ok else 0.0;
        result.correct = ok;
        result.answer = it.choices[choice] if choice >= 0 and choice < len(it.choices) else "";
        result.correct_index = it.answer_index;
        result.correct_answer = it.choices[it.answer_index];
        result.feedback = it.explanation;
    } else {
        result.correct_answer = it.expected;
        if answer.strip() == "" {
            result.score = 0.0;
            result.feedback = "No answer was given. Here is what the notes say.";
            result.missing = [it.expected];
        } else {
            graded: Grade | None = None;
            try {
                graded = grade_answer(it.prompt, it.expected, answer.strip()[:3000], it.excerpt);
            } except ByError as e {
                return GradeResult(
                    question_id=question_id,
                    answer=answer,
                    error="The AI could not grade this answer: " + ai_error(e),
                );
            }
            if graded is not None {
                result.score = round(max(0.0, min(1.0, graded.score)), 2);
                result.right = graded.right;
                result.missing = graded.missing;
                result.feedback = graded.feedback;
            }
        }
        result.correct = result.score >= 0.6;
    }
    k = jobj(it.concept_id);
    if isinstance(k, Concept) {
        review_concept(k, result.score);
    }
    q.grades = q.grades + [result];
    mark_active_day();
    return result;
}

impl finish_quiz(quiz_id: str) -> QuizResult {
    q = find_quiz(quiz_id);
    if q.finished == 0.0 {
        q.finished = now();
    }
    mark_active_day();
    return result_of(q);
}

impl quiz_result(quiz_id: str) -> QuizResult {
    return result_of(find_quiz(quiz_id));
}
