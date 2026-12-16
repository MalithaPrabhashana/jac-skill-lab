"""Working days and the earliest schedule of the open items, with the longest chain marked."""

import from datetime { date, timedelta }

obj Calendar {
    has first: date,
        holidays: set[str],
        days: list[date] = [];

    def is_working(d: date) -> bool;

    def next_working(d: date) -> date;

    def day(i: int) -> date;
}

obj Slot {
    has item: Item,
        length: int,
        start: int,
        finish: int,
        slack: int = 0;

    def critical -> bool;
}

obj Schedule {
    has slots: list[Slot],
        end: int,
        calendar: Calendar;

    def start_date(s: Slot) -> date;

    def finish_date(s: Slot) -> date;

    def end_date -> date;

    def slot_of(name: str) -> Slot | None;
}

def open_order(open_items: list[Item]) -> list[Item];

def make_schedule(extra: dict[str, int]) -> Schedule;
