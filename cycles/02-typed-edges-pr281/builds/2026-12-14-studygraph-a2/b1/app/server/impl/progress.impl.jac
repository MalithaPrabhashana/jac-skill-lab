impl day_of(ts: float, tz: int) -> int {
    return int((ts + tz * 60) // DAY);
}

impl day_label(d: int) -> str {
    return time.strftime("%b %-d", time.gmtime(d * DAY));
}

impl day_key(d: int) -> str {
    return time.strftime("%Y-%m-%d", time.gmtime(d * DAY));
}

impl mastery_of(c: Course) -> CourseMastery {
    found = concepts_of(c);
    out = CourseMastery(id=jid(c), name=c.name, concepts=len(found), mastery=course_mastery(c));
    for x in found {
        if x.reviews == 0 {
            out.fresh += 1;
        } elif x.mastery >= 0.8 {
            out.strong += 1;
        } elif x.mastery >= 0.5 {
            out.learning += 1;
        } else {
            out.weak += 1;
        }
    }
    return out;
}

impl quiz_time(q: Quiz) -> float {
    times = [it.answered_at for it in q.items if it.answered];
    return min(times) if len(times) > 0 else 0.0;
}

impl activity_days(tz: int) -> set[int] {
    days: set[int] = set();
    for c in my_courses() {
        for q in quizzes_of(c) {
            for it in q.items {
                if it.answered and it.answered_at > 0 {
                    days.add(day_of(it.answered_at, tz));
                }
            }
        }
        for e in chat_of(c).entries {
            if e.role == "user" and e.ts > 0 {
                days.add(day_of(e.ts, tz));
            }
        }
    }
    return days;
}

impl streaks(days: set[int], today: int) -> list[int] {
    current = 0;
    d = today if today in days else today - 1;
    while d in days {
        current += 1;
        d -= 1;
    }
    best = 0;
    for start in days {
        if (start - 1) in days {
            continue;
        }
        run = 0;
        while (start + run) in days {
            run += 1;
        }
        best = max(best, run);
    }
    return [current, best];
}

impl summary_of(c: Course) -> Summary | None {
    for s in [c --> [?:Summary]] {
        return s;
    }
    return None;
}

impl summary_view(s: Summary) -> WeeklySummary {
    return WeeklySummary(
        overview=s.overview,
        strong=list(s.strong),
        weak=list(s.weak),
        next_steps=list(s.next_steps),
        created=s.created,
        quizzes=s.quizzes,
        answers=s.answers,
    );
}

impl progress(course_id: str, tz: int = 0) -> ProgressView {
    c = owned_course(course_id);
    today = day_of(now(), tz);
    first = today - CHART_DAYS + 1;
    counts: dict[int, DayCount] = {};
    for d in range(first, today + 1) {
        counts[d] = DayCount(day=day_key(d), label=day_label(d));
    }
    totals: dict[int, list[float]] = {};
    this_id = jid(c);
    courses: list[CourseMastery] = [];
    quizzes_total = 0;
    quizzes_here = 0;
    answers_here = 0;
    score_sum = 0.0;
    for other in my_courses() {
        courses.append(mastery_of(other));
        ours = jid(other) == this_id;
        for q in quizzes_of(other) {
            started = quiz_time(q);
            if started <= 0 {
                continue;
            }
            quizzes_total += 1;
            answered = [it for it in q.items if it.answered];
            if ours {
                quizzes_here += 1;
                answers_here += len(answered);
                score_sum += sum([it.score for it in answered]);
            }
            d = day_of(started, tz);
            if d in counts {
                if ours {
                    counts[d].mine += 1;
                    if d not in totals {
                        totals[d] = [];
                    }
                    totals[d] = totals[d] + [it.score for it in answered];
                } else {
                    counts[d].other += 1;
                }
            }
        }
    }
    for (d, scores) in totals.items() {
        if len(scores) > 0 {
            counts[d].score = round(sum(scores) / len(scores), 3);
        }
    }
    days = activity_days(tz);
    runs = streaks(days, today);
    found = sorted(
        concepts_of(c),
        key=lambda (x: Concept) -> tuple[bool, float, str] {
            (x.reviews > 0, x.mastery, x.name.lower())
        },
    );
    kept = summary_of(c);
    return ProgressView(
        course=mastery_of(c),
        courses=sorted(courses, key=lambda (m: CourseMastery) -> str { m.name.lower() }),
        concepts=[concept_info(x) for x in found],
        streak=runs[0],
        best_streak=runs[1],
        studied_today=today in days,
        days=[counts[d] for d in range(first, today + 1)],
        quizzes_here=quizzes_here,
        quizzes_total=quizzes_total,
        answers_here=answers_here,
        average_here=round(score_sum / answers_here, 3) if answers_here > 0 else 0.0,
        last_activity=last_activity(c),
        summary=summary_view(kept) if kept is not None else None,
    );
}

impl weekly_summary(course_id: str, refresh: bool = False) -> SummaryResult {
    c = owned_course(course_id);
    kept = summary_of(c);
    if kept is not None and not refresh and now() - kept.created < SUMMARY_AGE {
        return SummaryResult(summary=summary_view(kept));
    }
    found = concepts_of(c);
    if len(found) == 0 {
        return SummaryResult(empty=True);
    }
    since = now() - 7 * DAY;
    stats: list[str] = [];
    for x in sorted(found, key=lambda (y: Concept) -> float { y.mastery }) {
        if x.reviews == 0 {
            stats.append(f"- {x.name} ({x.difficulty}): new, never quizzed");
        } else {
            due = max(0.0, (x.next_review - now()) / DAY);
            stats.append(
                f"- {x.name} ({x.difficulty}): mastery {x.mastery:.2f}, {x.reviews} reviews, last "
                f"score {x.last_score:.2f}, due in {due:.1f} days",
            );
        }
    }
    lines: list[str] = [];
    quizzes = 0;
    answers = 0;
    for q in quizzes_of(c) {
        recent = [it for it in q.items if it.answered and it.answered_at >= since];
        if len(recent) == 0 {
            continue;
        }
        quizzes += 1;
        answers += len(recent);
        day = time.strftime("%a", time.localtime(recent[0].answered_at));
        for it in recent {
            lines.append(f"- {day} quiz, {it.concept}: score {it.score:.2f}");
        }
    }
    asked = [e.text[:200] for e in chat_of(c).entries if e.role == "user" and e.ts >= since];
    for text in asked[-12:] {
        lines.append(f"- asked the tutor: {text}");
    }
    if len(lines) == 0 {
        lines.append("- No quizzes or tutor questions this week.");
    }
    activity = (
        f"{quizzes} quizzes with {answers} answers, {len(asked)} tutor questions.\n"
        + "\n".join(lines[:120])
    );
    try {
        got = weekly_digest(c.name, "\n".join(stats[:150]), activity);
    } except ByError as err {
        return SummaryResult(error=ai_failure(err, "write your weekly summary"));
    }
    if kept is None {
        kept = Summary();
        c ++> kept;
    }
    kept.overview = got.overview;
    kept.strong = list(got.strong)[:4];
    kept.weak = list(got.weak)[:4];
    kept.next_steps = list(got.next_steps)[:5];
    kept.created = now();
    kept.quizzes = quizzes;
    kept.answers = answers;
    return SummaryResult(summary=summary_view(kept));
}

impl last_activity(c: Course) -> float {
    latest = 0.0;
    for q in quizzes_of(c) {
        for it in q.items {
            if it.answered {
                latest = max(latest, it.answered_at);
            }
        }
    }
    for e in chat_of(c).entries {
        if e.role == "user" {
            latest = max(latest, e.ts);
        }
    }
    return latest;
}
