"""Working days: Monday to Friday from the project's start, minus its holidays, counted from 0."""

import from datetime { date, timedelta }

obj WorkCalendar {
    has start: date,
        holidays: set[date] = set(),
        days: list[date] = [];

    def is_workday(d: date) -> bool;

    def day(i: int) -> date;
}

def make_calendar(start: str, holidays: list[str]) -> WorkCalendar;

def show_date(d: date) -> str;
