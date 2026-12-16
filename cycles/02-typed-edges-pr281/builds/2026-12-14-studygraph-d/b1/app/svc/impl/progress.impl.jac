impl day_list(counts: dict[str, list[float]]) -> list[DayStat] {
    today = datetime.date.fromtimestamp(now());
    out: list[DayStat] = [];
    for back in range(WINDOW - 1, -1, -1) {
        day = (today - datetime.timedelta(days=back)).isoformat();
        got = counts.get(day, [0.0, 0.0, 0.0, 0.0]);
        quizzes = int(got[0]);
        questions = int(got[1]);
        out.append(DayStat(
            day=day,
            quizzes=quizzes,
            questions=questions,
            average=round(got[2] / questions, 3) if questions > 0 else 0.0,
            active=got[3] > 0 or quizzes > 0
        ));
    }
    return out;
}

impl overview -> Overview {
    acts = [root --> [?:Activity]];
    active_days: set[str] = set();
    counts: dict[str, list[float]] = {};
    total = 0;
    for a in acts {
        busy = a.quizzes + a.notes + a.chats;
        if busy > 0 {
            active_days.add(a.day);
        }
        counts[a.day] = [float(a.quizzes), float(a.questions), a.score_total, float(busy)];
        total += a.quizzes;
    }
    today = datetime.date.fromtimestamp(now());
    streak = 0;
    cursor = today if today.isoformat() in active_days else today - datetime.timedelta(days=1);
    while cursor.isoformat() in active_days {
        streak += 1;
        cursor = cursor - datetime.timedelta(days=1);
    }
    best = 0;
    run = 0;
    prev: datetime.date | None = None;
    for d in sorted(active_days) {
        cur = datetime.date.fromisoformat(d);
        if prev is not None and (cur - prev).days == 1 {
            run += 1;
        } else {
            run = 1;
        }
        best = max(best, run);
        prev = cur;
    }
    courses = sorted([root --> [?:Course]], key=lambda (c: Course) -> float { c.created });
    return Overview(
        streak=streak,
        best_streak=best,
        studied_today=today.isoformat() in active_days,
        total_quizzes=total,
        days=day_list(counts),
        courses=[course_info(c) for c in courses]
    );
}

impl course_progress(course_id: str) -> CourseProgress {
    course = my_course(course_id);
    concepts = sorted(concepts_of(course), key=lambda (c: Concept) -> float { c.mastery });
    infos = [concept_info(c) for c in concepts];
    quizzes = sorted([q for q in [course --> [?:Quiz]] if q.status == "done"], key=lambda (q: Quiz) -> float { -q.created });
    counts: dict[str, list[float]] = {};
    for q in quizzes {
        day = day_of(q.finished or q.created);
        n = len([q --> [?:Question]]);
        got = counts.get(day, [0.0, 0.0, 0.0, 0.0]);
        counts[day] = [got[0] + 1, got[1] + n, got[2] + q.score * n, 1.0];
    }
    return CourseProgress(
        course=course_info(course),
        concepts=infos,
        weak=len([c for c in infos if c.level == "weak"]),
        learning=len([c for c in infos if c.level == "learning"]),
        strong=len([c for c in infos if c.level == "strong"]),
        quizzes=[QuizSummary(id=jid(q), created=q.created, status=q.status, score=q.score, questions=len([q --> [?:Question]])) for q in quizzes[:20]],
        days=day_list(counts)
    );
}

impl summary_view(s: Summary) -> WeeklySummary {
    return WeeklySummary(headline=s.headline, strong=s.strong, weak=s.weak, next_steps=s.next_steps, generated=s.generated);
}

impl weekly_summary(course_id: str) -> WeeklySummary {
    course = my_course(course_id);
    found = [course --> [?:Summary]];
    if found and now() - found[0].generated < 7 * DAY {
        return summary_view(found[0]);
    }
    return refresh_weekly_summary(course_id);
}

impl refresh_weekly_summary(course_id: str) -> WeeklySummary {
    course = my_course(course_id);
    concepts = concepts_of(course);
    if not concepts {
        return WeeklySummary(error="Upload notes first: the weekly summary needs concepts to report on.");
    }
    since = now() - 7 * DAY;
    recent = [q for q in [course --> [?:Quiz]] if q.status == "done" and q.created >= since];
    questions = 0;
    scored = 0.0;
    days: set[str] = set();
    for q in recent {
        n = len([q --> [?:Question]]);
        questions += n;
        scored += q.score * n;
        days.add(day_of(q.created));
    }
    stats = WeekStats(
        quizzes=len(recent),
        questions=questions,
        average_score=round(scored / questions, 3) if questions else 0.0,
        days_active=len(days)
    );
    detail = [ConceptStat(name=c.name, mastery=round(c.mastery, 2), reviews=c.reviews, last_score=c.last_score) for c in concepts][:80];
    try {
        written = write_weekly(course.name, stats, detail);
    } except ByError as e {
        return WeeklySummary(error="The AI couldn't write your weekly summary right now (" + ai_reason(e) + "). Please retry.");
    }
    found = [course --> [?:Summary]];
    s = found[0] if found else course ++> Summary();
    s.headline = written.headline;
    s.strong = written.strong[:4];
    s.weak = written.weak[:4];
    s.next_steps = written.next_steps[:4];
    s.generated = now();
    return summary_view(s);
}
