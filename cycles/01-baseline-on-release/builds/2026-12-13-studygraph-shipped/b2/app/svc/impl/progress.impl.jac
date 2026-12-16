impl study_days(offset: int) -> list[int] {
    days: list[int] = [];
    for c in courses() {
        for q in quizzes_of(c) {
            for x in q.questions {
                if x.answered > 0.0 {
                    days.append(day_of(x.answered, offset));
                }
            }
            if q.finished > 0.0 {
                days.append(day_of(q.finished, offset));
            }
        }
    }
    return days;
}

impl day_views(done: list[Quiz], today: int, offset: int) -> list[DayView] {
    made: list[DayView] = [];
    for day in range(today - SPAN + 1, today + 1) {
        scores = [q.score for q in done if day_of(q.finished, offset) == day];
        made.append(
            DayView(
                start=day * DAY - offset * 60.0,
                quizzes=len(scores),
                score=sum(scores) / len(scores) if len(scores) > 0 else 0.0,
            ),
        );
    }
    return made;
}

impl progress_of(course: str, offset: int) -> ProgressView {
    c = course_of(course);
    today = day_of(time.time(), offset);
    done = [q for q in quizzes_of(c) if q.finished > 0.0];
    studied = study_days(offset);
    concepts = concepts_of(c);
    return ProgressView(
        streak=streak_of(studied, today),
        studied_today=today in studied,
        quizzes=len(done),
        mastery=mastery_of(concepts),
        days=day_views(done, today, offset),
        concepts=[concept_view(k) for k in weakest_first(concepts)],
        courses=[course_view(x, offset) for x in courses()],
        summary=c.summary,
    );
}

impl write_summary(course: str, offset: int) -> SummaryView {
    c = course_of(course);
    concepts = weakest_first(concepts_of(c));
    if len([k for k in concepts if k.attempts > 0]) == 0 {
        raise RemoteRejected(
            detail="Take a quiz in this course first, so there is something to sum up."
        );
    }
    now = time.time();
    recent: list[QuizDay] = [];
    for q in quizzes_of(c) {
        if q.finished > now - 7 * DAY {
            recent.append(
                QuizDay(
                    date=time.strftime("%A %d %B", time.gmtime(q.finished + offset * 60)),
                    score_percent=round(q.score * 100),
                    missed=[x.name for x in q.questions if x.score < 0.8],
                ),
            );
        }
    }
    standings = [
        Standing(
            concept=k.name,
            mastery_percent=round(k.mastery * 100),
            level=band_of(k.mastery).name.lower() if k.attempts > 0 else "new, not quizzed yet",
            times_quizzed=k.attempts,
        )
        for k in concepts[:150]
    ];
    links: list[str] = [];
    for k in concepts[:150] {
        for (o, e) in zip([k ->:Linked:->], [edge k ->:Linked:->]) {
            links.append(f"{k.name} {e.relation.name.lower().replace('_', ' ')} {o.name}");
        }
    }
    try {
        r = week_report(c.name, standings, recent, links);
    } except ByError as why {
        raise RemoteRejected(detail=trouble(why));
    }
    made = SummaryView(
        created=now, overview=r.overview, strong=r.strong, weak=r.weak, study_next=r.study_next
    );
    c.summary = made;
    return made;
}
