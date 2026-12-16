impl day_of(ts: float, tz_minutes: int) -> str {
    return time.strftime("%Y-%m-%d", time.gmtime(ts - tz_minutes * 60.0));
}

impl standing_of(c: Course) -> CourseStanding {
    cs = course_concepts(c);
    s = CourseStanding(id=jid(c), name=c.name, concepts=len(cs), mastery=course_mastery(c));
    for k in cs {
        if k.reviews == 0 {
            s.unseen += 1;
        } else {
            band = mastery_band(k.mastery);
            if band == "strong" {
                s.strong += 1;
            } elif band == "learning" {
                s.learning += 1;
            } else {
                s.weak += 1;
            }
        }
    }
    return s;
}

impl course_activity(c: Course, tz_minutes: int) -> set[str] {
    days: set[str] = set();
    for n in course_notes(c) {
        if n.created > 0.0 {
            days.add(day_of(n.created, tz_minutes));
        }
    }
    for k in course_concepts(c) {
        if k.last_reviewed > 0.0 {
            days.add(day_of(k.last_reviewed, tz_minutes));
        }
    }
    for q in [c --> [?:QuizSession]] {
        if q.finished and q.finished_at > 0.0 {
            days.add(day_of(q.finished_at, tz_minutes));
        }
    }
    for log in [c --> [?:ChatLog]] {
        for t in log.turns {
            if t.role == "user" and t.created > 0.0 {
                days.add(day_of(t.created, tz_minutes));
            }
        }
    }
    return days;
}

impl run_lengths(days: set[str], today: str) -> tuple[int, int] {
    if len(days) == 0 {
        return (0, 0);
    }
    ords = sorted([datetime.date.fromisoformat(d).toordinal() for d in days]);
    best = 1;
    run = 1;
    for i in range(1, len(ords)) {
        if ords[i] == ords[i - 1] + 1 {
            run += 1;
        } else {
            run = 1;
        }
        best = max(best, run);
    }
    have = set(ords);
    t = datetime.date.fromisoformat(today).toordinal();
    if t not in have {
        t -= 1;
    }
    current = 0;
    while t in have {
        current += 1;
        t -= 1;
    }
    return (current, best);
}

impl basis_of(c: Course) -> str {
    cs = course_concepts(c);
    reviews = sum([k.reviews for k in cs]);
    return f"{len(cs)}:{reviews}:{len(course_notes(c))}";
}

impl report_of(c: Course) -> WeeklyReport | None {
    found = [c --> [?:WeeklyReport]];
    return found[0] if len(found) > 0 else None;
}

impl summary_of(c: Course, r: WeeklyReport) -> WeeklySummary {
    old = time.time() - r.created > 7.0 * DAY;
    return WeeklySummary(
        overview=r.overview,
        strong=r.strong,
        weak=r.weak,
        next_steps=r.next_steps,
        created=r.created,
        outdated=old or r.basis != basis_of(c),
    );
}

impl get_progress(course_id: str, tz_minutes: int = 0) -> ProgressView {
    c = owned_course(course_id);
    now = time.time();
    today = day_of(now, tz_minutes);
    every: set[str] = set();
    standings: list[CourseStanding] = [];
    for other in [root --> [?:Course]] {
        every = every | course_activity(other, tz_minutes);
        standings.append(standing_of(other));
    }
    (streak, best) = run_lengths(every, today);
    concepts = sorted(
        [concept_info(k) for k in course_concepts(c)],
        key=lambda (k: ConceptInfo) -> tuple[float, str] { (k.mastery, k.name.lower()) },
    );
    done = [q for q in [c --> [?:QuizSession]] if q.finished];
    counts: dict[str, DayCount] = {};
    for i in range(CHART_DAYS) {
        d = day_of(now - (CHART_DAYS - 1 - i) * DAY, tz_minutes);
        counts[d] = DayCount(day=d);
    }
    scores: list[float] = [];
    week = 0;
    for q in done {
        scores.append(q.score);
        if now - q.finished_at <= 7.0 * DAY {
            week += 1;
        }
        d = day_of(q.finished_at, tz_minutes);
        if d in counts {
            slot = counts[d];
            answered = len([it for it in q.items if it.answered]);
            slot.score = (slot.score * slot.quizzes + q.score) / (slot.quizzes + 1);
            slot.quizzes += 1;
            slot.questions += answered;
        }
    }
    recent = sorted([d for d in every if d >= day_of(now - 34.0 * DAY, tz_minutes)]);
    r = report_of(c);
    return ProgressView(
        course=standing_of(c),
        courses=standings,
        concepts=concepts,
        streak=streak,
        best_streak=best,
        studied_today=today in every,
        active_days=recent,
        days=[counts[k] for k in sorted(counts.keys())],
        quizzes_total=len(done),
        quizzes_week=week,
        average_score=(sum(scores) / len(scores)) if len(scores) > 0 else 0.0,
        summary=summary_of(c, r) if r is not None else None,
    );
}

impl write_weekly_summary(course_id: str) -> WeeklySummary {
    c = owned_course(course_id);
    cs = course_concepts(c);
    if len(cs) == 0 {
        raise RemoteRejected(
            detail="Add and process some notes first, so there is something to summarise."
        );
    }
    now = time.time();
    since = now - 7.0 * DAY;
    week_scores: dict[str, list[float]] = {};
    quizzes = 0;
    questions = 0;
    total = 0.0;
    for q in [c --> [?:QuizSession]] {
        if q.created < since and q.finished_at < since {
            continue;
        }
        if q.finished {
            quizzes += 1;
        }
        for it in q.items {
            if it.answered {
                questions += 1;
                total += it.score;
                week_scores.setdefault(it.concept_id, []).append(round(it.score, 2));
            }
        }
    }
    asked = 0;
    for log in [c --> [?:ChatLog]] {
        asked += len([t for t in log.turns if t.role == "user" and t.created >= since]);
    }
    days: set[str] = course_activity(c, 0);
    week_days = len([d for d in days if d >= day_of(since, 0)]);
    standings = [
        ConceptStanding(
            name=k.name,
            difficulty=k.difficulty,
            mastery=round(k.mastery, 2),
            band=mastery_band(k.mastery) if k.reviews > 0 else "not quizzed",
            reviews=k.reviews,
            week_scores=week_scores.get(jid(k), []),
        )
        for k in sorted(cs, key=lambda (k: Concept) -> float { k.mastery })[0:60]
    ];
    activity = WeekActivity(
        days_studied=week_days,
        quizzes=quizzes,
        questions=questions,
        average_score=round(total / questions, 2) if questions > 0 else 0.0,
        notes_added=[n.title for n in course_notes(c) if n.created >= since],
        tutor_questions=asked,
    );
    try {
        s = weekly_summary(c.name, standings, activity);
    } except Exception as e {
        raise RemoteRejected(
            detail=f"The AI could not write your weekly summary: {ai_problem(e)}. Please try again."
        );
    }
    for old in [c --> [?:WeeklyReport]] {
        remove(old);
    }
    r = WeeklyReport(
        overview=s.overview.strip(),
        strong=[x.strip() for x in s.strong if x.strip() != ""][0:4],
        weak=[x.strip() for x in s.weak if x.strip() != ""][0:4],
        next_steps=[x.strip() for x in s.next_steps if x.strip() != ""][0:4],
        created=now,
        basis=basis_of(c),
    );
    c ++> r;
    return summary_of(c, r);
}
