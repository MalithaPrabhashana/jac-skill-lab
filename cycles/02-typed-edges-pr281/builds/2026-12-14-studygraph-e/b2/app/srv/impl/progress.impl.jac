impl day_key(t: float, offset_min: int) -> str {
    return time.strftime("%Y-%m-%d", time.gmtime(t - float(offset_min) * 60.0));
}

impl day_label(t: float, offset_min: int) -> str {
    return time.strftime("%b %d", time.gmtime(t - float(offset_min) * 60.0));
}

impl done_quizzes(c: Course) -> list[Quiz] {
    return [q for q in [c ->:HasQuiz:->] if q.status == "done" and q.finished > 0.0];
}

impl quiz_score(q: Quiz) -> float {
    answered = [x for x in [q ->:Asks:->] if x.answered];
    return sum([x.score for x in answered]) / len(answered) if answered else 0.0;
}

impl course_progress(c: Course) -> CourseProgress {
    ks = [c ->:HasConcept:->];
    levels = [level_of(k) for k in ks];
    mastery = sum([k.mastery for k in ks]) / len(ks) if ks else 0.0;
    return CourseProgress(
        course_id=jid(c),
        name=c.name,
        mastery=round(mastery, 3),
        concepts=len(ks),
        strong=len([l for l in levels if l == "strong"]),
        learning=len([l for l in levels if l == "learning"]),
        weak=len([l for l in levels if l == "weak"]),
        unseen=len([l for l in levels if l == "new"]),
        quizzes=len(done_quizzes(c)),
    );
}

impl day_num(t: float, offset_min: int) -> int {
    return int((t - float(offset_min) * 60.0) // DAY_SECONDS);
}

impl streaks(days: set[int], today: int) -> list[int] {
    current = 0;
    probe = today if today in days else today - 1;
    while probe in days {
        current += 1;
        probe -= 1;
    }
    best = 0;
    run = 0;
    prev = -10;
    for d in sorted(days) {
        run = run + 1 if d == prev + 1 else 1;
        best = max(best, run);
        prev = d;
    }
    return [current, best];
}

impl progress(course_id: str, tz_offset_min: int = 0) -> ProgressView {
    c = my_course(course_id);
    all_courses = sorted([root --> [?:Course]], key=lambda (x: Course) -> float { x.created });
    active_days: set[int] = set();
    for other in all_courses {
        for q in done_quizzes(other) {
            active_days.add(day_num(q.finished, tz_offset_min));
        }
    }
    mine = done_quizzes(c);
    per_day: dict[str, list[float]] = {};
    for q in mine {
        k = day_key(q.finished, tz_offset_min);
        per_day[k] = per_day.get(k, []) + [quiz_score(q)];
    }
    days: list[DayCount] = [];
    t = now();
    for i in range(29, -1, -1) {
        at = t - float(i) * DAY_SECONDS;
        k = day_key(at, tz_offset_min);
        scores = per_day.get(k, []);
        days.append(
            DayCount(
                day=k,
                label=day_label(at, tz_offset_min),
                quizzes=len(scores),
                average=round(sum(scores) / len(scores), 3) if scores else 0.0,
                active=day_num(at, tz_offset_min) in active_days,
            ),
        );
    }
    s = streaks(active_days, day_num(t, tz_offset_min));
    ks = sorted([k for k in [c ->:HasConcept:->]], key=lambda (k: Concept) -> float { k.mastery });
    concepts = [
        ConceptStatView(
            id=jid(k),
            name=k.name,
            mastery=round(k.mastery, 3),
            reviews=k.reviews,
            level=level_of(k),
            due=k.due,
        )
        for k in ks
    ];
    week_ago = t - 7.0 * DAY_SECONDS;
    return ProgressView(
        courses=[course_progress(x) for x in all_courses],
        concepts=concepts,
        streak=s[0],
        best_streak=s[1],
        days=days,
        total_quizzes=len(mine),
        week_quizzes=len([q for q in mine if q.finished >= week_ago]),
    );
}

impl summary_view(c: Course) -> SummaryView | None {
    if c.summary_json == "" {
        return None;
    }
    d: dict[str, any] = json.loads(c.summary_json);
    return SummaryView(
        overview=str(d.get("overview", "")),
        strong=[str(x) for x in d.get("strong", [])],
        weak=[str(x) for x in d.get("weak", [])],
        next_steps=[str(x) for x in d.get("next_steps", [])],
        generated=c.summary_at,
    );
}

impl get_weekly_summary(course_id: str) -> SummaryView | None {
    return summary_view(my_course(course_id));
}

impl make_weekly_summary(course_id: str, tz_offset_min: int = 0) -> SummaryView {
    c = my_course(course_id);
    ks = [c ->:HasConcept:->];
    if len(ks) == 0 {
        raise RemoteRejected(detail="Upload notes first: a summary needs concepts to talk about.");
    }
    p = progress(course_id, tz_offset_min);
    week_ago = now() - 7.0 * DAY_SECONDS;
    week = [q for q in done_quizzes(c) if q.finished >= week_ago];
    avg = sum([quiz_score(q) for q in week]) / len(week) if week else 0.0;
    stats = [
        ConceptStat(
            name=k.name,
            mastery=round(k.mastery, 2),
            reviews=k.reviews,
            level=level_of(k),
            difficulty=k.difficulty,
        )
        for k in ks
    ][:150];
    try {
        d = weekly_summary(c.name, stats, len(week), round(avg, 2), p.streak);
    } except ByError as e {
        raise RemoteRejected(
            detail="The AI could not write your summary right now ("
                + ai_reason(e)
                + "). Please retry.",
        );
    }
    c.summary_json = json.dumps({
        "overview": d.overview,
        "strong": d.strong,
        "weak": d.weak,
        "next_steps": d.next_steps,
    });
    c.summary_at = now();
    v = summary_view(c);
    if v is None {
        raise RemoteRejected(detail="The summary could not be saved.");
    }
    return v;
}
