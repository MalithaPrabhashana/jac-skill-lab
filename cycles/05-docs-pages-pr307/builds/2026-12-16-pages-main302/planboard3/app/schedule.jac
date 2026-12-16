"""The schedule: working days, and the earliest start and finish of every open item, with the longest chain marked.

Days are counted as working days from the project start, Monday to Friday less the holidays. An item of d days that
may start on day s takes days s to s+d-1, and an item waiting on it with a gap of g may start on day s+d+g. Done
items count as finished before the start.
"""

import from datetime { date, timedelta }

obj Calendar {
    has start: date,
        holidays: set[date] = set(),
        days: list[date] = [];

    def is_working(d: date) -> bool;
    def day(i: int) -> date;
}

obj Slot {
    has item: Item,
        length: int,
        early_start: int = 0,
        early_finish: int = 0,
        late_start: int = 0,
        late_finish: int = 0;

    def slack -> int;
    def critical -> bool;
}

obj Schedule {
    has slots: list[Slot],
        finish: int,
        cal: Calendar;

    def start_date(s: Slot) -> date;
    def finish_date(s: Slot) -> date;
    def end_date -> date;
}

def calendar -> Calendar;
def schedule(extra: dict[str, int] = {}) -> Schedule;
def what_if(name: str, more: int) -> tuple[Schedule, Schedule];
