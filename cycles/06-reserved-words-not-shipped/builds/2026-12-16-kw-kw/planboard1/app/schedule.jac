"""The schedule: working days, and the earliest start and finish of every open item."""
import from datetime { date, timedelta }

obj Calendar {
    has start: date,
        holidays: set[str] = set(),
        days: list[date] = [];

    def is_working(d: date) -> bool;
    def day(index: int) -> date;
}

obj Slot {
    has it: Item,
        duration: int,
        early_start: int = 0,
        early_finish: int = 0,
        late_start: int = 0,
        late_finish: int = 0;

    def slack -> int;
    def critical -> bool;
}

obj Schedule {
    has calendar: Calendar,
        slots: list[Slot] = [],
        finish: int = 0;

    def start_date(s: Slot) -> date;
    def finish_date(s: Slot) -> date;
    def project_finish -> date | None;
}

def calendar_of(plan: Plan) -> Calendar;
def duration_of(it: Item) -> int;
def make_schedule(plan: Plan, extra_item: str = "", extra_days: int = 0) -> Schedule;
def day_text(d: date) -> str;
