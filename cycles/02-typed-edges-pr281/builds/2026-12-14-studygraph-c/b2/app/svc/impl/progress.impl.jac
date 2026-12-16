impl day_number(stamp: float, tz_offset: int) -> int {
    return int((stamp - tz_offset * 60) // DAY);
}

impl day_label(day: int) -> str {
    return time.strftime("%Y-%m-%d", time.gmtime(day * DAY));
}

impl streaks(active: list[int], today: int) -> list[int] {
    seen: dict[int, bool] = {};
    for d in active {
        seen[d] = True;
    }
    current = 0;
    start = today if today in seen else today - 1;
    while start in seen {
        current += 1;
        start -= 1;
    }
    best = 0;
    run = 0;
    last = -10;
    for d in sorted(seen.keys()) {
        run = run + 1 if d == last + 1 else 1;
        best = max(best, run);
        last = d;
    }
    return [current, max(best, current)];
}

impl course_progress(course: Course) -> CourseProgress {
    concepts = course_concepts(course);
    total = 0.0;
    strong = 0;
    learning = 0;
    weak = 0;
    for c in concepts {
        total += c.mastery;
        if c.mastery >= 0.75 {
            strong += 1;
        } elif c.mastery >= 0.4 {
            learning += 1;
        } else {
            weak += 1;
        }
    }
    return CourseProgress(
        id=jid(course),
        name=course.name,
        mastery=round(total / len(concepts), 3) if len(concepts) > 0 else 0.0,
        concepts=len(concepts),
        strong=strong,
        learning=learning,
        weak=weak,
    );
}

impl summary_view(summary: Summary) -> WeeklySummary {
    return WeeklySummary(
        generated=summary.generated,
        overview=summary.overview,
        strong=summary.strong,
        weak=summary.weak,
        next_steps=summary.next_steps,
    );
}

impl latest_summary(course: Course) -> Summary | None {
    found = sorted([course ->:HasSummary:->], key=lambda (s: Summary) -> float { s.generated });
    return found[-1] if len(found) > 0 else None;
}

impl finished_quizzes(course: Course) -> list[Quiz] {
    done = [q for q in [course ->:HasQuiz:->] if q.finished];
    return sorted(done, key=lambda (q: Quiz) -> float { q.finished_at });
}

impl progress(course_id: str, tz_offset: int = 0) -> ProgressView {
    course = my_course(course_id);
    today = day_number(now(), tz_offset);
    active = [day_number(t, tz_offset) for t in profile().activity];
    counts: dict[int, int] = {};
    scores: dict[int, float] = {};
    quizzes = finished_quizzes(course);
    for q in quizzes {
        d = day_number(q.finished_at, tz_offset);
        counts[d] = counts.get(d, 0) + 1;
        scores[d] = scores.get(d, 0.0) + q.score;
        active.append(d);
    }
    seen: dict[int, bool] = {};
    for d in active {
        seen[d] = True;
    }
    days: list[DayCount] = [];
    for d in range(today - SPAN + 1, today + 1) {
        n = counts.get(d, 0);
        days.append(
            DayCount(
                day=day_label(d),
                quizzes=n,
                score=round(scores[d] / n, 3) if n > 0 else 0.0,
                active=d in seen,
            ),
        );
    }
    pair = streaks(active, today);
    week = len([q for q in quizzes if day_number(q.finished_at, tz_offset) > today - 7]);
    concepts = sorted(
        course_concepts(course), key=lambda (c: Concept) -> float { c.mastery * 1000 + c.reviews }
    );
    courses = sorted([root --> [?:Course]], key=lambda (c: Course) -> float { c.created });
    s = latest_summary(course);
    return ProgressView(
        courses=[course_progress(c) for c in courses],
        concepts=[concept_info(c) for c in concepts],
        streak=pair[0],
        best_streak=pair[1],
        days=days,
        total_quizzes=len(quizzes),
        week_quizzes=week,
        summary=summary_view(s) if s is not None else None,
    );
}

impl make_summary(course_id: str, tz_offset: int = 0) -> SummaryResult {
    course = my_course(course_id);
    today = day_number(now(), tz_offset);
    lines: list[str] = [];
    for c in sorted(course_concepts(course), key=lambda (c: Concept) -> float { c.mastery }) {
        due = time.strftime("%Y-%m-%d", time.gmtime(c.next_review)) if c.next_review > 0 else "now";
        lines.append(
            f"{c.name} | {c.difficulty} | {round(c.mastery * 100)}% | {c.reviews} reviews | due "
            f"{due}",
        );
    }
    if len(lines) == 0 {
        return SummaryResult(
            error="Add and process some notes first, so there is something to summarize."
        );
    }
    good = [c.name for c in course_concepts(course) if c.mastery >= 0.6];
    recent: list[str] = [];
    for q in finished_quizzes(course) {
        if day_number(q.finished_at, tz_offset) > today - 7 {
            recent.append(
                f"{day_label(day_number(q.finished_at, tz_offset))}: {round(q.score * 100)}% on "
                f"{len(q.items)} questions",
            );
        }
    }
    active: dict[int, bool] = {};
    for t in profile().activity {
        d = day_number(t, tz_offset);
        if d > today - 7 {
            active[d] = True;
        }
    }
    try {
        week = weekly_summary(course.name, lines[:120], good, recent, len(active));
    } except ByError as e {
        return SummaryResult(
            error=f"Couldn't write your summary: {ai_problem(e)}. Please try again."
        );
    }
    for old in [course ->:HasSummary:->] {
        remove(old);
    }
    s = Summary(
        generated=now(),
        overview=week.overview,
        strong=[item for item in week.strong if any([g.lower() in item.lower() for g in good])][:4],
        weak=week.weak[:4],
        next_steps=week.next_steps[:4],
    );
    course +>:HasSummary:+> s;
    return SummaryResult(summary=summary_view(s));
}
