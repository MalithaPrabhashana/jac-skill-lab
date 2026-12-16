"""Working days: Monday to Friday, less the plan's holidays, counted from the project's start."""

import from datetime { date, timedelta }

obj Calendar {
    has first: date,
        closed: set[str] = set(),
        days: list[date] = [];

    def works_on(d: date) -> bool;

    def day(n: int) -> date;
}

def calendar_of(start: str, holidays: list[str]) -> Calendar;

def shown(d: date) -> str;
