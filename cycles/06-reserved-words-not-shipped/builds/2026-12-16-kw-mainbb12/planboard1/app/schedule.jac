"""The working-day calendar, and the earliest dates and the longest chain of the open items."""
import from datetime { date, timedelta }

obj Calendar {
    has first: date,
        holidays: set[str] = set(),
        days: list[date] = [];

    def day(n: int) -> date;
}

obj Slot {
    has item: Item,
        start: int,
        end: int,
        slack: int = 0;

    def last -> int;
    def critical -> bool;
}

obj Schedule {
    has calendar: Calendar,
        slots: list[Slot] = [],
        finish: int = 0;

    def start_of(slot: Slot) -> date;
    def finish_of(slot: Slot) -> date;
    def finish_day -> date;
}

def calendar_of(plan: Plan) -> Calendar;

def open_order(plan: Plan) -> list[Item];

def plan_schedule(plan: Plan, extra: dict[str, int]) -> Schedule;
