impl level_of(mastery: float) -> Level {
    if mastery < 0.4 {
        return Level.WEAK;
    }
    if mastery < 0.75 {
        return Level.LEARNING;
    }
    return Level.STRONG;
}

impl after_review(mastery: float, box: int, score: float) -> Review {
    if score >= 0.8 {
        box_now = min(box + 1, len(STEPS) - 1);
    } elif score >= 0.5 {
        box_now = box;
    } else {
        box_now = 0;
    }
    return Review(mastery=mastery * 0.6 + score * 0.4, box=box_now, days=STEPS[box_now]);
}
