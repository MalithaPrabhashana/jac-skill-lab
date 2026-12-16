impl streaks(days: list[str]) -> list[int] {
    active = set(days);
    current = 0;
    cursor = date.fromisoformat(today());
    if cursor.isoformat() not in active {
        cursor = cursor - timedelta(days=1);
    }
    while cursor.isoformat() in active {
        current += 1;
        cursor = cursor - timedelta(days=1);
    }
    best = 0;
    run = 0;
    previous: date | None = None;
    for d in sorted(active) {
        day = date.fromisoformat(d);
        if previous is not None and (day - previous).days == 1 {
            run += 1;
        } else {
            run = 1;
        }
        best = max(best, run);
        previous = day;
    }
    return [current, best];
}

impl weekly_view(w: WeeklyNote) -> WeeklyView {
    return WeeklyView(
        generated=w.generated,
        headline=w.headline,
        strong=w.strong,
        weak=w.weak,
        next_steps=w.next_steps,
    );
}

impl finished_quizzes(c: Course) -> list[QuizSession] {
    return [q for q in [c --> [?:QuizSession]] if q.finished != ""];
}

impl course_progress(course_id: str) -> ProgressView {
    c = my_course(course_id);
    concepts = course_concepts(c);
    rows = [
        ConceptMastery(
            id=jid(k),
            name=k.name,
            mastery=round(k.mastery, 3),
            reviews=k.reviews,
            due=k.due,
            difficulty=k.difficulty,
        )
        for k in concepts
    ];
    rows = sorted(rows, key=lambda (r: ConceptMastery) -> float { r.mastery });
    quizzes = finished_quizzes(c);
    profile = my_profile();
    first = date.fromisoformat(days_from_today(-27));
    days: list[DayCount] = [];
    for i in range(28) {
        day = (first + timedelta(days=i)).isoformat();
        those = [q for q in quizzes if local_day(q.finished) == day];
        avg = sum([q.score for q in those]) / len(those) if len(those) > 0 else 0.0;
        days.append(
            DayCount(day=day, quizzes=len(those), score=round(avg, 3), active=day in profile.days)
        );
    }
    week_start = days_from_today(-6);
    week = [q for q in quizzes if local_day(q.finished) >= week_start];
    (current, best) = streaks(profile.days);
    found = [c --> [?:WeeklyNote]];
    return ProgressView(
        course=course_view(c),
        concepts=rows,
        days=days,
        courses=[course_view(x) for x in my_courses()],
        streak=current,
        best_streak=best,
        active_today=today() in profile.days,
        quizzes_total=len(quizzes),
        quizzes_week=len(week),
        week_score=round(sum([q.score for q in week]) / len(week), 3) if len(week) > 0 else 0.0,
        due_now=len([k for k in concepts if is_due(k)]),
        weekly=weekly_view(found[0]) if len(found) > 0 else None,
    );
}

impl weekly_summary(course_id: str, refresh: bool = False) -> WeeklyView {
    c = my_course(course_id);
    found = [c --> [?:WeeklyNote]];
    if len(found) > 0 and not refresh {
        return weekly_view(found[0]);
    }
    concepts = course_concepts(c);
    if len(concepts) == 0 {
        raise RemoteRejected(detail="Upload some notes first, so there is something to summarise.");
    }
    quizzes = finished_quizzes(c);
    week_start = days_from_today(-6);
    week = [q for q in quizzes if local_day(q.finished) >= week_start];
    (current, best) = streaks(my_profile().days);
    stats = WeekStats(
        course=c.name,
        quizzes_this_week=len(week),
        average_score_this_week=round(sum([q.score for q in week]) / len(week), 2)
            if len(week) > 0
            else 0.0,
        study_streak_days=current,
        concepts_due_now=len([k for k in concepts if is_due(k)]),
        concepts=[
            ConceptStat(
                name=k.name,
                mastery=round(k.mastery, 2),
                reviews=k.reviews,
                last_score=round(k.last_score, 2),
                due=k.due,
            )
            for k in concepts
        ][:120],
    );
    try {
        written = weekly_report(stats);
    } except ByError as e {
        raise RemoteRejected(
            detail="The AI could not write your weekly summary right now. " + str(e)
        );
    }
    note = WeeklyNote(
        generated=now_iso(),
        headline=written.headline,
        strong=written.strong_areas,
        weak=written.weak_areas,
        next_steps=written.study_next,
    );
    for old in found {
        remove(old);
    }
    c ++> note;
    return weekly_view(note);
}
