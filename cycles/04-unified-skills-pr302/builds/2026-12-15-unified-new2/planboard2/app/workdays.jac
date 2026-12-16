"""Working days: Monday to Friday minus holidays, counted from the project's first working day."""
import from datetime { date, timedelta }

obj Calendar {
    has start: date,
        holidays: set[date] = set(),
        days: list[date] = [];

    def is_working(d: date) -> bool;
    def day(index: int) -> date;
}

def parse_date(text: str) -> date;
def show_date(d: date) -> str;
def calendar_for(start: str, holidays: list[str]) -> Calendar;
