import from datetime { date, timedelta }

obj Calendar {
    has start: date,
        holidays: list[date],
        days: list[date] = [];

    def day(at: int) -> date;

    def working(since: date) -> date;
}

obj Slot {
    has item: Item,
        begin: int,
        end: int,
        slack: int = 0;

    def first(calendar: Calendar) -> date;

    def last(calendar: Calendar) -> date;
}

walker Scheduler(Forward) {
    has late: Item | None = None,
        extra: int = 0,
        slots: dict[str, Slot] = {},
        finish: int = 0;

    can place with Item entry;

    can measure with Item exit;
}

obj Schedule {
    has calendar: Calendar,
        slots: list[Slot],
        finish: int;

    def finish_day -> date;
}

def schedule(plan: Plan, late: Item | None = None, extra: int = 0) -> Schedule;
