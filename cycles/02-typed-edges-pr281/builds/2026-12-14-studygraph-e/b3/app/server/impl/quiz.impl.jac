impl quiz_questions(q: Quiz) -> list[Question] {
    return sorted([q ->:Asks:->], key=lambda (x: Question) -> int { x.n });
}

impl tested(x: Question) -> Concept | None {
    found = [x ->:Tests:->];
    return found[0] if found else None;
}

impl question_view(x: Question) -> QuizQuestion {
    k = tested(x);
    shown = x.answered;
    return QuizQuestion(
        id=jid(x),
        n=x.n,
        kind=x.kind,
        concept_id=jid(k) if k is not None else "",
        concept=k.name if k is not None else "",
        prompt=x.prompt,
        options=x.options,
        answered=x.answered,
        given=x.given,
        correct_index=x.answer_index if shown else -1,
        ideal=x.ideal if shown else "",
        score=x.score,
        feedback=x.feedback,
        explanation=x.explanation if shown else "",
    );
}

impl quiz_view(q: Quiz) -> QuizView {
    return QuizView(
        id=jid(q),
        made=q.made,
        status=q.status,
        questions=[question_view(x) for x in quiz_questions(q)],
    );
}

impl find_quiz(c: Course, quiz_id: str) -> Quiz {
    for q in [c ->:HasQuiz:->] {
        if jid(q) == quiz_id {
            return q;
        }
    }
    raise RemoteRejected(detail="That quiz was not found in this course.");
}

impl active_quiz(c: Course) -> Quiz | None {
    for q in sorted([c ->:HasQuiz:->], key=lambda (x: Quiz) -> str { x.made }, reverse=True) {
        if q.status == "active" {
            return q;
        }
    }
    return None;
}

impl pick_concepts(c: Course, most: int = 10) -> list[Concept] {
    ks = [c ->:HasConcept:->];
    due = sorted(
        [k for k in ks if is_due(k)],
        key=lambda (k: Concept) -> float { k.mastery + (0.0 if k.reviews > 0 else 0.001) },
    );
    rest = sorted([k for k in ks if not is_due(k)], key=lambda (k: Concept) -> str { k.due });
    return (due + rest)[:most];
}

impl current_quiz(course_id: str) -> QuizView | None {
    c = my_course(course_id);
    q = active_quiz(c);
    return quiz_view(q) if q is not None else None;
}

impl start_quiz(course_id: str) -> QuizStart {
    c = my_course(course_id);
    running = active_quiz(c);
    if running is not None {
        return QuizStart(ok=True, error="", quiz=quiz_view(running));
    }
    picked = pick_concepts(c);
    if len(picked) == 0 {
        return QuizStart(
            ok=False,
            error="There are no concepts to quiz yet. Upload and process some notes first.",
            quiz=None,
        );
    }
    study = [
        StudyConcept(
            name=k.name,
            definition=k.definition,
            difficulty=k.difficulty,
            mastery=k.mastery,
            excerpt=excerpt_for(k),
        )
        for k in picked
    ];
    try {
        draft = write_quiz(study);
    } except ByError as e {
        return QuizStart(ok=False, error=friendly_error(e), quiz=None);
    }
    by_name: dict[str, Concept] = {};
    for k in picked {
        by_name[k.name.strip().lower()] = k;
    }
    used: set[str] = set();
    q = c +>:HasQuiz:+> Quiz(made=now_stamp());
    n = 0;
    for (i, d) in enumerate(draft.questions) {
        k: Concept | None = by_name.get(d.concept.strip().lower());
        if k is None and i < len(picked) {
            k = picked[i];
        }
        if k is None or jid(k) in used {
            continue;
        }
        mc = d.kind == QuestionKind.MULTIPLE_CHOICE
            and len(d.options) >= 2
            and 0 <= d.answer_index
            and d.answer_index < len(d.options);
        opts: list[str] = [];
        right = -1;
        if mc {
            size = len(d.options);
            shift = ((n * 7 + len(d.prompt)) % size - d.answer_index + size) % size;
            opts = [d.options[(j - shift + size) % size] for j in range(size)];
            right = (d.answer_index + shift) % size;
        }
        x = q +>:Asks:+> Question(
            n=n,
            kind="mcq" if mc else "short",
            prompt=d.prompt.strip(),
            options=opts,
            answer_index=right,
            ideal=d.ideal_answer.strip()
                if d.ideal_answer.strip() != ""
                else (opts[right] if mc else k.definition),
            explanation=d.explanation.strip(),
        );
        x +>:Tests:+> k;
        used.add(jid(k));
        n += 1;
    }
    if n == 0 {
        remove(q);
        return QuizStart(
            ok=False,
            error="The AI didn't write usable questions this time. Please try again.",
            quiz=None,
        );
    }
    return QuizStart(ok=True, error="", quiz=quiz_view(q));
}

impl answer_question(course_id: str, quiz_id: str, question_id: str, answer: str) -> AnswerResult {
    c = my_course(course_id);
    q = find_quiz(c, quiz_id);
    x: Question | None = None;
    for y in [q ->:Asks:->] {
        if jid(y) == question_id {
            x = y;
        }
    }
    if x is None {
        raise RemoteRejected(detail="That question was not found in this quiz.");
    }
    k = tested(x);
    if x.answered {
        return AnswerResult(
            ok=True,
            error="",
            question=question_view(x),
            mastery=k.mastery if k else 0.0,
            due=k.due if k else "",
        );
    }
    if q.status != "active" {
        raise RemoteRejected(detail="This quiz is finished.");
    }
    given = answer.strip();
    if x.kind == "mcq" {
        picked = int(given) if given.isdigit() else -1;
        x.score = 1.0 if picked == x.answer_index else 0.0;
        x.given = x.options[picked] if 0 <= picked and picked < len(x.options) else "";
        x.feedback = "Correct!"
            if x.score == 1.0
            else "Not quite. The right answer is: " + x.options[x.answer_index];
    } else {
        if given == "" {
            x.score = 0.0;
            x.feedback = "No answer was given. The model answer is below.";
        } else {
            try {
                g = grade_answer(
                    k.name if k else "",
                    x.prompt,
                    x.ideal,
                    excerpt_for(k) if k else "",
                    given[:2000],
                );
            } except ByError as e {
                return AnswerResult(
                    ok=False, error=friendly_error(e), question=None, mastery=0.0, due=""
                );
            }
            x.score = round(max(0.0, min(1.0, g.score)), 2);
            x.feedback = g.feedback.strip();
        }
        x.given = given[:2000];
    }
    x.answered = True;
    x.day = today();
    if k is not None {
        review(k, x.score);
    }
    touch_activity();
    return AnswerResult(
        ok=True,
        error="",
        question=question_view(x),
        mastery=k.mastery if k else 0.0,
        due=k.due if k else "",
    );
}

impl review_item(x: Question) -> ReviewItem {
    k = tested(x);
    return ReviewItem(
        id=jid(k) if k else "",
        name=k.name if k else "",
        score=x.score,
        mastery=k.mastery if k else 0.0,
        due=k.due if k else "",
    );
}

impl result_of(c: Course, q: Quiz) -> QuizResult {
    qs = quiz_questions(q);
    done = [x for x in qs if x.answered];
    items = [review_item(x) for x in qs];
    weak = sorted(
        [review_item(x) for x in done if x.score < 0.75],
        key=lambda (r: ReviewItem) -> float { r.score },
    );
    if len(weak) == 0 {
        weakest = sorted(
            [k for k in [c ->:HasConcept:->] if k.reviews > 0],
            key=lambda (k: Concept) -> float { k.mastery },
        )[:3];
        weak = [
            ReviewItem(id=jid(k), name=k.name, score=k.last_score, mastery=k.mastery, due=k.due)
            for k in weakest
            if k.mastery < 0.75
        ];
    }
    return QuizResult(
        id=jid(q),
        made=q.made,
        score=q.score,
        total=len(qs),
        answered=len(done),
        items=items,
        review_next=weak[:6],
    );
}

impl finish_quiz(course_id: str, quiz_id: str) -> QuizResult {
    c = my_course(course_id);
    q = find_quiz(c, quiz_id);
    if q.status == "active" {
        done = [x for x in quiz_questions(q) if x.answered];
        if len(done) == 0 {
            raise RemoteRejected(detail="Answer at least one question before finishing.");
        }
        q.score = round(sum([x.score for x in done]) / len(done), 3);
        q.status = "done";
        q.finished = now_stamp();
    }
    return result_of(c, q);
}

impl quiz_result(course_id: str, quiz_id: str) -> QuizResult {
    c = my_course(course_id);
    return result_of(c, find_quiz(c, quiz_id));
}

impl quiz_history(course_id: str) -> list[QuizResult] {
    c = my_course(course_id);
    done = sorted(
        [q for q in [c ->:HasQuiz:->] if q.status == "done"],
        key=lambda (q: Quiz) -> str { q.made },
        reverse=True,
    );
    shown: list[QuizResult] = [];
    for q in done[:20] {
        qs = quiz_questions(q);
        shown.append(
            QuizResult(
                id=jid(q),
                made=q.made,
                score=q.score,
                total=len(qs),
                answered=len([x for x in qs if x.answered]),
                items=[],
                review_next=[],
            ),
        );
    }
    return shown;
}

impl discard_quiz(course_id: str, quiz_id: str) -> bool {
    c = my_course(course_id);
    q = find_quiz(c, quiz_id);
    if q.status != "active" {
        raise RemoteRejected(detail="Only a quiz in progress can be discarded.");
    }
    if len([x for x in quiz_questions(q) if x.answered]) > 0 {
        done = [x for x in quiz_questions(q) if x.answered];
        q.score = round(sum([x.score for x in done]) / len(done), 3);
        q.status = "done";
        q.finished = now_stamp();
        for x in quiz_questions(q) {
            if not x.answered {
                remove(x);
            }
        }
        return True;
    }
    for x in quiz_questions(q) {
        remove(x);
    }
    remove(q);
    return True;
}
