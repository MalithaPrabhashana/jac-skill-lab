"""The schedule: working days, the earliest start and finish of every open item, and the longest chain."""
import from datetime { date, timedelta }

glob DAY_NAMES: list[str] = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];

obj Calendar {
    has first: date,
        holidays: set[str] = set(),
        days: list[date] = [];

    def is_working(d: date) -> bool;

    def day(k: int) -> date;
}

def show_day(d: date) -> str;

obj Slot {
    has item: Item,
        length: int,
        early_start: int,
        early_end: int,
        late_start: int = 0,
        slack: int = 0;

    def first_day -> int;

    def last_day -> int;
}

obj Schedule {
    has cal: Calendar,
        slots: list[Slot] = [],
        span: int = 0;

    def finish_day -> int;

    def finish -> date;

    def slot(called: str) -> Slot | None;
}

def calendar_of(plan: Plan) -> Calendar;

def schedule(plan: Plan, extra: dict[str, int]) -> Schedule;
