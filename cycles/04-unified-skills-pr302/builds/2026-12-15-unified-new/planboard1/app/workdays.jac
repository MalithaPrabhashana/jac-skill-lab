"""The working calendar: Monday to Friday, minus holidays, counted in working days from a start date."""

import from datetime { date, timedelta }

obj Calendar {
    has start: date,
        holidays: set[date] = set(),
        days: list[date] = [];

    def day(index: int) -> date;
    def is_working(d: date) -> bool;
}

def calendar_from(start: str, holidays: list[str]) -> Calendar;
def show_day(d: date) -> str;
