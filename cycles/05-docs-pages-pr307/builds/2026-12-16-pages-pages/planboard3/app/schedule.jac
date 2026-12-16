"""The schedule: working days, earliest dates of the open items, the longest chain and what-ifs."""

import from datetime { date, timedelta }

obj Calendar {
    has first: date,
        off: set[str] = set(),
        days: list[date] = [];

    def day(index: int) -> date;
}

obj Slot {
    has item: Item,
        length: int,
        early_start: int = 0,
        early_end: int = 0,
        late_start: int = 0,
        late_end: int = 0;

    def slack -> int;
    def critical -> bool;
    def start_date(cal: Calendar) -> date;
    def finish_date(cal: Calendar) -> date;
}

obj Timeline {
    has slots: list[Slot],
        end: int,
        calendar: Calendar;

    def finish_date -> date;
    def slot_of(called: str) -> Slot | None;
}

def make_calendar -> Calendar;

def timeline(extra: dict[str, int]) -> Timeline;

def parse_what_if(text: str) -> tuple[str, int];
