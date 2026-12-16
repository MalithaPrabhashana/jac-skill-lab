"""The calendar of working days, and the schedule: when each open item can start and finish, and the longest chain."""
import from datetime { date, timedelta }

obj Calendar {
    has first: date,
        holidays: set[str] = set(),
        days: list[date] = [];

    def is_workday(d: date) -> bool;

    def day(n: int) -> date;
}

obj Slot {
    has item: Item,
        start: int,
        finish: int,
        slack: int = 0;
}

obj Schedule {
    has slots: list[Slot],
        end: int,
        cal: Calendar;
}

def calendar_of(plan: Plan) -> Calendar;

def open_order(plan: Plan) -> list[Item];

def schedule_plan(plan: Plan, extra: dict[str, int]) -> Schedule;

def start_date(sched: Schedule, s: Slot) -> date;

def finish_date(sched: Schedule, s: Slot) -> date;

def end_date(sched: Schedule) -> date;

def critical(s: Slot) -> bool;
