impl Calendar.is_working(d: date) -> bool {
    return d.weekday() < 5 and d not in self.holidays;
}

impl Calendar.day(index: int) -> date {
    if index < 0 {
        index = 0;
    }
    while len(self.days) <= index {
        d = self.start if not self.days else self.days[-1] + timedelta(days=1);
        while not self.is_working(d) {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    return self.days[index];
}

impl calendar_from(start: str, holidays: list[str]) -> Calendar {
    return Calendar(
        start=date.fromisoformat(start), holidays={date.fromisoformat(h) for h in holidays}
    );
}

impl show_day(d: date) -> str {
    return d.isoformat() + " " + d.strftime("%a");
}
