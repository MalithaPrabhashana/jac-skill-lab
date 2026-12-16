"""The calendar of working days, and the schedule: each open item's earliest dates, its slack and the finish."""
import from datetime { date, timedelta }

obj Calendar {
    has start: date,
        holidays: set[date] = set(),
        days: list[date] = [];

    def day(index: int) -> date;
}

obj Slot {
    has item: Item,
        length: int,
        begin: int = 0,
        end: int = 0,
        late_end: int = 0;

    def slack -> int;
    def critical -> bool;
}

obj Schedule {
    has calendar: Calendar,
        slots: list[Slot] = [],
        finish: int = 0;

    def start_date(slot: Slot) -> date;
    def finish_date(slot: Slot) -> date;
    def finish_day -> date;
}

def plan_calendar -> Calendar;

def make_schedule(extra: dict[str, int]) -> Schedule;
