"""Working days and the schedule: earliest start and finish of each open item, the finish date and the longest chain."""
import from datetime { date, timedelta }

obj Calendar {
    has start: date,
        holidays: set[str] = set(),
        days: list[date] = [];

    def is_workday(d: date) -> bool;

    def day(i: int) -> date;
}

obj Slot {
    has item: Item,
        days: int,
        early_start: int = 0,
        early_finish: int = 0,
        late_finish: int = 0,
        slack: int = 0;

    def critical -> bool;
}

obj Schedule {
    has calendar: Calendar,
        slots: list[Slot] = [],
        finish: int = 0;

    def first_date(s: Slot) -> date;

    def last_date(s: Slot) -> date;

    def finish_date -> date;
}

def calendar_of(b: Board) -> Calendar;

def open_loop(b: Board, stuck: list[Item]) -> list[str];

def plan_schedule(b: Board, extra: dict[str, int] = {}) -> Schedule;
