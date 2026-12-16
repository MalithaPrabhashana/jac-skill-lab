"""Working days: Monday to Friday, less a plan's holidays, numbered from the first one on or after the start."""
import from datetime { date, timedelta }

obj Calendar {
    has start: date,
        holidays: set[str] = set(),
        days: list[date] = [];

    def is_workday(day: date) -> bool;
    def day(index: int) -> date;
}

def is_date(text: str) -> bool;
def parse_date(text: str) -> date;
