"""Working days and the schedule: earliest dates, the longest chain, and what a slip does."""
import from datetime { date, timedelta }

obj Calendar {
    has start: date,
        holidays: set[str] = set(),
        days: list[date] = [];

    def is_working(d: date) -> bool;
    def day(n: int) -> date;
}

obj Slot {
    has item: Item,
        length: int,
        early_start: int = 0,
        early_finish: int = 0,
        late_start: int = 0,
        slack: int = 0;

    def critical -> bool;
    def start_day(cal: Calendar) -> date;
    def finish_day(cal: Calendar) -> date;
}

obj Schedule {
    has calendar: Calendar,
        slots: list[Slot] = [],
        end: int = 0;

    def finish_day -> date;
}

def calendar_of(p: Plan) -> Calendar;
def length_of(i: Item, extra: dict[str, int]) -> int;
def open_order(items: list[Item]) -> list[Item];
def make_schedule(p: Plan, items: list[Item], extra: dict[str, int]) -> Schedule;
