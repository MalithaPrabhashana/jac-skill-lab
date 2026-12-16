"""Working days and the schedule: earliest dates of every open item, the longest chain, and what a slip moves."""
import from datetime { date, timedelta }

obj Calendar {
    has start: date,
        holidays: set[date] = set(),
        days: list[date] = [];

    def is_working(d: date) -> bool;

    def day(i: int) -> date;
}

obj Slot {
    has it: Item,
        length: int,
        start: int = 0,
        finish: int = 0,
        latest_start: int = 0;

    def slack -> int;

    def shown_start -> int;

    def shown_finish -> int;
}

obj Timeline {
    has cal: Calendar,
        slots: list[Slot] = [],
        end: int = 0;

    def finish_day -> int;
}

def calendar_of(p: Project) -> Calendar;

def open_order(open_items: list[Item]) -> list[Item];

def plan_schedule(extra: dict[str, int]) -> Timeline;
