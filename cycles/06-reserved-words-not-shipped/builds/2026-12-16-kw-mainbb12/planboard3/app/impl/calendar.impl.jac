impl WorkCalendar.is_workday(d: date) -> bool {
    return d.weekday() < 5 and d not in self.holidays;
}

impl WorkCalendar.day(i: int) -> date {
    while len(self.days) <= i {
        d = self.days[-1] + timedelta(days=1) if self.days else self.start;
        while not self.is_workday(d) {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    return self.days[max(i, 0)];
}

impl make_calendar(start: str, holidays: list[str]) -> WorkCalendar {
    return WorkCalendar(
        start=date.fromisoformat(start), holidays={date.fromisoformat(h) for h in holidays}
    );
}

impl show_date(d: date) -> str {
    return d.strftime("%a %Y-%m-%d");
}
