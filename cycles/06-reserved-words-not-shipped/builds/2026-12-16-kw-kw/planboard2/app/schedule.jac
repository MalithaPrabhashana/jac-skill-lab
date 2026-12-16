"""The schedule: working days, and the earliest start, finish and slack of every open item.

Days are counted in working days from day 0, the first working day on or after the project start.
An item that starts on day s and takes n days finishes at the end of day s + n - 1; what waits for
it with a gap of g starts on day s + n + g. A done item holds nothing up but its gap, counted from
day 0. Slack is how many working days an item can slip before the project finish moves.
"""
import from datetime { date, timedelta }

obj Calendar {
    has first: date,
        holidays: set[date] = set(),
        days: list[date] = [];

    def is_working(d: date) -> bool;

    def at(n: int) -> date;
}

obj Slot {
    has item: Item,
        length: int,
        start: int = 0,
        finish: int = 0,
        slack: int = 0;
}

obj Schedule {
    has slots: list[Slot] = [],
        finish: int = 0;

    def slot(called: str) -> Slot | None;
}

def calendar_of(project: Project) -> Calendar;

def length_of(i: Item) -> int;

def open_order(open: list[Item]) -> list[Item];

def make_schedule(extra: dict[str, int]) -> Schedule;
