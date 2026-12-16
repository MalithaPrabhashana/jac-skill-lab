impl quiz_in(course: Course, id: str) -> Quiz {
    for quiz in [course ->:HasQuiz:->] {
        if jid(quiz) == id {
            return quiz;
        }
    }
    raise RemoteRejected(detail="That quiz isn't in this course any more.");
}

impl question_in(quiz: Quiz, id: str) -> Question {
    for question in [quiz ->:Asks:->] {
        if jid(question) == id {
            return question;
        }
    }
    raise RemoteRejected(detail="That question isn't in this quiz.");
}

impl finished_quizzes(course: Course) -> list[Quiz] {
    return [q for q in [course ->:HasQuiz:->] if q.finished > 0.0];
}

impl open_quiz_of(course: Course) -> Quiz | None {
    for quiz in [course ->:HasQuiz:->] {
        if quiz.finished == 0.0 {
            return quiz;
        }
    }
    return None;
}

impl surroundings(text: str, quote: str, name: str) -> str {
    low = text.lower();
    at = low.find(quote.lower()[:60]) if quote != "" else -1;
    if at < 0 {
        at = low.find(name.lower());
    }
    if at < 0 {
        return "";
    }
    return text[max(0, at - 500):at + 900].strip();
}

impl evidence(concept: Concept) -> str {
    parts = [concept.definition];
    for note in [concept <-:Mentions:<-] {
        for mention in [edge note ->:Mentions:-> concept] {
            parts.append(surroundings(note.text, mention.quote, concept.name) or mention.quote);
        }
    }
    return "\n---\n".join([p for p in parts if p != ""])[:6000];
}

impl question_from(written: WrittenQuestion, brief: QuestionBrief) -> Question | None {
    prompt = written.prompt.strip();
    answer = written.answer.strip();
    choices: list[str] = [];
    if brief.multiple_choice {
        for choice in written.choices {
            if choice.strip() not in choices {
                choices.append(choice.strip());
            }
        }
        if answer not in choices or len(choices) < 3 {
            return None;
        }
        random.shuffle(choices);
    }
    if prompt == "" or answer == "" {
        return None;
    }
    return Question(
        concept=brief.concept,
        prompt=prompt,
        choices=choices,
        answer=answer,
        explanation=written.explanation.strip(),
    );
}

impl question_view(question: Question) -> QuestionView {
    view = QuestionView(
        id=jid(question),
        concept=question.concept,
        prompt=question.prompt,
        choices=question.choices,
        given=question.given,
        answered=question.answered,
    );
    if question.answered {
        view.score = question.score;
        view.answer = question.answer;
        view.right = question.right;
        view.missing = question.missing;
    }
    return view;
}

impl review_next(quiz: Quiz) -> list[ReviewNext] {
    asked = [quiz ->:Asks:-> ->:Tests:->];
    ranked = sorted(
        [c for c in asked if level_of(c.mastery) != Level.STRONG],
        key=lambda (c: Concept) -> float { c.mastery },
    );
    return [ReviewNext(name=c.name, mastery=c.mastery, due=c.due) for c in ranked[:5]];
}

impl quiz_view(quiz: Quiz) -> QuizView {
    return QuizView(
        id=jid(quiz),
        started=quiz.started,
        finished=quiz.finished,
        score=quiz.score,
        questions=[question_view(q) for q in [quiz ->:Asks:->]],
        review_next=review_next(quiz) if quiz.finished > 0.0 else [],
    );
}

impl record_review(question: Question, score: float, right: str, missing: str) {
    question.answered = True;
    question.score = score;
    question.right = right;
    question.missing = missing;
    now = time.time();
    for concept in [question ->:Tests:->] {
        next_review = after_review(concept.mastery, concept.box, score);
        concept.mastery = next_review.mastery;
        concept.box = next_review.box;
        concept.reviews += 1;
        concept.reviewed = now;
        concept.due = now + next_review.days * 86400;
    }
}

impl close_quiz(quiz: Quiz) {
    answered = [q for q in [quiz ->:Asks:->] if q.answered];
    quiz.score = sum([q.score for q in answered]) / len(answered) if answered else 0.0;
    quiz.finished = time.time();
}

impl quiz_home(course_id: str) -> QuizHome {
    course = my_course(course_id);
    concepts = concepts_of(course);
    current = open_quiz_of(course);
    return QuizHome(
        concepts=len(concepts),
        due=len(due_now(course)),
        next_due=min([c.due for c in concepts]) if concepts else 0.0,
        current=quiz_view(current) if current is not None else None,
        past=[
            QuizSummary(
                id=jid(q),
                finished=q.finished,
                score=q.score,
                questions=len([quiz_q for quiz_q in [q ->:Asks:->] if quiz_q.answered]),
            )
            for q in reversed(finished_quizzes(course))
        ],
    );
}

impl start_quiz(course_id: str, ahead: bool = False) -> QuizView {
    course = my_course(course_id);
    current = open_quiz_of(course);
    if current is not None {
        return quiz_view(current);
    }
    pool = concepts_of(course) if ahead else due_now(course);
    if not pool {
        raise RemoteRejected(detail="Nothing is due for review right now.");
    }
    picked = sorted(
        pool, key=lambda (c: Concept) -> tuple[float, float] { (c.mastery, c.due) }
    )[:QUIZ_SIZE];
    briefs = [
        QuestionBrief(concept=c.name, multiple_choice=n % 2 == 0, notes=evidence(c))
        for (n, c) in enumerate(picked)
    ];
    try {
        written = write_questions(briefs);
    } except ByError as e {
        raise RemoteRejected(detail=explain_ai_error(e));
    }
    by_concept = {concept_key(w.concept): w for w in written};
    made: list[tuple[Question, Concept]] = [];
    for (brief, concept) in zip(briefs, picked) {
        draft = by_concept.get(concept_key(brief.concept));
        question = question_from(draft, brief) if draft is not None else None;
        if question is not None {
            made.append((question, concept));
        }
    }
    if not made {
        raise RemoteRejected(detail="The AI's questions didn't come out right. Try again.");
    }
    course = my_course(course_id);
    quiz = course +>:HasQuiz:+> Quiz(started=time.time());
    alive = concepts_of(course);
    for (question, concept) in made {
        if concept in alive {
            quiz +>:Asks:+> question;
            question +>:Tests:+> concept;
        }
    }
    return quiz_view(quiz);
}

impl answer_question(course_id: str, quiz_id: str, question_id: str, given: str) -> QuizView {
    quiz = quiz_in(my_course(course_id), quiz_id);
    question = question_in(quiz, question_id);
    if question.answered {
        return quiz_view(quiz);
    }
    words = given.strip()[:4000];
    question.given = words;
    commit();
    if words == "" {
        (score, right, missing) = (0.0, "", question.explanation);
    } elif question.choices {
        hit = words == question.answer;
        (score, right, missing) = (1.0, question.explanation, "")
            if hit
            else (0.0, "", question.explanation);
    } else {
        tested = [question ->:Tests:->];
        try {
            grade = grade_answer(
                question.prompt,
                question.answer,
                evidence(tested[0]) if tested else question.explanation,
                words,
            );
        } except ByError as e {
            raise RemoteRejected(detail=explain_ai_error(e));
        }
        (score, right, missing) = (
            max(0.0, min(1.0, grade.score)),
            grade.right.strip(),
            grade.missing.strip(),
        );
    }
    with grading {
        if not question.answered {
            record_review(question, score, right, missing);
            if all([q.answered for q in [quiz ->:Asks:->]]) {
                close_quiz(quiz);
            }
        }
    }
    return quiz_view(quiz);
}

impl end_quiz(course_id: str, quiz_id: str) -> QuizView | None {
    quiz = quiz_in(my_course(course_id), quiz_id);
    if quiz.finished == 0.0 {
        for question in [quiz ->:Asks:->] {
            if not question.answered {
                remove(question);
            }
        }
        if not [quiz ->:Asks:->] {
            remove(quiz);
            return None;
        }
        close_quiz(quiz);
    }
    return quiz_view(quiz);
}

impl open_quiz(course_id: str, quiz_id: str) -> QuizView {
    return quiz_view(quiz_in(my_course(course_id), quiz_id));
}
