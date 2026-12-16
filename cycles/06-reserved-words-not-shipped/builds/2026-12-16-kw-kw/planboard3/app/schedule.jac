"""Working days and the schedule: the earliest dates of every open item, the longest chain, and what-ifs."""

import from datetime { date, timedelta }

obj Calendar {
    has start: date,
        holidays: set[date] = set(),
        days: list[date] = [];

    def is_working(d: date) -> bool;
    def day(n: int) -> date;
}

obj Slot {
    has item: Item,
        first: int,
        end: int,
        length: int,
        latest_end: int = 0;

    def slack -> int;
    def critical -> bool;
}

obj Schedule {
    has calendar: Calendar,
        slots: list[Slot] = [],
        finish: int = 0;

    def start_date(s: Slot) -> date;
    def end_date(s: Slot) -> date;
    def finish_date -> date;
    def slot_of(it: Item) -> Slot | None;
}

def make_calendar -> Calendar;
def topo_order -> list[Item];
def build_schedule(extra: dict[str, int]) -> Schedule;
def day_text(d: date) -> str;
