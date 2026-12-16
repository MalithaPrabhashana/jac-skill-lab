impl study_days -> set[str] {
    days: set[str] = set();
    for course in [root --> [?:Course]] {
        for n in [course --> [?:Note]] {
            days.add(n.created[:10]);
        }
        for r in [course --> [?:QuizRun]] {
            if r.finished and r.finished_at != "" {
                days.add(r.finished_at[:10]);
            }
        }
        for log in [course --> [?:ChatLog]] {
            for m in log.messages {
                if m.role == "user" and m.created != "" {
                    days.add(m.created[:10]);
                }
            }
        }
    }
    return days;
}

impl streaks(days: set[str]) -> tuple[int, int] {
    current = 0;
    day = date.today();
    if day.isoformat() not in days {
        day = day - timedelta(days=1);
    }
    while day.isoformat() in days {
        current += 1;
        day = day - timedelta(days=1);
    }
    best = 0;
    run = 0;
    prev: date | None = None;
    for d in sorted(days) {
        this = date.fromisoformat(d);
        if prev is not None and (this - prev).days == 1 {
            run += 1;
        } else {
            run = 1;
        }
        best = max(best, run);
        prev = this;
    }
    return (current, max(best, current));
}

impl course_mastery(course: Course) -> CourseMastery {
    concepts = course_concepts(course);
    strong = 0;
    learning = 0;
    weak = 0;
    for c in concepts {
        if c.mastery >= 0.75 {
            strong += 1;
        } elif c.mastery >= 0.4 {
            learning += 1;
        } else {
            weak += 1;
        }
    }
    avg = sum([c.mastery for c in concepts]) / len(concepts) if len(concepts) > 0 else 0.0;
    return CourseMastery(
        id=jid(course),
        name=course.name,
        mastery=avg,
        concept_count=len(concepts),
        strong=strong,
        learning=learning,
        weak=weak,
    );
}

impl progress(course_id: str) -> ProgressReport {
    course = owned_course(course_id);
    days = study_days();
    (current, best) = streaks(days);
    week_start = (date.today() - timedelta(days=6)).isoformat();
    month_start = date.today() - timedelta(days=29);
    per_day: dict[str, int] = {};
    total = 0;
    week_count = 0;
    week_score = 0.0;
    for c in [root --> [?:Course]] {
        for r in [c --> [?:QuizRun]] {
            if not r.finished or r.finished_at == "" {
                continue;
            }
            d = r.finished_at[:10];
            per_day[d] = per_day.get(d, 0) + 1;
            total += 1;
            if d >= week_start and jid(c) == course_id {
                week_count += 1;
                week_score += r.score;
            }
        }
    }
    series: list[DayCount] = [];
    for i in range(30) {
        d = (month_start + timedelta(days=i)).isoformat();
        series.append(DayCount(day=d, quizzes=per_day.get(d, 0), studied=d in days));
    }
    concepts = sorted(course_concepts(course), key=lambda (c: Concept) -> float { c.mastery });
    return ProgressReport(
        courses=[course_mastery(c) for c in [root --> [?:Course]]],
        concepts=[concept_info(c) for c in concepts],
        streak=current,
        best_streak=best,
        quizzes_total=total,
        quizzes_week=week_count,
        avg_score_week=week_score / week_count if week_count > 0 else 0.0,
        days=series,
    );
}

impl weekly_summary(course_id: str, refresh: bool) -> WeeklySummary {
    course = owned_course(course_id);
    cached = course.summary;
    if cached is not None and not refresh and cached.generated[:10] == today() {
        return cached;
    }
    concepts = course_concepts(course);
    if len(concepts) == 0 {
        raise RemoteRejected(
            detail="Upload some notes first: the weekly summary needs concepts to report on."
        );
    }
    week_start = (date.today() - timedelta(days=6)).isoformat();
    count = 0;
    score = 0.0;
    for r in [course --> [?:QuizRun]] {
        if r.finished and r.finished_at[:10] >= week_start {
            count += 1;
            score += r.score;
        }
    }
    (current, best) = streaks(study_days());
    stats = WeekStats(
        course=course.name,
        quizzes_this_week=count,
        average_score_this_week=round(score / count, 2) if count > 0 else 0.0,
        study_streak_days=current,
        concepts=[
            ConceptStat(
                name=c.name,
                mastery=round(c.mastery, 2),
                reviews=c.reviews,
                last_score=round(c.last_score, 2),
            )
            for c in concepts[:120]
        ],
    );
    try {
        draft = write_weekly_summary(stats);
    } except ByError as e {
        raise RemoteRejected(detail=friendly_error(e));
    }
    made = WeeklySummary(
        overview=draft.overview,
        strong=draft.strong_areas,
        weak=draft.weak_areas,
        next_steps=draft.next_steps,
        generated=now_iso(),
    );
    course.summary = made;
    return made;
}
