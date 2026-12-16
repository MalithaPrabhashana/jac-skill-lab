impl band(mastery: float) -> Band {
    if mastery < 0.4 {
        return Band.WEAK;
    }
    if mastery < 0.75 {
        return Band.LEARNING;
    }
    return Band.STRONG;
}

impl reviewed(before: Schedule, score: float, now: float) -> Schedule {
    kept = max(0.0, min(1.0, score));
    mastery = before.mastery * 0.6 + kept * 0.4;
    if kept < PASS {
        return Schedule(mastery=mastery, run=0, interval=1.0, due=now + DAY);
    }
    interval = 1.0;
    if before.run == 1 {
        interval = 3.0;
    } elif before.run > 1 {
        interval = min(LONGEST, before.interval * (1.5 + kept));
    }
    return Schedule(
        mastery=mastery, run=before.run + 1, interval=interval, due=now + interval * DAY
    );
}

impl day_of(at: float, offset: int) -> int {
    return int((at + offset * 60) // DAY);
}

impl streak(days: set[int], today: int) -> int {
    day = today if today in days else today - 1;
    count = 0;
    while day in days {
        count += 1;
        day -= 1;
    }
    return count;
}
