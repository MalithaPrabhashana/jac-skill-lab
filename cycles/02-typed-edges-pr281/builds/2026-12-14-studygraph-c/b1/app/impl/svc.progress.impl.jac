impl day_index(ts: float, tz_offset: int) -> int {
    return int((ts - tz_offset * 60) // 86400);
}

impl day_label(index: int) -> tuple[str, str] {
    t = time.gmtime(index * 86400);
    return (time.strftime("%Y-%m-%d", t), time.strftime("%b ", t) + str(t.tm_mday));
}

impl bands_of(concepts: list[Concept]) -> MasteryBands {
    b = MasteryBands();
    for k in concepts {
        if k.reviews == 0 {
            b.fresh += 1;
        } elif k.mastery < 0.4 {
            b.weak += 1;
        } elif k.mastery < 0.75 {
            b.learning += 1;
        } else {
            b.strong += 1;
        }
    }
    return b;
}

impl answered_events(c: Course) -> list[tuple[float, float, str, str]] {
    out: list[tuple[float, float, str, str]] = [];
    for q in [c ->:HasQuiz:->] {
        for s in q.questions {
            if s.answered {
                out.append((s.answered_at or q.created, s.score, q.uid, s.concept_name));
            }
        }
    }
    return out;
}

impl chat_events(c: Course) -> list[tuple[float, str]] {
    chat = [c ->:HasChat:->];
    if len(chat) == 0 {
        return [];
    }
    return [(t.created, t.text) for t in chat[0].turns if t.role == "user"];
}

impl progress(course_id: str, tz_offset: int = 0) -> ProgressView {
    c = find_course(course_id);
    tz = max(-900, min(900, tz_offset));
    t = now();
    today = day_index(t, tz);
    concepts = course_concepts(c);
    courses = sorted([root ->:HasCourse:->], key=lambda (x: Course) -> float { x.created });
    active: set[int] = set();
    for other in courses {
        for e in answered_events(other) {
            active.add(day_index(e[0], tz));
        }
        for ce in chat_events(other) {
            active.add(day_index(ce[0], tz));
        }
    }
    streak = 0;
    d = today if today in active else today - 1;
    while d in active {
        streak += 1;
        d -= 1;
    }
    best = 0;
    for a in active {
        if (a - 1) not in active {
            run = 0;
            while (a + run) in active {
                run += 1;
            }
            best = max(best, run);
        }
    }
    answers = answered_events(c);
    chats = chat_events(c);
    first = today - 29;
    days: list[DayActivity] = [];
    for i in range(30) {
        (key, label) = day_label(first + i);
        days.append(DayActivity(day=key, label=label));
    }
    quiz_days: dict[int, set[str]] = {};
    score_sum: dict[int, float] = {};
    for (ts, score, quiz_id, name) in answers {
        di = day_index(ts, tz) - first;
        if di >= 0 and di < 30 {
            days[di].questions += 1;
            score_sum[di] = score_sum.get(di, 0.0) + score;
            quiz_days.setdefault(di, set()).add(quiz_id);
        }
    }
    for (ts, text) in chats {
        di = day_index(ts, tz) - first;
        if di >= 0 and di < 30 {
            days[di].chats += 1;
        }
    }
    for (di, total) in score_sum.items() {
        days[di].score = round(total / days[di].questions, 3);
        days[di].quizzes = len(quiz_days[di]);
    }
    week = days[23:];
    week_q = sum([x.questions for x in week]);
    week_scores = [e[1] for e in answers if day_index(e[0], tz) > today - 7];
    quizzes = [q for q in [c ->:HasQuiz:->] if len([s for s in q.questions if s.answered]) > 0];
    week_quizzes: set[str] = set();
    for e in answers {
        if day_index(e[0], tz) > today - 7 {
            week_quizzes.add(e[2]);
        }
    }
    ordered = sorted(
        concepts,
        key=lambda (k: Concept) -> tuple[bool, float, str] { (k.reviews == 0, -k.mastery, k.name) },
    );
    return ProgressView(
        course=course_info(c),
        concepts=[concept_info(k) for k in ordered],
        bands=bands_of(concepts),
        courses=[
            CourseMastery(course=course_info(x), bands=bands_of(course_concepts(x)))
            for x in courses
        ],
        days=days,
        streak=streak,
        best_streak=best,
        active_today=today in active,
        quizzes_total=len(quizzes),
        questions_total=len(answers),
        week_quizzes=len(week_quizzes),
        week_questions=week_q,
        week_score=round(sum(week_scores) / len(week_scores), 3) if len(week_scores) > 0 else -1.0,
        summary=c.summary,
        summary_stale=c.summary is None or c.summary.created < t - 7 * 86400,
    );
}

impl weekly_summary(course_id: str, tz_offset: int = 0) -> WeeklySummary {
    c = find_course(course_id);
    concepts = sorted(
        course_concepts(c), key=lambda (k: Concept) -> tuple[float, str] { (k.mastery, k.name) }
    );
    if len(concepts) == 0 {
        raise RemoteRejected(
            detail="Upload and process some notes first, so there is something to summarize."
        );
    }
    t = now();
    lines: list[str] = [];
    for k in concepts[:120] {
        if k.reviews == 0 {
            lines.append(f"- {k.name} ({k.difficulty}): not reviewed yet");
        } else {
            due = "due now" if k.next_review <= t else "not due";
            lines.append(
                f"- {k.name} ({k.difficulty}): mastery {round(k.mastery * 100)}%, {k.reviews} "
                f"reviews, last score {round(k.last_score * 100)}%, {due}",
            );
        }
    }
    since = t - 7 * 86400;
    recent = [e for e in answered_events(c) if e[0] >= since];
    per: dict[str, list[float]] = {};
    for e in recent {
        per.setdefault(e[3], []).append(e[1]);
    }
    act: list[str] = [];
    act.append(
        f"Quizzes taken: {len(set([e[2] for e in recent]))}; questions answered: {len(recent)}."
    );
    if len(recent) > 0 {
        act.append(f"Average score: {round(sum([e[1] for e in recent]) / len(recent) * 100)}%.");
        act.append("Scores per concept this week:");
        for (name, scores) in per.items() {
            act.append(f"- {name}: " + ", ".join([f"{round(x * 100)}%" for x in scores]));
        }
    }
    strong = [k.name for k in concepts if k.reviews > 0 and k.mastery >= 0.6];
    act.append(
        "Concepts that count as strong (mastery 60% or more): "
            + (", ".join(strong) if len(strong) > 0 else "none yet")
            + ".",
    );
    asked = [ce[1] for ce in chat_events(c) if ce[0] >= since];
    act.append(f"Questions asked to the tutor: {len(asked)}.");
    for text in asked[-10:] {
        act.append(f"- {text[:200]}");
    }
    try {
        r = weekly_report(c.name, "\n".join(lines), "\n".join(act));
    } except ByError as err {
        return WeeklySummary(
            created=t, error="The AI could not write your weekly summary. " + ai_reason(err)
        );
    }
    made = WeeklySummary(
        created=t,
        overview=r.overview.strip(),
        strong_areas=[x.strip() for x in r.strong_areas if x.strip() != ""][:4],
        weak_areas=[x.strip() for x in r.weak_areas if x.strip() != ""][:4],
        next_steps=[x.strip() for x in r.next_steps if x.strip() != ""][:5],
    );
    c.summary = made;
    commit();
    return made;
}
