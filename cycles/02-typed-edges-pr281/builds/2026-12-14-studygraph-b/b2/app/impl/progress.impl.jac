impl day_of(ts: float) -> str {
    return datetime.date.fromtimestamp(ts).isoformat();
}

impl streaks(days: list[str]) -> tuple[int, int] {
    have = set(days);
    best = 0;
    run = 0;
    prev: datetime.date | None = None;
    for d in sorted(have) {
        cur = datetime.date.fromisoformat(d);
        if prev is not None and (cur - prev).days == 1 {
            run += 1;
        } else {
            run = 1;
        }
        best = max(best, run);
        prev = cur;
    }
    day = datetime.date.today();
    if day.isoformat() not in have {
        day = day - datetime.timedelta(days=1);
    }
    current = 0;
    while day.isoformat() in have {
        current += 1;
        day = day - datetime.timedelta(days=1);
    }
    return (current, best);
}

impl finished_runs(course: Course) -> list[QuizRun] {
    return [r for r in [course ->:Took:->] if r.finished > 0];
}

impl stat_of(c: Concept) -> ConceptStat {
    return ConceptStat(
        id=jid(c),
        name=c.name,
        mastery=c.mastery,
        reviews=c.reviews,
        difficulty=c.difficulty,
        due=c.due,
    );
}

impl digest_of(course: Course) -> Digest | None {
    found = [course ->:Sums:->];
    return found[0] if len(found) > 0 else None;
}

impl digest_view(d: Digest) -> DigestView {
    return DigestView(
        written=d.written,
        overview=d.overview,
        strong=d.strong,
        weak=d.weak,
        next_steps=d.next_steps,
    );
}

impl forget_digest(course: Course) {
    for d in [course ->:Sums:->] {
        remove(d);
    }
}

impl course_progress(course_id: str) -> ProgressView {
    course = my_course(course_id);
    cs = concepts_of(course);
    stats = sorted(
        [stat_of(c) for c in cs],
        key=lambda (s: ConceptStat) -> float { s.mastery if s.reviews > 0 else 2.0 },
    );
    strong = len([c for c in cs if c.reviews > 0 and c.mastery >= 0.75]);
    learning = len([c for c in cs if c.reviews > 0 and c.mastery >= 0.4 and c.mastery < 0.75]);
    weak = len([c for c in cs if c.reviews > 0 and c.mastery < 0.4]);
    unseen = len([c for c in cs if c.reviews == 0]);
    runs = finished_runs(course);
    active = set(profile().days);
    (streak, best) = streaks(list(active));
    days: list[DayStat] = [];
    base = datetime.date.today();
    for back in range(CHART_DAYS - 1, -1, -1) {
        d = base - datetime.timedelta(days=back);
        key = d.isoformat();
        those = [r for r in runs if day_of(r.finished) == key];
        days.append(
            DayStat(
                day=key,
                label=d.strftime("%b %-d"),
                quizzes=len(those),
                score=sum([r.score for r in those]) / len(those) if len(those) > 0 else 0.0,
                active=key in active,
            ),
        );
    }
    courses = [
        CourseStat(
            id=jid(c),
            name=c.name,
            mastery=course_mastery(c),
            concepts=len(concepts_of(c)),
            quizzes=len(finished_runs(c)),
        )
        for c in my_courses()
    ];
    cutoff = now() - WEEK;
    return ProgressView(
        mastery=course_mastery(course),
        concepts=stats,
        strong=strong,
        learning=learning,
        weak=weak,
        unseen=unseen,
        streak=streak,
        best_streak=best,
        active_days=len(active),
        quizzes=len(runs),
        avg_score=sum([r.score for r in runs]) / len(runs) if len(runs) > 0 else 0.0,
        week_quizzes=len([r for r in runs if r.finished >= cutoff]),
        days=days,
        courses=courses,
    );
}

impl saved_summary(course_id: str) -> DigestView | None {
    d = digest_of(my_course(course_id));
    return digest_view(d) if d is not None else None;
}

impl write_summary(course_id: str) -> DigestView {
    course = my_course(course_id);
    cs = concepts_of(course);
    if len(cs) == 0 {
        raise RemoteRejected(
            detail="Upload and process some notes first: there is nothing to summarise yet."
        );
    }
    cutoff = now() - WEEK;
    week = [r for r in finished_runs(course) if r.finished >= cutoff];
    (streak, best) = streaks(profile().days);
    week_start = day_of(cutoff);
    facts = WeekFacts(
        course=course.name,
        quizzes_this_week=len(week),
        average_score_this_week=round(sum([r.score for r in week]) / len(week), 2)
            if len(week) > 0
            else 0.0,
        study_days_this_week=len([d for d in profile().days if d > week_start]),
        streak_days=streak,
        tutor_questions_this_week=len([
            t
            for t in [course ->:Said:->]
            if t.role == "user" and t.at >= cutoff
        ]),
    );
    records = [
        ConceptRecord(
            name=c.name,
            difficulty=c.difficulty,
            mastery=round(c.mastery, 2),
            reviews=c.reviews,
            last_score=round(c.last_score, 2),
        )
        for c in cs[:250]
    ];
    try {
        made = weekly_summary(facts, records);
    } except ByError as err {
        print("write_summary: AI failed:", err);
        raise RemoteRejected(
            detail="The AI could not write your summary right now. Please try again."
        );
    }
    forget_digest(course);
    d = course +>:Sums:+> Digest(
        written=now(),
        overview=made.overview,
        strong=made.strong[:5],
        weak=made.weak[:5],
        next_steps=made.next_steps[:5],
    );
    commit();
    return digest_view(d);
}
