"""The calendar of working days, and the earliest dates, room to slip and finish of every open item."""

import from datetime { date, timedelta }

obj Calendar {
    has first: date,
        off: set[str] = set(),
        days: list[date] = [];

    def day(i: int) -> date;
}

obj Slot {
    has item: Item,
        length: int,
        early: int = 0,
        late: int = 0;

    def finish -> int;

    def room -> int;

    def critical -> bool;
}

obj Schedule {
    has calendar: Calendar,
        slots: list[Slot] = [],
        finish: int = 0;

    def start_of(s: Slot) -> date;

    def end_of(s: Slot) -> date;

    def finish_date -> date;
}

def make_calendar -> Calendar;

def length_of_item(it: Item) -> int;

def plan_schedule(extra: dict[str, int] = {}) -> Schedule;
