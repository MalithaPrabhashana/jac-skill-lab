impl band_of(mastery: float) -> Band {
    if mastery < 0.4 {
        return Band.WEAK;
    }
    if mastery < 0.75 {
        return Band.LEARNING;
    }
    return Band.STRONG;
}

impl next_review(mastery: float, interval: float, score: float, now: float) -> Review {
    grade = max(0.0, min(1.0, score));
    gap = 0.0;
    if grade >= 0.8 {
        if interval < 1.0 {
            gap = 1.0;
        } elif interval < 3.0 {
            gap = 3.0;
        } else {
            gap = min(120.0, interval * 2.0);
        }
    } elif grade >= 0.5 {
        gap = 1.0;
    }
    return Review(mastery=mastery + 0.5 * (grade - mastery), interval=gap, due=now + gap * DAY);
}

impl day_of(moment: float, offset: int) -> int {
    return int((moment + offset * 60) // DAY);
}

impl is_due(due: float, now: float, offset: int) -> bool {
    return day_of(due, offset) <= day_of(now, offset);
}

impl streak_of(days: list[int], today: int) -> int {
    seen = set(days);
    day = today if today in seen else today - 1;
    count = 0;
    while day in seen {
        count += 1;
        day -= 1;
    }
    return count;
}
