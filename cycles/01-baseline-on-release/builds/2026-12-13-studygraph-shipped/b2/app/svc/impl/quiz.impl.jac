impl quiz_of(c: Course, id: str) -> Quiz {
    for q in quizzes_of(c) {
        if jid(q) == id {
            return q;
        }
    }
    raise RemoteRejected(detail="That quiz does not exist.");
}

impl weakest_first(found: list[Concept]) -> list[Concept] {
    return sorted(found, key=lambda (k: Concept) -> tuple[float, float] { (k.mastery, k.due) });
}

impl passages_for(k: Concept) -> list[str] {
    found: list[str] = [];
    for n in [k ->:FoundIn:->] {
        parts = pieces(n.text, 1200);
        for i in rank(f"{k.name} {k.definition}", parts)[:2] {
            found.append(parts[i]);
        }
    }
    return found[:4];
}

impl ask_for(number: int, k: Concept) -> Ask {
    return Ask(
        number=number,
        concept=k.name,
        definition=k.definition,
        kind=QuestionKind.CHOICE if number % 2 == 1 else QuestionKind.SHORT,
        passages=passages_for(k),
    );
}

impl checked(w: Written, a: Ask, k: Concept) -> Question | None {
    answer = w.answer.strip();
    if w.prompt.strip() == "" or answer == "" {
        return None;
    }
    choices: list[str] = [];
    if a.kind == QuestionKind.CHOICE {
        choices = [answer];
        for x in w.wrong {
            if x.strip() != "" and x.strip().lower() not in [y.lower() for y in choices] {
                choices.append(x.strip());
            }
        }
        if len(choices) < 4 {
            return None;
        }
        choices = choices[:4];
        random.shuffle(choices);
    }
    return Question(
        concept=jid(k),
        name=k.name,
        kind=a.kind,
        prompt=w.prompt.strip(),
        choices=choices,
        answer=answer,
    );
}

impl write_questions(c: Course, picked: list[Concept]) -> list[Question] {
    asks = [ask_for(i + 1, k) for (i, k) in enumerate(picked)];
    made: dict[int, Question] = {};
    for attempt in range(2) {
        open_asks = [a for a in asks if a.number not in made];
        if len(open_asks) == 0 {
            break;
        }
        try {
            for w in write_quiz(c.name, open_asks).questions {
                if w.number < 1 or w.number > len(asks) or w.number in made {
                    continue;
                }
                q = checked(w, asks[w.number - 1], picked[w.number - 1]);
                if q is not None {
                    made[w.number] = q;
                }
            }
        } except ByError as e {
            if attempt == 1 and len(made) > 0 {
                break;
            }
            raise RemoteRejected(detail=trouble(e));
        }
    }
    if len(made) == 0 {
        raise RemoteRejected(
            detail="The AI could not write a quiz this time. Try again in a moment."
        );
    }
    return [made[n] for n in sorted(made.keys())];
}

impl question_view(q: Question) -> QuestionView {
    done = q.score >= 0.0;
    return QuestionView(
        concept=q.concept,
        name=q.name,
        kind=q.kind,
        prompt=q.prompt,
        choices=q.choices,
        answered=done,
        given=q.given,
        score=max(q.score, 0.0),
        answer=q.answer if done else "",
        feedback=q.feedback,
    );
}

impl quiz_view(c: Course, q: Quiz) -> QuizView {
    next_up: list[ConceptView] = [];
    if q.finished > 0.0 {
        missed = [x.concept for x in q.questions if x.score < 0.8];
        next_up = [
            concept_view(k)
            for k in weakest_first([k for k in concepts_of(c) if jid(k) in missed])
        ];
    }
    return QuizView(
        id=jid(q),
        created=q.created,
        finished=q.finished > 0.0,
        score=q.score,
        questions=[question_view(x) for x in q.questions],
        next_up=next_up,
    );
}

impl due_in(c: Course, offset: int) -> list[Concept] {
    now = time.time();
    return [k for k in concepts_of(c) if is_due(k.due, now, offset)];
}

impl quiz_home(course: str, offset: int) -> QuizHome {
    c = course_of(course);
    all = quizzes_of(c);
    unfinished = [q for q in all if q.finished == 0.0];
    past = [
        QuizBrief(id=jid(q), created=q.created, score=q.score, count=len(q.questions))
        for q in all
        if q.finished > 0.0
    ];
    past.reverse();
    concepts = concepts_of(c);
    return QuizHome(
        due=len(due_in(c, offset)),
        total=len(concepts),
        next_due=min([k.due for k in concepts]) if len(concepts) > 0 else 0.0,
        active=quiz_view(c, unfinished[-1]) if len(unfinished) > 0 else None,
        past=past,
    );
}

impl start_quiz(course: str, offset: int, ahead: bool) -> QuizView {
    c = course_of(course);
    for q in quizzes_of(c) {
        if q.finished == 0.0 {
            return quiz_view(c, q);
        }
    }
    picked = weakest_first(concepts_of(c) if ahead else due_in(c, offset))[:QUIZ_SIZE];
    if len(picked) == 0 {
        raise RemoteRejected(detail="Nothing is due for review right now.");
    }
    questions = write_questions(c, picked);
    for q in quizzes_of(c) {
        if q.finished == 0.0 {
            return quiz_view(c, q);
        }
    }
    made = c ++> Quiz(created=time.time(), questions=questions);
    return quiz_view(c, made);
}

impl drop_quiz(course: str, quiz: str) {
    q = quiz_of(course_of(course), quiz);
    if q.finished > 0.0 {
        raise RemoteRejected(detail="A finished quiz stays in your history.");
    }
    remove(q);
}

impl open_quiz(course: str, quiz: str) -> QuizView {
    c = course_of(course);
    return quiz_view(c, quiz_of(c, quiz));
}

impl mark(c: Course, x: Question, given: str) -> Grade {
    if given == "" {
        return Grade(
            score=0.0, feedback="You skipped this one. Read the answer and it will come back soon."
        );
    }
    if x.kind == QuestionKind.CHOICE {
        if given not in x.choices {
            raise RemoteRejected(detail="Pick one of the choices.");
        }
        if given == x.answer {
            return Grade(score=1.0, feedback="That's right.");
        }
        return Grade(score=0.0, feedback="Not quite. The right choice is marked.");
    }
    found = [k for k in concepts_of(c) if jid(k) == x.concept];
    try {
        g = grade_answer(
            x.prompt, x.answer, passages_for(found[0]) if len(found) > 0 else [], given
        );
    } except ByError as e {
        raise RemoteRejected(detail=trouble(e));
    }
    return Grade(score=round(max(0.0, min(1.0, g.score)), 2), feedback=g.feedback.strip());
}

impl answer_question(course: str, quiz: str, number: int, given: str) -> QuizView {
    c = course_of(course);
    q = quiz_of(c, quiz);
    if number < 0 or number >= len(q.questions) {
        raise RemoteRejected(detail="That question does not exist.");
    }
    if len(given) > 4000 {
        raise RemoteRejected(detail="Keep your answer under 4,000 characters.");
    }
    x = q.questions[number];
    if x.score >= 0.0 {
        return quiz_view(c, q);
    }
    g = mark(c, x, given.strip());
    if x.score >= 0.0 {
        return quiz_view(c, q);
    }
    now = time.time();
    x.given = given.strip();
    x.score = g.score;
    x.feedback = g.feedback;
    x.answered = now;
    q.questions = [y for y in q.questions];
    for k in concepts_of(c) {
        if jid(k) == x.concept {
            r = next_review(k.mastery, k.interval, g.score, now);
            (k.mastery, k.interval, k.due) = (r.mastery, r.interval, r.due);
            k.attempts += 1;
            k.reviewed = now;
        }
    }
    if all([y.score >= 0.0 for y in q.questions]) {
        q.finished = now;
        q.score = sum([y.score for y in q.questions]) / len(q.questions);
    }
    return quiz_view(c, q);
}
