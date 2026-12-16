impl streaks(days: list[str]) -> tuple[int, int] {
    have = set(days);
    run = 0;
    d = date.today();
    if d.isoformat() not in have {
        d = d - timedelta(days=1);
    }
    while d.isoformat() in have {
        run += 1;
        d = d - timedelta(days=1);
    }
    best = 0;
    cur = 0;
    prev: date | None = None;
    for s in sorted(have) {
        x = date.fromisoformat(s);
        cur = cur + 1 if prev is not None and (x - prev).days == 1 else 1;
        best = max(best, cur);
        prev = x;
    }
    return (run, max(best, run));
}

impl course_days(c: Course, most: int = 30) -> list[DayStat] {
    active = set(active_days());
    quizzes: dict[str, int] = {};
    answers: dict[str, int] = {};
    scores: dict[str, float] = {};
    for q in [c ->:HasQuiz:->] {
        if q.status == "done" {
            day = (q.finished if q.finished != "" else q.made)[:10];
            quizzes[day] = quizzes.get(day, 0) + 1;
        }
        for x in [q ->:Asks:->] {
            if x.answered and x.day != "" {
                answers[x.day] = answers.get(x.day, 0) + 1;
                scores[x.day] = scores.get(x.day, 0.0) + x.score;
            }
        }
    }
    out: list[DayStat] = [];
    start = date.today() - timedelta(days=most - 1);
    for i in range(most) {
        d = (start + timedelta(days=i)).isoformat();
        n = answers.get(d, 0);
        out.append(
            DayStat(
                day=d,
                quizzes=quizzes.get(d, 0),
                answers=n,
                score=round(scores.get(d, 0.0) / n, 3) if n > 0 else 0.0,
                active=d in active,
            ),
        );
    }
    return out;
}

impl latest_report(c: Course) -> Report | None {
    found = sorted([c ->:HasReport:->], key=lambda (r: Report) -> str { r.made }, reverse=True);
    return found[0] if found else None;
}

impl report_view(r: Report) -> WeeklySummary {
    return WeeklySummary(
        made=r.made, overview=r.overview, strong=r.strong, weak=r.weak, next_steps=r.next_steps
    );
}

impl week_stats(c: Course) -> str {
    since = (date.today() - timedelta(days=6)).isoformat();
    lines: list[str] = [f"Today is {today()}."];
    (run, best) = streaks(active_days());
    lines.append(f"Study streak: {run} days (best {best}).");
    week = [q for q in [c ->:HasQuiz:->] if q.status == "done" and q.made[:10] >= since];
    lines.append(f"Quizzes finished in the last 7 days: {len(week)}.");
    for q in sorted(week, key=lambda (q: Quiz) -> str { q.made }) {
        lines.append(f"- Quiz on {q.made[:10]}: average score {round(q.score * 100)}%");
    }
    answered: list[str] = [];
    for q in [c ->:HasQuiz:->] {
        for x in [q ->:Asks:->] {
            if x.answered and x.day >= since {
                found = [x ->:Tests:->];
                if found {
                    answered.append(
                        f"- {found[0].name}: scored {round(x.score * 100)}% on a {x.kind} question"
                    );
                }
            }
        }
    }
    if answered {
        lines.append("Questions answered this week:");
        lines.extend(answered[:60]);
    }
    ks = sorted([c ->:HasConcept:->], key=lambda (k: Concept) -> float { k.mastery });
    lines.append(
        f"Concepts in the course ({len(ks)}), weakest first, with mastery, reviews and next review "
        f"date:",
    );
    for k in ks[:80] {
        seen = "never quizzed"
            if k.reviews == 0
            else f"mastery {round(k.mastery * 100)}%, {k.reviews} reviews";
        lines.append(f"- {k.name} ({k.difficulty}): {seen}, next review {k.due}");
    }
    return "\n".join(lines);
}

impl progress(course_id: str) -> ProgressView {
    c = my_course(course_id);
    ks = sorted([c ->:HasConcept:->], key=lambda (k: Concept) -> float { k.mastery });
    (run, best) = streaks(active_days());
    days = course_days(c);
    since = (date.today() - timedelta(days=6)).isoformat();
    done = [q for q in [c ->:HasQuiz:->] if q.status == "done"];
    seen = [k for k in ks if k.reviews > 0];
    r = latest_report(c);
    return ProgressView(
        course_mastery=course_info(c).mastery,
        concepts=[concept_node(k) for k in ks],
        courses=[
            course_info(x)
            for x in sorted([root --> [?:Course]], key=lambda (x: Course) -> str { x.made })
        ],
        streak=run,
        best_streak=best,
        days=days,
        quizzes_total=len(done),
        quizzes_week=len([q for q in done if q.made[:10] >= since]),
        fresh=len(ks) - len(seen),
        weak=len([k for k in seen if k.mastery < 0.4]),
        learning=len([k for k in seen if k.mastery >= 0.4 and k.mastery < 0.75]),
        strong=len([k for k in seen if k.mastery >= 0.75]),
        summary=report_view(r) if r is not None else None,
    );
}

impl write_summary(course_id: str) -> SummaryResult {
    c = my_course(course_id);
    if len([c ->:HasConcept:->]) == 0 {
        return SummaryResult(
            ok=False,
            error="Add some notes first: the summary is about the concepts in this course.",
            summary=None,
        );
    }
    try {
        s = weekly_summary(c.name, week_stats(c));
    } except ByError as e {
        return SummaryResult(ok=False, error=friendly_error(e), summary=None);
    }
    r = latest_report(c);
    if r is None {
        r = c +>:HasReport:+> Report(made=now_stamp(), overview="");
    }
    r.made = now_stamp();
    r.overview = s.overview.strip();
    r.strong = [x.strip() for x in s.strong if x.strip() != ""][:4];
    r.weak = [x.strip() for x in s.weak if x.strip() != ""][:4];
    r.next_steps = [x.strip() for x in s.next_steps if x.strip() != ""][:5];
    return SummaryResult(ok=True, error="", summary=report_view(r));
}
