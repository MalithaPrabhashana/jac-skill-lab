impl Calendar.is_working(d: date) -> bool {
    return d.weekday() < 5 and d.isoformat() not in self.holidays;
}

impl Calendar.day(n: int) -> date {
    if not self.days {
        d = self.first;
        while not self.is_working(d) {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    while len(self.days) <= n {
        d = self.days[-1] + timedelta(days=1);
        while not self.is_working(d) {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    return self.days[max(n, 0)];
}

impl calendar_from(start: date, holidays: list[str]) -> Calendar {
    return Calendar(first=start, holidays=set(holidays));
}

impl day_text(d: date) -> str {
    return d.strftime("%a %Y-%m-%d");
}
