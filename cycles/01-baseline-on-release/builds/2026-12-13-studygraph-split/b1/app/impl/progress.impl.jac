impl study_streak -> StreakInfo {
    return streak_info();
}

impl course_progress(course_id: str) -> CourseProgress {
    c = find_course(course_id);
    concepts = sorted(course_concepts(c), key=lambda (k: Concept) -> float { weakness(k) });
    infos = [concept_info(k) for k in concepts];
    new_count = len([k for k in concepts if k.reviews == 0]);
    weak = len([k for k in concepts if k.reviews > 0 and k.mastery < 0.4]);
    learning = len([
        k
        for k in concepts
        if k.reviews > 0 and k.mastery >= 0.4 and k.mastery < 0.75
    ]);
    strong = len([k for k in concepts if k.reviews > 0 and k.mastery >= 0.75]);
    found = [root --> [?:Profile]];
    active_days: list[str] = found[0].days if len(found) > 0 else [];
    by_day: dict[str, DayStat] = {};
    order: list[str] = [];
    today_d = datetime.date.today();
    for i in range(27, -1, -1) {
        d = (today_d - datetime.timedelta(days=i)).isoformat();
        by_day[d] = DayStat(day=d, active=d in active_days);
        order.append(d);
    }
    sums: dict[str, float] = {};
    total = 0;
    for q in [c ->:HasQuiz:->] {
        if q.finished == 0.0 and len(q.grades) == 0 {
            continue;
        }
        total += 1 if q.finished > 0.0 else 0;
        when = q.finished if q.finished > 0.0 else q.created;
        d = datetime.date.fromtimestamp(when).isoformat();
        if d in by_day {
            st = by_day[d];
            if q.finished > 0.0 {
                st.quizzes += 1;
            }
            st.answers += len(q.grades);
            for g in q.grades {
                sums[d] = sums.get(d, 0.0) + g.score;
            }
        }
    }
    for d in order {
        st = by_day[d];
        if st.answers > 0 {
            st.avg_score = round(sums.get(d, 0.0) / st.answers, 3);
        }
    }
    courses = sorted(my_courses(), key=lambda (x: Course) -> float { x.created });
    return CourseProgress(
        course=course_info(c),
        concepts=infos,
        new_count=new_count,
        weak_count=weak,
        learning_count=learning,
        strong_count=strong,
        streak=streak_info(),
        days=[by_day[d] for d in order],
        total_quizzes=total,
        all_courses=[course_info(x) for x in courses],
    );
}

impl weekly_summary(course_id: str, refresh: bool = False) -> WeeklySummary {
    c = find_course(course_id);
    found = [c ->:HasReport:->];
    t = now();
    if len(found) > 0 and not refresh and t - found[0].generated < 7 * 86400.0 {
        r = found[0];
        return WeeklySummary(
            summary=r.summary,
            strong=r.strong,
            weak=r.weak,
            next_steps=r.next_steps,
            generated=iso(r.generated),
        );
    }
    concepts = course_concepts(c);
    if len(concepts) == 0 {
        return WeeklySummary(
            error="Upload notes first: the summary is written from your concepts and quiz results."
        );
    }
    stats = [
        ConceptStat(
            name=k.name,
            mastery=round(k.mastery, 2),
            reviews=k.reviews,
            last_score=k.last_score,
            difficulty=k.difficulty,
        )
        for k in sorted(concepts, key=lambda (k: Concept) -> float { weakness(k) })[:80]
    ];
    week_ago = t - 7 * 86400.0;
    quizzes: list[QuizStat] = [];
    for q in [c ->:HasQuiz:->] {
        if q.finished >= week_ago and len(q.grades) > 0 {
            total = 0.0;
            for g in q.grades {
                total += g.score;
            }
            quizzes.append(
                QuizStat(
                    day=datetime.date.fromtimestamp(q.finished).isoformat(),
                    score=round(total / len(q.grades), 2),
                    questions=len(q.grades),
                ),
            );
        }
    }
    profile = [root --> [?:Profile]];
    study_days = 0;
    if len(profile) > 0 {
        cutoff = (datetime.date.today() - datetime.timedelta(days=6)).isoformat();
        study_days = len([d for d in profile[0].days if d >= cutoff]);
    }
    review: WeeklyReview | None = None;
    try {
        review = weekly_review(c.name, stats, quizzes, study_days);
    } except ByError as e {
        return WeeklySummary(error="The AI could not write your summary: " + ai_error(e));
    }
    if review is None {
        return WeeklySummary(error="The AI gave no summary. Please try again.");
    }
    rv: WeeklyReview = review;
    rep: WeeklyReport | None = None;
    if len(found) > 0 {
        rep = found[0];
    } else {
        rep = WeeklyReport();
        c +>:HasReport:+> rep;
    }
    rp: WeeklyReport = rep;
    rp.generated = t;
    rp.summary = rv.summary;
    rp.strong = rv.strong_areas;
    rp.weak = rv.weak_areas;
    rp.next_steps = rv.next_steps;
    return WeeklySummary(
        summary=rp.summary,
        strong=rp.strong,
        weak=rp.weak,
        next_steps=rp.next_steps,
        generated=iso(t),
    );
}
