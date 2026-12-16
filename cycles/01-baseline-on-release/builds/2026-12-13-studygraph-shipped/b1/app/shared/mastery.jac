enum Level {
    WEAK,
    LEARNING,
    STRONG,
}

def level_of(mastery: float) -> Level;

obj Review {
    has mastery: float,
        box: int,
        days: int;
}

glob STEPS: list[int] = [0, 1, 3, 7, 14, 30, 60];

def after_review(mastery: float, box: int, score: float) -> Review;
