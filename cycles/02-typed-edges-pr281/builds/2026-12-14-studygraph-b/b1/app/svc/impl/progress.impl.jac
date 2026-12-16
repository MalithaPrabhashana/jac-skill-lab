impl day_of(ts: float) -> str {
    return time.strftime("%Y-%m-%d", time.localtime(ts));
}

impl streaks(days: list[str]) -> list[int] {
    have = set(days);
    current = 0;
    t = now();
    if day_of(t) not in have {
        t = t - DAY;
    }
    while day_of(t) in have {
        current += 1;
        t = t - DAY;
    }
    best = 0;
    run = 0;
    previous = "";
    for d in sorted(have) {
        stamp = time.mktime(time.strptime(d, "%Y-%m-%d"));
        if previous != "" and day_of(stamp - DAY) == previous {
            run += 1;
        } else {
            run = 1;
        }
        best = max(best, run);
        previous = d;
    }
    return [current, max(best, current)];
}

impl day_stats(quizzes: list[Quiz], count: int) -> list[DayStat] {
    table: dict[str, DayStat] = {};
    t = now();
    order: list[str] = [];
    for i in range(count - 1, -1, -1) {
        d = day_of(t - i * DAY);
        order.append(d);
        table[d] = DayStat(day=d);
    }
    for q in quizzes {
        answered = [x for x in q.items if x.answered];
        if len(answered) == 0 {
            continue;
        }
        d = day_of(q.finished if q.finished > 0.0 else q.created);
        if d not in table {
            continue;
        }
        s = table[d];
        total = s.score * s.answers + sum([x.score for x in answered]);
        s.quizzes += 1;
        s.answers += len(answered);
        s.score = total / s.answers;
    }
    return [table[d] for d in order];
}

impl summary_of(c: Course) -> SummaryView | None {
    if c.summary_json == "" {
        return None;
    }
    try {
        d = json.loads(c.summary_json);
        return SummaryView(
            headline=str(d.get("headline", "")),
            strong=[str(x) for x in d.get("strong", [])],
            weak=[str(x) for x in d.get("weak", [])],
            next_steps=[str(x) for x in d.get("next_steps", [])],
            generated=c.summary_at,
        );
    } except Exception as err {
        return None;
    }
}

impl progress(course_id: str) -> ProgressView {
    c = my_course(course_id);
    concepts = [c ->:HasConcept:->];
    seen = [k for k in concepts if k.reviews > 0];
    t = now();
    pair = streaks(profile().days);
    quizzes = [q for q in [c ->:HasQuiz:->] if len([x for x in q.items if x.answered]) > 0];
    shown = sorted(
        concepts, key=lambda (k: Concept) -> float { (k.mastery if k.reviews > 0 else 2.0) }
    );
    return ProgressView(
        mastery=sum([k.mastery for k in concepts]) / len(concepts) if concepts else 0.0,
        strong=len([k for k in seen if k.mastery >= 0.75]),
        learning=len([k for k in seen if 0.4 <= k.mastery < 0.75]),
        weak=len([k for k in seen if k.mastery < 0.4]),
        unseen=len(concepts) - len(seen),
        due=len([k for k in concepts if k.due <= t]),
        streak=pair[0],
        best_streak=pair[1],
        quizzes=len(quizzes),
        concepts=[concept_view(k) for k in shown],
        days=day_stats(quizzes, 28),
        summary=summary_of(c),
    );
}

impl weekly_summary(course_id: str) -> SummaryView {
    c = my_course(course_id);
    concepts = [c ->:HasConcept:->];
    if len(concepts) == 0 {
        raise RemoteRejected(detail="Upload notes and take a quiz first, then ask for a summary.");
    }
    week = [q for q in [c ->:HasQuiz:->] if q.created >= now() - 7 * DAY];
    answers = [x for q in week for x in q.items if x.answered];
    stats = [
        ConceptStat(
            name=k.name, mastery=round(k.mastery, 2), reviews=k.reviews, last_score=k.last_score
        )
        for k in concepts[:200]
    ];
    average = sum([x.score for x in answers]) / len(answers) if answers else 0.0;
    try {
        got = summarize_week(
            c.name, stats, len(week), len(answers), round(average, 2), streaks(profile().days)[0]
        );
    } except ByError as err {
        raise RemoteRejected(
            detail="The AI could not write your summary right now. Please try again."
        );
    }
    c.summary_json = json.dumps({
        "headline": got.headline,
        "strong": got.strong,
        "weak": got.weak,
        "next_steps": got.next_steps,
    });
    c.summary_at = now();
    result = summary_of(c);
    if result is None {
        raise RemoteRejected(detail="The summary could not be saved. Please try again.");
    }
    return result;
}

impl overview -> OverviewView {
    courses = my_courses();
    pair = streaks(profile().days);
    quizzes: list[Quiz] = [];
    for c in courses {
        quizzes = quizzes + [
            q
            for q in [c ->:HasQuiz:->]
            if len([x for x in q.items if x.answered]) > 0
        ];
    }
    return OverviewView(
        streak=pair[0],
        best_streak=pair[1],
        studied_today=day_of(now()) in profile().days,
        quizzes=len(quizzes),
        courses=[
            course_view(c)
            for c in sorted(courses, key=lambda (c: Course) -> float { c.created })
        ],
        days=day_stats(quizzes, 28),
    );
}
