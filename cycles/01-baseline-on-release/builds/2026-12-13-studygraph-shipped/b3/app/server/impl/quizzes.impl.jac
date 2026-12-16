impl quiz_in(course: Course, id: str) -> Quiz {
    for q in [course ->:HasQuiz:->] {
        if jid(q) == id {
            return q;
        }
    }
    raise RemoteRejected(detail="That quiz isn't here.");
}

impl open_quiz(course: Course) -> Quiz | None {
    for q in [course ->:HasQuiz:->] {
        if q.finished == 0.0 {
            return q;
        }
    }
    return None;
}

impl question_card(q: Question) -> QuestionCard {
    done = q.answered > 0.0;
    return QuestionCard(
        id=jid(q),
        concept=q.concept,
        kind=q.kind,
        prompt=q.prompt,
        options=q.options,
        answered=done,
        choice=q.choice,
        reply=q.reply,
        score=q.score,
        correct=q.correct if done else -1,
        expected=q.expected if done else "",
        went_right=q.went_right,
        went_missing=q.went_missing,
    );
}

impl quiz_score(quiz: Quiz) -> float {
    scores = [q.score for q in [quiz ->:Asks:->] if q.answered > 0.0];
    return sum(scores) / len(scores) if scores else 0.0;
}

impl quiz_card(quiz: Quiz) -> QuizCard {
    questions = [quiz ->:Asks:->];
    again: list[Concept] = [];
    if quiz.finished > 0.0 {
        for q in questions {
            for c in [q ->:About:->] {
                if q.score < PASS or band(c.schedule.mastery) == Band.WEAK {
                    again.append(c);
                }
            }
        }
    }
    return QuizCard(
        id=jid(quiz),
        started=quiz.started,
        finished=quiz.finished,
        score=quiz_score(quiz),
        questions=[question_card(q) for q in questions if quiz.finished == 0.0 or q.answered > 0.0],
        review_next=[concept_card(c) for c in weakest_first(again)[:5]],
    );
}

impl topics_for(chosen: list[Concept]) -> list[Topic] {
    made: list[Topic] = [];
    for (i, c) in enumerate(chosen) {
        given: list[Passage] = [];
        for n in [c <-:Mentions:<-] {
            given += [Passage(note=0, text=p) for p in pieces(n.text, 700)];
        }
        quoted = [s.passage for s in concept_card(c).sources if s.passage];
        made.append(
            Topic(
                number=i + 1,
                concept=c.name,
                definition=c.definition,
                kind=QuestionKind.CHOICE if i % 2 == 0 else QuestionKind.SHORT,
                passages=quoted + [p.text for p in best(given, c.name + " " + c.definition, 1400)],
            ),
        );
    }
    return made;
}

impl usable(d: Draft, kind: QuestionKind) -> bool {
    if not d.prompt.strip() or not d.expected.strip() {
        return False;
    }
    return kind == QuestionKind.SHORT
        or (
            len(d.options) >= 3
            and len(set(d.options)) == len(d.options)
            and 0 <= d.correct < len(d.options)
        );
}

impl quiz_desk(course_id: str) -> QuizDesk {
    course = my_course(course_id);
    now = time.time();
    concepts = [course ->:HasConcept:->];
    current = open_quiz(course);
    past = [q for q in [course ->:HasQuiz:->] if q.finished > 0.0];
    return QuizDesk(
        concepts=len(concepts),
        due=len(due_in(course, now)),
        next_due=min([c.schedule.due for c in concepts]) if concepts else 0.0,
        current=quiz_card(current) if current is not None else None,
        past=[
            QuizLine(
                id=jid(q),
                finished=q.finished,
                score=quiz_score(q),
                questions=len([a for a in [q ->:Asks:->] if a.answered > 0.0]),
            )
            for q in reversed(past)
        ],
    );
}

impl see_quiz(course_id: str, quiz_id: str) -> QuizCard {
    return quiz_card(quiz_in(my_course(course_id), quiz_id));
}

impl start_quiz(course_id: str, ahead: bool) -> QuizReply {
    course = my_course(course_id);
    current = open_quiz(course);
    if current is not None {
        return QuizReply(quiz=quiz_card(current));
    }
    pool = weakest_first([course ->:HasConcept:->]) if ahead else due_in(course, time.time());
    chosen = pool[:SIZE];
    if not chosen {
        return QuizReply(problem="Nothing is due for review right now.");
    }
    topics = topics_for(chosen);
    try {
        drafts = write_questions(topics);
    } except ByError as e {
        return QuizReply(problem=excuse(e));
    }
    by_number = {d.number: d for d in drafts};
    quiz = Quiz(started=time.time());
    for (t, c) in zip(topics, chosen) {
        d = by_number.get(t.number);
        if d is None or not usable(d, t.kind) {
            continue;
        }
        options: list[str] = [];
        correct = 0;
        if t.kind == QuestionKind.CHOICE {
            right = d.options[d.correct];
            options = d.options[:];
            random.shuffle(options);
            correct = options.index(right);
        }
        q = Question(
            concept=c.name,
            kind=t.kind,
            prompt=d.prompt,
            options=options,
            correct=correct,
            expected=d.expected,
            grounds=t.passages,
        );
        quiz +>:Asks:+> q;
        if [course ->:HasConcept:-> c] {
            q +>:About:+> c;
        }
    }
    if not [quiz ->:Asks:->] {
        return QuizReply(problem="The AI's questions weren't usable this time. Try again.");
    }
    begun = open_quiz(course);
    if begun is not None {
        return QuizReply(quiz=quiz_card(begun));
    }
    course +>:HasQuiz:+> quiz;
    return QuizReply(quiz=quiz_card(quiz));
}

impl answer_question(
    course_id: str, quiz_id: str, question_id: str, choice: int, reply: str
) -> QuizReply {
    quiz = quiz_in(my_course(course_id), quiz_id);
    asked = [q for q in [quiz ->:Asks:->] if jid(q) == question_id];
    if not asked {
        raise RemoteRejected(detail="That question isn't in this quiz.");
    }
    q = asked[0];
    if q.answered > 0.0 or quiz.finished > 0.0 {
        return QuizReply(quiz=quiz_card(quiz));
    }
    said = reply.strip()[:4000];
    grade = Grade(went_right="", went_missing="", score=0.0);
    if q.kind == QuestionKind.CHOICE {
        if not (0 <= choice < len(q.options)) {
            raise RemoteRejected(detail="Choose one of the options.");
        }
        grade.score = 1.0 if choice == q.correct else 0.0;
    } elif not said {
        grade.went_missing = "You skipped this one. Read the model answer, and it will come back "
            "tomorrow.";
    } else {
        try {
            grade = mark(q.prompt, q.expected, q.grounds, said);
        } except ByError as e {
            return QuizReply(problem=excuse(e));
        }
    }
    if q.answered > 0.0 or quiz.finished > 0.0 {
        return QuizReply(quiz=quiz_card(quiz));
    }
    now = time.time();
    q.choice = choice if q.kind == QuestionKind.CHOICE else -1;
    q.reply = said;
    q.score = round(max(0.0, min(1.0, grade.score)), 2);
    q.went_right = grade.went_right;
    q.went_missing = grade.went_missing;
    q.answered = now;
    for c in [q ->:About:->] {
        c.schedule = reviewed(c.schedule, q.score, now);
        c.attempts += 1;
    }
    if not [x for x in [quiz ->:Asks:->] if x.answered == 0.0] {
        quiz.finished = now;
    }
    return QuizReply(quiz=quiz_card(quiz));
}

impl end_quiz(course_id: str, quiz_id: str) -> QuizReply {
    course = my_course(course_id);
    quiz = quiz_in(course, quiz_id);
    if not [q for q in [quiz ->:Asks:->] if q.answered > 0.0] {
        for q in [quiz ->:Asks:->] {
            remove(q);
        }
        remove(quiz);
        return QuizReply();
    }
    if quiz.finished == 0.0 {
        quiz.finished = time.time();
    }
    return QuizReply(quiz=quiz_card(quiz));
}
