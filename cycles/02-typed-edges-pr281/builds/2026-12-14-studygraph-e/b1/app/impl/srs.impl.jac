impl next_review(
    mastery: float, reviews: int, streak: int, interval: int, score: float, on: str
) -> Review {
    s = min(max(score, 0.0), 1.0);
    new_mastery = round(s * 0.7, 3) if reviews == 0 else round(mastery * 0.6 + s * 0.4, 3);
    new_streak = 0;
    days = 1;
    if s >= 0.6 {
        new_streak = streak + 1;
        if new_streak == 1 {
            days = 1;
        } elif new_streak == 2 {
            days = 3;
        } else {
            days = min(int(round(max(interval, 1) * (1.8 + s))), 60);
        }
    }
    when = datetime.date.fromisoformat(on) + datetime.timedelta(days=days);
    return Review(mastery=new_mastery, streak=new_streak, interval=days, due=when.isoformat());
}

impl is_due_item(item: SrsItem, on: str) -> bool {
    return item.reviews == 0 or item.due == "" or item.due <= on;
}

impl pick_order(items: list[SrsItem], on: str, count: int) -> list[int] {
    due = [i for i in range(len(items)) if is_due_item(items[i], on)];
    due = sorted(
        due,
        key=lambda (i: int) -> tuple[float, int, str] {
            (items[i].mastery, items[i].reviews, items[i].due)
        },
    );
    if len(due) >= count {
        return due[0:count];
    }
    rest = [i for i in range(len(items)) if not is_due_item(items[i], on)];
    rest = sorted(
        rest, key=lambda (i: int) -> tuple[str, float] { (items[i].due, items[i].mastery) }
    );
    return (due + rest)[0:count];
}

impl band_of(mastery: float, reviews: int) -> str {
    if reviews == 0 {
        return "new";
    }
    if mastery < 0.4 {
        return "weak";
    }
    if mastery < 0.75 {
        return "learning";
    }
    return "strong";
}
