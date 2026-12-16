"""The schedule: working days, the earliest start and finish of every open item, and the longest chain."""
import from datetime { date, timedelta }

obj Calendar {
    has first: date,
        off: set[str] = set(),
        days: list[date] = [];

    def is_working(d: date) -> bool;
    def day(i: int) -> date;
}

obj Slot {
    has item: Item,
        start: int,
        finish: int,
        slack: int = 0;

    def critical -> bool;
}

obj Schedule {
    has slots: list[Slot],
        end: int,
        cal: Calendar;

    def first_date(slot: Slot) -> date;
    def last_date(slot: Slot) -> date;
    def finish_date -> date;
}

def make_calendar(plan: Plan) -> Calendar;
def wait_order -> list[Item];
def schedule_plan(plan: Plan, extra: dict[str, int]) -> Schedule;
