"""Working days: Monday to Friday minus the plan's holidays, counted from the first working day on or after the start."""
import from datetime { date, timedelta }

obj Calendar {
    has start: date,
        holidays: set[date] = set(),
        days: list[date] = [];

    def is_workday(d: date) -> bool;
    def day(index: int) -> date;
    def finish_of(begin: int, end: int) -> date;
    def label(d: date) -> str;
}
