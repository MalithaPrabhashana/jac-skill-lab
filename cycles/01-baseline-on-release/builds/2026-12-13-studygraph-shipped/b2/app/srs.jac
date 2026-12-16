glob DAY: float = 86400.0;

obj Review {
    has mastery: float,
        interval: float,
        due: float;
}

def band_of(mastery: float) -> Band;

def next_review(mastery: float, interval: float, score: float, now: float) -> Review;

def day_of(moment: float, offset: int) -> int;

def is_due(due: float, now: float, offset: int) -> bool;

def streak_of(days: list[int], today: int) -> int;
