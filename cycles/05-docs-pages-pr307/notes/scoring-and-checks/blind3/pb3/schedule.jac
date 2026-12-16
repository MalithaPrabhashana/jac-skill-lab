"""Working days and the schedule: each open item's earliest dates, the longest chain, and what a slip moves."""
import from datetime { date, timedelta }

obj Calendar {
    has first: date,
        holidays: set[str],
        days: list[date] = [],
        cursor: date postinit;

    def postinit;

    def day(i: int) -> date;
}

obj Slot {
    has item: Item,
        length: int,
        start: int = 0,
        finish: int = 0,
        slack: int = 0;
}

obj Schedule {
    has calendar: Calendar,
        slots: list[Slot] = [],
        finish: int = 0;
}

def make_calendar(proj: Project) -> Calendar;

def open_order(slots: dict[str, Slot]) -> list[Slot];

def plan_schedule(extra: dict[str, int]) -> Schedule;

def start_date(sched: Schedule, s: Slot) -> date;

def finish_date(sched: Schedule, s: Slot) -> date;

def end_date(sched: Schedule) -> date;

def slot_of(sched: Schedule, called: str) -> Slot | None;
