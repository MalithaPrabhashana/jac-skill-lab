impl day_key(ts: float, offset: int) -> str {
    d = datetime.fromtimestamp(ts, timezone.utc) - timedelta(minutes=offset);
    return d.strftime("%Y-%m-%d");
}

impl streaks(days: list[str], today: str, yesterday: str) -> list[int] {
    uniq = sorted(set(days));
    best = 0;
    run = 0;
    prev: datetime | None = None;
    for k in uniq {
        d = datetime.strptime(k, "%Y-%m-%d");
        if prev is not None and (d - prev).days == 1 {
            run += 1;
        } else {
            run = 1;
        }
        best = max(best, run);
        prev = d;
    }
    current = 0;
    if today in uniq or yesterday in uniq {
        cursor = datetime.strptime(today if today in uniq else yesterday, "%Y-%m-%d");
        while cursor.strftime("%Y-%m-%d") in uniq {
            current += 1;
            cursor = cursor - timedelta(days=1);
        }
    }
    return [current, best];
}

impl course_mastery(c: Course) -> CourseMastery {
    ks = course_concepts(c);
    return CourseMastery(
        id=c.id,
        name=c.name,
        mastery=average_mastery(ks),
        concepts=len(ks),
        strong=len([k for k in ks if k.reviews > 0 and band(k.mastery) == "strong"]),
        learning=len([k for k in ks if k.reviews > 0 and band(k.mastery) == "learning"]),
        weak=len([k for k in ks if k.reviews == 0 or band(k.mastery) == "weak"]),
    );
}

impl summary_view(s: Summary) -> WeeklySummaryView {
    return WeeklySummaryView(
        generated=s.generated,
        headline=s.headline,
        strong_areas=s.strong_areas,
        weak_areas=s.weak_areas,
        next_steps=s.next_steps,
    );
}

impl dashboard(course_id: str, tz_offset: int = 0) -> Dashboard {
    c = find_course(course_id);
    t = now();
    stamps = my_activity().stamps;
    quizzes = [q for q in course_quizzes(c) if len([it for it in q.items if it.answered]) > 0];
    active_days = [day_key(s, tz_offset) for s in stamps];
    today = day_key(t, tz_offset);
    yesterday = day_key(t - DAY, tz_offset);
    st = streaks(active_days, today, yesterday);
    days: list[DayCount] = [];
    for back in range(29, -1, -1) {
        key = day_key(t - back * DAY, tz_offset);
        made = [
            q
            for q in quizzes
            if day_key(q.finished_at if q.finished_at > 0 else q.created, tz_offset) == key
        ];
        days.append(
            DayCount(
                day=key,
                quizzes=len(made),
                answers=sum([len([it for it in q.items if it.answered]) for q in made]),
                active=key in active_days,
            ),
        );
    }
    week_ago = t - 7 * DAY;
    ks = sorted(course_concepts(c), key=lambda (k: Concept) -> float { k.mastery });
    s = course_summary(c);
    return Dashboard(
        courses=[course_mastery(x) for x in my_courses()],
        concepts=[concept_info(k) for k in ks],
        streak=st[0],
        best_streak=st[1],
        quizzes_total=len(quizzes),
        quizzes_week=len([q for q in quizzes if q.created >= week_ago]),
        days=days,
        summary=summary_view(s) if s is not None else None,
    );
}

impl generate_summary(course_id: str, tz_offset: int = 0) -> SummaryResult {
    c = find_course(course_id);
    ks = course_concepts(c);
    if len(ks) == 0 {
        return SummaryResult(
            error="Upload notes and take a quiz first, so there is something to summarise."
        );
    }
    t = now();
    week_ago = t - 7 * DAY;
    recent = [q for q in course_quizzes(c) if q.created >= week_ago];
    answered = [it for q in recent for it in q.items if it.answered];
    avg = sum([it.score for it in answered]) / len(answered) if len(answered) > 0 else 0.0;
    active_days = [day_key(s, tz_offset) for s in my_activity().stamps];
    current = streaks(active_days, day_key(t, tz_offset), day_key(t - DAY, tz_offset))[0];
    stats = StudyStats(
        quizzes_this_week=len(recent),
        answers_this_week=len(answered),
        average_score_this_week=round(avg, 2),
        streak_days=current,
        concepts=[
            ConceptStat(name=k.name, mastery=round(k.mastery, 2), reviews=k.reviews)
            for k in ks[:200]
        ],
    );
    try {
        w = weekly_summary(c.name, stats);
    } except ByError as e {
        return SummaryResult(error="Could not write your summary: " + explain(e));
    }
    s = course_summary(c);
    if s is None {
        s = Summary();
        c +>:HasSummary:+> s;
    }
    s.generated = t;
    s.headline = w.headline;
    s.strong_areas = w.strong_areas[:4];
    s.weak_areas = w.weak_areas[:4];
    s.next_steps = w.next_steps[:4];
    return SummaryResult(summary=summary_view(s));
}
