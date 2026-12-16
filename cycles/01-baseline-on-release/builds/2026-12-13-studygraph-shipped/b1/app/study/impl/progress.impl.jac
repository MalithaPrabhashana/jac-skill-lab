impl quiz_days(quizzes: list[Quiz], today: int, offset: int) -> list[QuizDay] {
    scores: dict[int, list[float]] = {};
    for quiz in quizzes {
        scores.setdefault(day_number(quiz.finished, offset), []).append(quiz.score);
    }
    days: list[QuizDay] = [];
    for day in range(today - DAYS_SHOWN + 1, today + 1) {
        of_day = scores.get(day, []);
        days.append(
            QuizDay(
                day=day, quizzes=len(of_day), score=sum(of_day) / len(of_day) if of_day else 0.0
            ),
        );
    }
    return days;
}

impl streak_now(offset: int) -> int {
    days = [
        day_number(quiz.finished, offset)
        for course in my_courses()
        for quiz in finished_quizzes(course)
    ];
    return streak(days, day_number(time.time(), offset));
}

impl summary_of(course: Course) -> SummaryView | None {
    for summary in [course ->:HasSummary:->] {
        return SummaryView(
            written=summary.written,
            strong=summary.strong,
            weak=summary.weak,
            plan=summary.plan,
            newer=len([q for q in finished_quizzes(course) if q.finished > summary.written]),
        );
    }
    return None;
}

impl concept_state(concept: Concept) -> ConceptState {
    return ConceptState(
        name=concept.name,
        mastery=round(concept.mastery * 100),
        level=level_of(concept.mastery).name.lower() if concept.reviews > 0 else "untested",
        due=concept.due <= time.time(),
    );
}

impl week_answers(quizzes: list[Quiz]) -> list[WeekAnswer] {
    return [
        WeekAnswer(concept=q.concept, score=round(q.score, 2), missing=q.missing)
        for quiz in quizzes
        for q in [quiz ->:Asks:->]
    ][-80:];
}

impl my_streak(offset: int) -> int {
    return streak_now(offset);
}

impl course_progress(course_id: str, offset: int) -> ProgressView {
    course = my_course(course_id);
    quizzes = finished_quizzes(course);
    days = quiz_days(quizzes, day_number(time.time(), offset), offset);
    ranked = sorted(concepts_of(course), key=lambda (c: Concept) -> float { c.mastery });
    return ProgressView(
        concepts=[
            ConceptProgress(id=jid(c), name=c.name, mastery=c.mastery, reviews=c.reviews, due=c.due)
            for c in ranked
        ],
        mastery=course_mastery(course),
        due=len(due_now(course)),
        quizzes=len(quizzes),
        streak=streak_now(offset),
        today=days[-1].quizzes > 0,
        days=days,
        summary=summary_of(course),
    );
}

impl write_summary(course_id: str) -> SummaryView {
    course = my_course(course_id);
    quizzes = finished_quizzes(course);
    if not quizzes {
        raise RemoteRejected(detail="Finish a quiz first, so there is something to sum up.");
    }
    now = time.time();
    week = [q for q in quizzes if q.finished > now - 7 * 86400];
    ranked = sorted(concepts_of(course), key=lambda (c: Concept) -> float { c.mastery });
    try {
        written = write_week([concept_state(c) for c in ranked], len(week), week_answers(week));
    } except ByError as e {
        raise RemoteRejected(detail=explain_ai_error(e));
    }
    course = my_course(course_id);
    for old in [course ->:HasSummary:->] {
        remove(old);
    }
    course +>:HasSummary:+> Summary(
        written=now,
        strong=written.strong.strip(),
        weak=written.weak.strip(),
        plan=[p.strip() for p in written.plan if p.strip() != ""],
    );
    fresh = summary_of(course);
    if fresh is None {
        raise RemoteRejected(detail="The summary couldn't be saved. Try again.");
    }
    return fresh;
}
