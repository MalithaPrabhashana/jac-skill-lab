impl last_week(course: Course) -> WeekCard | None {
    weeks = [course ->:HasWeek:->];
    return weeks[-1].card if weeks else None;
}

impl day_bars(course: Course, offset: int, now: float) -> list[DayBar] {
    today = day_of(now, offset);
    scores: dict[int, list[float]] = {};
    for q in [course ->:HasQuiz:->] {
        if q.finished > 0.0 {
            scores.setdefault(day_of(q.finished, offset), []).append(quiz_score(q));
        }
    }
    made: list[DayBar] = [];
    for day in range(today - SPAN + 1, today + 1) {
        got = scores.get(day, []);
        made.append(DayBar(day=day, quizzes=len(got), score=sum(got) / len(got) if got else 0.0));
    }
    return made;
}

impl progress_board(course_id: str, offset: int) -> ProgressBoard {
    course = my_course(course_id);
    return ProgressBoard(
        mastery=mastery_of(course),
        streak=my_streak(offset),
        quizzes=len([q for q in [course ->:HasQuiz:->] if q.finished > 0.0]),
        answers=len(answers_in(course)),
        days=day_bars(course, offset, time.time()),
        concepts=[concept_card(c) for c in weakest_first([course ->:HasConcept:->])],
        week=last_week(course),
    );
}

impl standings(course: Course, now: float) -> list[Standing] {
    made: list[Standing] = [];
    for c in weakest_first([course ->:HasConcept:->])[:200] {
        recent = [q.score for q in [c <-:About:<-] if q.answered > now - 7.0 * DAY];
        made.append(
            Standing(
                concept=c.name,
                mastery_percent=round(c.schedule.mastery * 100),
                times_answered=c.attempts,
                answered_this_week=len(recent),
                average_this_week_percent=round(100 * sum(recent) / len(recent)) if recent else 0,
                due_now=c.schedule.due <= now,
            ),
        );
    }
    return made;
}

impl write_week(course_id: str) -> WeekReply {
    course = my_course(course_id);
    now = time.time();
    given = standings(course, now);
    if not given {
        return WeekReply(problem="Add some notes first, so there is something to look back on.");
    }
    try {
        d = look_back(course.name, given);
    } except ByError as e {
        return WeekReply(problem=excuse(e));
    }
    card = WeekCard(
        written=now, headline=d.headline, strong=d.strong, weak=d.weak, next_steps=d.next_steps
    );
    course +>:HasWeek:+> Week(card=card);
    return WeekReply(week=card);
}
