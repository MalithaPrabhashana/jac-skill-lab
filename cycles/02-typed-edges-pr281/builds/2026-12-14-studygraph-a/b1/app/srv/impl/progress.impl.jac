impl local_day(iso: str, tz_minutes: int) -> str {
    t = datetime.fromisoformat(iso) - timedelta(minutes=tz_minutes);
    return t.date().isoformat();
}

impl today_local(tz_minutes: int) -> date {
    return (datetime.now(timezone.utc) - timedelta(minutes=tz_minutes)).date();
}

impl all_activity -> list[Activity] {
    found: list[Activity] = [];
    for c in my_courses() {
        for a in [c --> [?:Activity]] {
            found.append(a);
        }
    }
    return found;
}

impl streaks(days: set[str], today: date) -> tuple[int, int] {
    current = 0;
    d = today;
    if d.isoformat() not in days {
        d = d - timedelta(days=1);
    }
    while d.isoformat() in days {
        current += 1;
        d = d - timedelta(days=1);
    }
    best = 0;
    for s in days {
        start = date.fromisoformat(s);
        if (start - timedelta(days=1)).isoformat() in days {
            continue;
        }
        run = 0;
        x = start;
        while x.isoformat() in days {
            run += 1;
            x = x + timedelta(days=1);
        }
        best = max(best, run);
    }
    return (current, best);
}

impl summary_view(s: Summary) -> SummaryView {
    return SummaryView(
        overview=s.overview,
        strong=s.strong,
        weak=s.weak,
        next_steps=s.next_steps,
        generated=s.generated,
    );
}

impl course_progress(course_id: str, tz_minutes: int = 0) -> ProgressReport {
    c = my_course(course_id);
    concepts = sorted(course_concepts(c), key=lambda (k: Concept) -> float { k.mastery });
    now = now_iso();
    total = 0.0;
    for k in concepts {
        total += k.mastery;
    }
    today = today_local(tz_minutes);
    active_days: set[str] = set();
    for a in all_activity() {
        active_days.add(local_day(a.at, tz_minutes));
    }
    (streak, best) = streaks(active_days, today);
    mine = [a for a in [c --> [?:Activity]]];
    by_day: dict[str, list[float]] = {};
    course_days: set[str] = set();
    for a in mine {
        d = local_day(a.at, tz_minutes);
        course_days.add(d);
        if a.kind == "quiz" {
            by_day[d] = by_day.get(d, []) + [a.score];
        }
    }
    days: list[DayStat] = [];
    for back in range(29, -1, -1) {
        d = (today - timedelta(days=back)).isoformat();
        scores = by_day.get(d, []);
        days.append(
            DayStat(
                day=d,
                quizzes=len(scores),
                average=(sum(scores) / len(scores)) if len(scores) > 0 else 0.0,
                active=d in course_days,
            ),
        );
    }
    week = days[-7:];
    week_scores: list[float] = [];
    for wd in week {
        week_scores = week_scores + by_day.get(wd.day, []);
    }
    quizzes_total = 0;
    for v in by_day.values() {
        quizzes_total += len(v);
    }
    courses: list[CourseStat] = [];
    for other in sorted(my_courses(), key=lambda (x: Course) -> str { x.created }) {
        ks = course_concepts(other);
        m = 0.0;
        for k in ks {
            m += k.mastery;
        }
        courses.append(
            CourseStat(
                id=other.id,
                name=other.name,
                mastery=(m / len(ks)) if len(ks) > 0 else 0.0,
                concept_count=len(ks),
            ),
        );
    }
    cached = [s for s in [c --> [?:Summary]]];
    return ProgressReport(
        course=c.name,
        mastery=(total / len(concepts)) if len(concepts) > 0 else 0.0,
        concept_count=len(concepts),
        weak_count=len([k for k in concepts if k.mastery < 0.4]),
        learning_count=len([k for k in concepts if k.mastery >= 0.4 and k.mastery < 0.75]),
        strong_count=len([k for k in concepts if k.mastery >= 0.75]),
        due_count=len([k for k in concepts if is_due(k, now)]),
        streak=streak,
        best_streak=best,
        quizzes_total=quizzes_total,
        quizzes_week=len(week_scores),
        average_week=(sum(week_scores) / len(week_scores)) if len(week_scores) > 0 else 0.0,
        concepts=[
            ConceptStat(
                id=k.id,
                name=k.name,
                mastery=k.mastery,
                reviews=k.reviews,
                next_review=k.next_review,
                difficulty=k.difficulty,
            )
            for k in concepts
        ],
        days=days,
        courses=courses,
        summary=summary_view(cached[0]) if len(cached) > 0 else None,
    );
}

impl make_summary(course_id: str, tz_minutes: int = 0) -> SummaryView {
    c = my_course(course_id);
    concepts = course_concepts(c);
    if len(concepts) == 0 {
        raise RemoteRejected(
            detail="Upload notes first: the summary needs concepts to talk about."
        );
    }
    stats_now = course_progress(course_id, tz_minutes);
    now = now_iso();
    lines = [
        ConceptLine(
            name=k.name,
            mastery=round(k.mastery, 2),
            reviews=k.reviews,
            last_score=k.last_score,
            due=is_due(k, now),
        )
        for k in sorted(concepts, key=lambda (k: Concept) -> float { k.mastery })[:80]
    ];
    stats = StudyStats(
        course=c.name,
        days_active_this_week=len([d for d in stats_now.days[-7:] if d.active]),
        quizzes_this_week=stats_now.quizzes_week,
        average_score_this_week=round(stats_now.average_week, 2),
        streak_days=stats_now.streak,
        concepts=lines,
    );
    try {
        made = weekly_summary(stats);
    } except ByError as failure {
        raise RemoteRejected(
            detail="The AI could not write your summary just now. Try again in a moment."
        );
    }
    for old in [c --> [?:Summary]] {
        del old;
    }
    s = Summary(
        generated=now,
        overview=made.overview,
        strong=made.strong[:5],
        weak=made.weak[:5],
        next_steps=made.next_steps[:5],
    );
    c ++> s;
    return summary_view(s);
}
