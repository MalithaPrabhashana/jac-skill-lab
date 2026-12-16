"""The schedule: working days, and the earliest start and finish of every open item, with the longest chain marked."""

import from datetime { date, timedelta }

obj Calendar {
    has first: date,
        holidays: set[str],
        days: list[date] = [];

    def day(i: int) -> date;
}

obj Slot {
    has it: Item,
        days: int,
        early_start: int = 0,
        early_finish: int = 0,
        late_start: int = 0,
        late_finish: int = 0;

    def slack -> int;

    def critical -> bool;
}

obj Schedule {
    has cal: Calendar,
        slots: list[Slot],
        finish: int;

    def start_date(s: Slot) -> date;

    def finish_date(s: Slot) -> date;

    def end_date -> date | None;
}

def make_calendar -> Calendar;

def make_schedule(extra: dict[str, int]) -> Schedule;

def topo_order(open_items: list[Item]) -> list[Item];

def parse_slip(spec: str) -> tuple[Item, int];
