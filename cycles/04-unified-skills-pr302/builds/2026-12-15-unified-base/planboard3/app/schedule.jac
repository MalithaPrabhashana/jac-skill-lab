"""Working days and the schedule: the earliest dates of every open item, the longest chain, and what a slip moves."""
import from datetime { date, timedelta }

obj Calendar {
    has start: date,
        holidays: set[str],
        days: list[date] = [];

    def working(d: date) -> bool;
    def day(i: int) -> date;
}

obj Slot {
    has it: Item,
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
        calendar: Calendar;

    def slot(called: str) -> Slot | None;
    def start_day(s: Slot) -> date;
    def finish_day(s: Slot) -> date;
    def end_day -> date | None;
}

def plan_calendar -> Calendar;

def length_of(it: Item, extra: dict[str, int]) -> int;

def make_schedule(extra: dict[str, int]) -> Schedule;
