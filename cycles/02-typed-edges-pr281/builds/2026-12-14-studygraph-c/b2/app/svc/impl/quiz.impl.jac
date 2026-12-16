impl excerpt_for(concept: Concept, most: int) -> str {
    words = [w for w in concept_key(concept.name).split() if len(w) > 3];
    if len(words) == 0 {
        words = concept_key(concept.name).split();
    }
    picked: list[str] = [];
    total = 0;
    notes = [concept ->:FromNote:->];
    for n in notes {
        for line in n.text.split("\n") {
            low = line.lower();
            if line.strip() == "" {
                continue;
            }
            hit = False;
            for w in words {
                if w in low {
                    hit = True;
                }
            }
            if hit and total + len(line) <= most {
                picked.append(line.strip());
                total += len(line);
            }
        }
    }
    if total < 200 and len(notes) > 0 {
        picked.append(notes[0].text[:max(0, most - total)]);
    }
    return "\n".join(picked);
}

impl schedule(concept: Concept, score: float) {
    s = min(1.0, max(0.0, score));
    t = now();
    concept.reviews += 1;
    concept.mastery = round(0.5 * concept.mastery + 0.5 * s, 4);
    days = 1.0;
    if s >= 0.6 {
        concept.reps += 1;
        if concept.reps == 1 {
            days = 1.0;
        } elif concept.reps == 2 {
            days = 3.0;
        } else {
            days = round(max(3.0, concept.interval) * concept.ease, 1);
        }
        concept.ease = min(2.8, concept.ease + 0.15 * (s - 0.6) / 0.4);
    } else {
        concept.reps = 0;
        concept.ease = max(1.3, concept.ease - 0.2);
        days = 1.0 if s >= 0.3 else 0.5;
    }
    concept.interval = days;
    concept.last_review = t;
    concept.next_review = t + days * DAY;
}

impl pick_concepts(course: Course) -> list[Concept] {
    t = now();
    every = course_concepts(course);
    due = sorted(
        [c for c in every if c.next_review <= t],
        key=lambda (c: Concept) -> tuple[float, float] { (c.mastery, c.next_review) },
    );
    picks = due[:QUIZ_SIZE];
    if len(picks) < QUIZ_SIZE {
        rest = sorted(
            [c for c in every if c.next_review > t],
            key=lambda (c: Concept) -> tuple[float, float] { (c.mastery, c.next_review) },
        );
        picks = picks + rest[:QUIZ_SIZE - len(picks)];
    }
    return picks;
}

impl my_quiz(course: Course, quiz_id: str) -> Quiz {
    for q in [course ->:HasQuiz:->] {
        if jid(q) == quiz_id {
            return q;
        }
    }
    raise RemoteRejected(detail="That quiz was not found in this course.");
}

impl grade_view(item: QuizItem, index: int) -> GradeView {
    correct_answer = item.answer;
    if item.kind == "mcq" and item.answer_index >= 0 and item.answer_index < len(item.options) {
        correct_answer = item.options[item.answer_index];
    }
    return GradeView(
        index=index,
        score=item.score,
        correct=item.score >= 0.6,
        feedback=item.feedback,
        right_points=item.right_points,
        missing_points=item.missing_points,
        correct_answer=correct_answer,
    );
}

impl quiz_view(quiz: Quiz) -> QuizView {
    questions: list[QuizQuestion] = [];
    grades: list[GradeView] = [];
    for (i, item) in enumerate(quiz.items) {
        questions.append(
            QuizQuestion(
                index=i,
                kind=item.kind,
                prompt=item.prompt,
                options=item.options,
                concept_id=item.concept_id,
                concept_name=item.concept_name,
                answered=item.answered,
                response=item.response if item.answered else "",
                score=item.score if item.answered else 0.0,
            ),
        );
        if item.answered {
            grades.append(grade_view(item, i));
        }
    }
    return QuizView(id=jid(quiz), questions=questions, grades=grades, extra=quiz.extra);
}

impl review_list(course: Course, most: int) -> list[ConceptInfo] {
    t = now();
    ranked = sorted(
        course_concepts(course),
        key=lambda (c: Concept) -> tuple[float, float] {
            (c.mastery + (0.0 if c.next_review <= t else 0.5), c.next_review)
        },
    );
    return [concept_info(c) for c in ranked[:most]];
}

impl quiz_summary(quiz: Quiz) -> QuizSummary {
    return QuizSummary(
        id=jid(quiz),
        created=quiz.finished_at if quiz.finished_at > 0 else quiz.created,
        score=quiz.score,
        total=len([i for i in quiz.items if i.answered]),
        finished=quiz.finished,
    );
}

impl quiz_overview(course_id: str) -> QuizOverview {
    course = my_course(course_id);
    t = now();
    every = course_concepts(course);
    quizzes = sorted([course ->:HasQuiz:->], key=lambda (q: Quiz) -> float { -q.created });
    open_view: QuizView | None = None;
    for q in quizzes {
        if not q.finished and t - q.created < 3 * DAY {
            open_view = quiz_view(q);
            break;
        }
    }
    return QuizOverview(
        due=len([c for c in every if c.next_review <= t]),
        total=len(every),
        history=[quiz_summary(q) for q in quizzes if q.finished][:20],
        open=open_view,
        review_next=review_list(course, 5),
    );
}

impl start_quiz(course_id: str) -> QuizView {
    course = my_course(course_id);
    picks = pick_concepts(course);
    if len(picks) == 0 {
        return QuizView(error="There are no concepts to quiz yet: upload notes first.");
    }
    t = now();
    extra = len([c for c in picks if c.next_review > t]) > 0;
    sources: list[QuizSource] = [];
    for (i, c) in enumerate(picks) {
        short = c.difficulty == "hard" or i % 5 in [1, 3];
        sources.append(
            QuizSource(
                concept=c.name,
                definition=c.definition,
                kind=QuestionKind.SHORT_ANSWER if short else QuestionKind.MULTIPLE_CHOICE,
                difficulty=c.difficulty,
                notes_excerpt=excerpt_for(c, 1500),
            ),
        );
    }
    try {
        draft = write_quiz(sources);
    } except ByError as e {
        return QuizView(error=f"Couldn't write your quiz: {ai_problem(e)}. Please try again.");
    }
    by_key: dict[str, Concept] = {};
    for c in picks {
        by_key[concept_key(c.name)] = c;
    }
    items: list[QuizItem] = [];
    used: set[str] = set();
    for d in draft.questions {
        c = by_key.get(concept_key(d.concept), None);
        if c is None or jid(c) in used or d.prompt.strip() == "" {
            continue;
        }
        used.add(jid(c));
        options = [o.strip() for o in d.options if o.strip() != ""];
        is_mcq = d.kind == QuestionKind.MULTIPLE_CHOICE
            and len(options) >= 2
            and d.answer_index >= 0
            and d.answer_index < len(options);
        if is_mcq {
            order = list(range(len(options)));
            random.shuffle(order);
            shuffled = [options[k] for k in order];
            items.append(
                QuizItem(
                    kind="mcq",
                    prompt=d.prompt.strip(),
                    concept_id=jid(c),
                    concept_name=c.name,
                    options=shuffled,
                    answer_index=order.index(d.answer_index),
                    answer=d.model_answer,
                    explanation=d.explanation,
                ),
            );
        } else {
            items.append(
                QuizItem(
                    kind="short",
                    prompt=d.prompt.strip(),
                    concept_id=jid(c),
                    concept_name=c.name,
                    answer=d.model_answer,
                    explanation=d.explanation,
                ),
            );
        }
    }
    if len(items) == 0 {
        return QuizView(error="The AI returned no usable questions. Please try again.");
    }
    for q in [course ->:HasQuiz:->] {
        if not q.finished and len([i for i in q.items if i.answered]) == 0 {
            course del ->:HasQuiz:-> q;
        }
    }
    quiz = Quiz(created=t, items=items, extra=extra);
    course +>:HasQuiz:+> quiz;
    return quiz_view(quiz);
}

impl answer_question(course_id: str, quiz_id: str, index: int, response: str) -> GradeView {
    course = my_course(course_id);
    quiz = my_quiz(course, quiz_id);
    if index < 0 or index >= len(quiz.items) {
        raise RemoteRejected(detail="That question is not part of this quiz.");
    }
    item = quiz.items[index];
    if item.answered {
        return grade_view(item, index);
    }
    concept: Concept | None = None;
    for c in course_concepts(course) {
        if jid(c) == item.concept_id {
            concept = c;
        }
    }
    if item.kind == "mcq" {
        chosen = -1;
        try {
            chosen = int(response);
        } except ValueError {
            raise RemoteRejected(detail="Pick one of the options.");
        }
        item.score = 1.0 if chosen == item.answer_index else 0.0;
        item.feedback = item.explanation;
        item.right_points = [];
        item.missing_points = [];
    } elif response.strip() == "" {
        item.score = 0.0;
        item.feedback = f"No answer given. {item.explanation}";
        item.right_points = [];
        item.missing_points = ["No answer was given."];
    } else {
        excerpt = excerpt_for(concept, 1500) if concept is not None else "";
        try {
            g = grade_answer(item.prompt, item.answer, excerpt, response.strip()[:2000]);
        } except ByError as e {
            return GradeView(
                index=index,
                score=0.0,
                correct=False,
                feedback="",
                error=f"Couldn't grade this answer: {ai_problem(e)}. Please try again.",
            );
        }
        item.score = round(min(1.0, max(0.0, g.score)), 2);
        item.feedback = g.feedback;
        item.right_points = g.right_points;
        item.missing_points = g.missing_points;
    }
    item.response = response[:2000];
    item.answered = True;
    if concept is not None {
        item.mastery_before = concept.mastery;
        schedule(concept, item.score);
        item.mastery_after = concept.mastery;
    }
    quiz.items = list(quiz.items);
    return grade_view(item, index);
}

impl finish_quiz(course_id: str, quiz_id: str) -> QuizResult {
    course = my_course(course_id);
    quiz = my_quiz(course, quiz_id);
    answered = [i for i in quiz.items if i.answered];
    total = 0.0;
    for i in answered {
        total += i.score;
    }
    if not quiz.finished {
        quiz.finished = True;
        quiz.finished_at = now();
        quiz.score = round(total / len(answered), 3) if len(answered) > 0 else 0.0;
        record_activity();
    }
    by_id: dict[str, Concept] = {};
    for c in course_concepts(course) {
        by_id[jid(c)] = c;
    }
    results: list[ConceptResult] = [];
    for i in answered {
        c = by_id.get(i.concept_id, None);
        results.append(
            ConceptResult(
                concept_id=i.concept_id,
                name=i.concept_name,
                score=i.score,
                before=i.mastery_before,
                after=i.mastery_after,
                next_review=c.next_review if c is not None else 0.0,
            ),
        );
    }
    return QuizResult(
        id=jid(quiz),
        score=quiz.score,
        answered=len(answered),
        total=len(quiz.items),
        results=results,
        review_next=review_list(course, 5),
    );
}
