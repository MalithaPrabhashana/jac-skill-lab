"""The calendar of working days and the earliest schedule of the open items, with the longest chain."""
import from datetime { date, timedelta }

obj Calendar {
    has start: date,
        holidays: set[date] = set(),
        days: list[date] = [];

    def is_working(day: date) -> bool;

    def day(index: int) -> date;
}

obj Slot {
    has item: Item,
        days: int,
        early_start: int = 0,
        early_end: int = 0,
        late_end: int = 0,
        slack: int = 0;

    def start_index -> int;

    def finish_index -> int;
}

obj Timeline {
    has calendar: Calendar,
        slots: list[Slot] = [],
        end: int = 0;

    def finish_index -> int;

    def critical -> list[Slot];
}

def build_timeline(plan: Plan, extra: dict[str, int]) -> Timeline;
