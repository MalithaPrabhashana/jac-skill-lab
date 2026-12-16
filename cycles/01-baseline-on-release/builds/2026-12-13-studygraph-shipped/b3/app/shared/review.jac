enum Band {
    WEAK,
    LEARNING,
    STRONG,
}

obj Schedule {
    has mastery: float = 0.0,
        run: int = 0,
        interval: float = 0.0,
        due: float = 0.0;
}

glob DAY: float = 86400.0,
     PASS: float = 0.6,
     LONGEST: float = 120.0;

def band(mastery: float) -> Band;

def reviewed(before: Schedule, score: float, now: float) -> Schedule;

def day_of(at: float, offset: int) -> int;

def streak(days: set[int], today: int) -> int;
