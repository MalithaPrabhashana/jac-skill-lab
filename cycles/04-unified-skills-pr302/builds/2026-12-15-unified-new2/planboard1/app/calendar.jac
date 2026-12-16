"""Working days: Monday to Friday, minus a plan's holidays, counted from the project's start."""

import from datetime { date, timedelta }

obj Calendar {
    has first: date,
        holidays: set[str] = set(),
        days: list[date] = [];

    def is_working(d: date) -> bool;

    def day(n: int) -> date;
}

def calendar_from(start: date, holidays: list[str]) -> Calendar;

def day_text(d: date) -> str;
