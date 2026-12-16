impl weakness(c: Concept) -> float {
    return c.mastery if c.reviews > 0 else 0.3;
}

impl pick_concepts(course: Course, size: int) -> list[Concept] {
    moment = now();
    cs = concepts_of(course);
    due = sorted(
        [c for c in cs if c.due <= moment],
        key=lambda (c: Concept) -> float { weakness(c) * 1000000000.0 + c.due },
    );
    later = sorted(
        [c for c in cs if c.due > moment],
        key=lambda (c: Concept) -> float { c.due + weakness(c) * DAY },
    );
    return (due + later)[:size];
}

impl excerpts_for(c: Concept) -> list[str] {
    name = c.name.lower();
    found: list[str] = [];
    total = 0;
    for n in [c <-:Teaches:<-] {
        for block in n.text.split("\n") {
            line = block.strip();
            if line != "" and name in line.lower() and total < 1400 {
                found.append(f"[{n.title}] " + line[:500]);
                total += len(line);
            }
        }
    }
    if len(found) == 0 {
        for n in [c <-:Teaches:<-][:1] {
            found.append(f"[{n.title}] " + n.text[:900]);
        }
    }
    return found[:6];
}

impl schedule_review(c: Concept, score: float) {
    q = max(0.0, min(1.0, score));
    c.reviews += 1;
    c.mastery = q if c.reviews == 1 else round(0.6 * c.mastery + 0.4 * q, 3);
    if q >= 0.6 {
        if c.interval < 1.0 {
            c.interval = 1.0;
        } elif c.interval < 3.0 {
            c.interval = 3.0;
        } else {
            c.interval = round(c.interval * (1.5 + q), 1);
        }
    } else {
        c.interval = 0.0;
    }
    c.last_score = q;
    c.last_review = now();
    c.due = now() + c.interval * DAY;
}

impl runs_of(course: Course) -> list[QuizRun] {
    return sorted([course ->:Took:->], key=lambda (r: QuizRun) -> float { r.started });
}

impl items_of(run: QuizRun) -> list[QuizItem] {
    return sorted([run ->:Asks:->], key=lambda (i: QuizItem) -> int { i.position });
}

impl course_run(course: Course, quiz_id: str) -> QuizRun {
    for r in [course ->:Took:->] {
        if jid(r) == quiz_id {
            return r;
        }
    }
    raise RemoteRejected(detail="That quiz was not found.");
}

impl run_item(run: QuizRun, item_id: str) -> QuizItem {
    for i in [run ->:Asks:->] {
        if jid(i) == item_id {
            return i;
        }
    }
    raise RemoteRejected(detail="That question was not found.");
}

impl correct_text(i: QuizItem) -> str {
    if i.kind == "mc" and 0 <= i.answer_index and i.answer_index < len(i.choices) {
        return i.choices[i.answer_index];
    }
    return i.ideal;
}

impl question_view(i: QuizItem) -> QuestionView {
    return QuestionView(
        id=jid(i),
        position=i.position,
        kind=i.kind,
        question=i.question,
        choices=i.choices,
        concept=i.concept_name,
        answered=i.answered,
        response=i.response,
        score=i.score,
        feedback=i.feedback,
        correct=correct_text(i) if i.answered else "",
        answer_index=i.answer_index if i.answered else -1,
    );
}

impl quiz_view(r: QuizRun) -> QuizView {
    return QuizView(
        id=jid(r),
        started=r.started,
        total=r.total,
        questions=[question_view(i) for i in items_of(r)],
    );
}

impl active_run(course: Course) -> QuizRun | None {
    for r in runs_of(course) {
        if r.finished == 0.0 {
            return r;
        }
    }
    return None;
}

impl drop_run(r: QuizRun) {
    for i in [r ->:Asks:->] {
        remove(i);
    }
    remove(r);
}

impl forget_quizzes(course: Course) {
    for r in [course ->:Took:->] {
        drop_run(r);
    }
}

impl quiz_overview(course_id: str) -> QuizOverview {
    course = my_course(course_id);
    cs = concepts_of(course);
    moment = now();
    run = active_run(course);
    return QuizOverview(
        concepts=len(cs),
        due=len([c for c in cs if c.due <= moment]),
        fresh=len([c for c in cs if c.reviews == 0]),
        weak=len([c for c in cs if c.reviews > 0 and c.mastery < 0.4]),
        quizzes=len([r for r in runs_of(course) if r.finished > 0.0]),
        active=quiz_view(run) if run is not None else None,
    );
}

impl start_quiz(course_id: str) -> QuizView {
    course = my_course(course_id);
    picked = pick_concepts(course, QUIZ_SIZE);
    if len(picked) == 0 {
        raise RemoteRejected(
            detail="This course has no concepts yet. Upload notes first, then take a quiz."
        );
    }
    studies = [
        StudyConcept(name=c.name, definition=c.definition, excerpts=excerpts_for(c))
        for c in picked
    ];
    shorts = max(1, round(len(picked) * 0.4));
    try {
        drafts = write_quiz(studies, shorts);
    } except ByError as err {
        print("start_quiz: AI failed:", err);
        raise RemoteRejected(
            detail="The AI could not write your quiz right now. Try again in a moment."
        );
    }
    by_name: dict[str, Concept] = {c.name.lower(): c for c in picked};
    old = active_run(course);
    if old is not None {
        drop_run(old);
    }
    run = course +>:Took:+> QuizRun(started=now());
    position = 0;
    for d in drafts {
        target = by_name.get(d.concept.lower().strip(), None);
        if target is None {
            target = by_name.get(concept_key(d.concept), None);
        }
        if target is None and position < len(picked) {
            target = picked[position];
        }
        if target is None {
            continue;
        }
        mc = d.kind == QuestionKind.MULTIPLE_CHOICE
            and len(d.choices) >= 2
            and 0 <= d.correct_choice
            and d.correct_choice < len(d.choices);
        item = run +>:Asks:+> QuizItem(
            position=position,
            kind="mc" if mc else "short",
            question=d.question.strip(),
            choices=[c.strip() for c in d.choices] if mc else [],
            answer_index=d.correct_choice if mc else -1,
            ideal=d.model_answer.strip(),
            explanation=d.explanation.strip(),
            concept_name=target.name,
        );
        item +>:Tests:+> target;
        position += 1;
        if position >= QUIZ_SIZE {
            break;
        }
    }
    if position == 0 {
        drop_run(run);
        raise RemoteRejected(detail="The AI wrote no usable questions. Try again.");
    }
    run.total = position;
    return quiz_view(run);
}

impl answer_question(course_id: str, quiz_id: str, item_id: str, response: str) -> QuestionView {
    course = my_course(course_id);
    run = course_run(course, quiz_id);
    item = run_item(run, item_id);
    if item.answered {
        return question_view(item);
    }
    given = response.strip();
    if given == "" {
        raise RemoteRejected(detail="Write an answer first, or pick an option.");
    }
    if item.kind == "mc" {
        chosen = int(given) if given.isdigit() else -1;
        right = chosen == item.answer_index;
        item.score = 1.0 if right else 0.0;
        lead = "Correct!" if right else f"Not quite. The right answer is \"{correct_text(item)}\".";
        item.feedback = lead + " " + item.explanation;
    } else {
        tested = [k for k in [item ->:Tests:->]];
        sources = excerpts_for(tested[0]) if len(tested) > 0 else [];
        try {
            g = grade_answer(item.question, item.ideal, given[:2000], sources);
        } except ByError as err {
            print("answer_question: AI failed:", err);
            raise RemoteRejected(
                detail="The AI could not grade this answer right now. Your answer is kept: try "
                    "again.",
            );
        }
        item.score = round(max(0.0, min(1.0, g.score)), 2);
        parts = [g.feedback.strip()];
        if g.right.strip() != "" {
            parts.append("✓ " + g.right.strip());
        }
        if g.missing.strip() != "" {
            parts.append("✗ " + g.missing.strip());
        }
        item.feedback = "\n".join(parts);
    }
    item.response = given;
    item.answered = True;
    for k in [item ->:Tests:->] {
        schedule_review(k, item.score);
        item.mastery_after = k.mastery;
    }
    mark_active();
    return question_view(item);
}

impl finish_quiz(course_id: str, quiz_id: str) -> QuizResult {
    course = my_course(course_id);
    run = course_run(course, quiz_id);
    items = items_of(run);
    done = [i for i in items if i.answered];
    if run.finished == 0.0 {
        run.finished = now();
        run.score = round(sum([i.score for i in done]) / len(done), 3) if len(done) > 0 else 0.0;
        mark_active();
    }
    rows: list[ResultRow] = [];
    for i in done {
        due = 0.0;
        for k in [i ->:Tests:->] {
            due = k.due;
        }
        rows.append(
            ResultRow(concept=i.concept_name, score=i.score, mastery=i.mastery_after, due=due)
        );
    }
    upcoming = pick_concepts(course, 5);
    return QuizResult(
        id=jid(run),
        score=run.score,
        total=run.total,
        answered=len(done),
        rows=rows,
        review_next=[
            ReviewItem(id=jid(c), name=c.name, mastery=c.mastery, reviews=c.reviews, due=c.due)
            for c in upcoming
        ],
    );
}

impl abandon_quiz(course_id: str, quiz_id: str) -> bool {
    course = my_course(course_id);
    run = course_run(course, quiz_id);
    if run.finished == 0.0 {
        answered = [i for i in items_of(run) if i.answered];
        if len(answered) == 0 {
            drop_run(run);
        } else {
            run.finished = now();
            run.score = round(sum([i.score for i in answered]) / len(answered), 3);
        }
    }
    return True;
}
