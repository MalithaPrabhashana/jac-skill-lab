impl Calendar.works_on(d: date) -> bool {
    return d.weekday() < 5 and d.isoformat() not in self.closed;
}

impl Calendar.day(n: int) -> date {
    if not self.days {
        d = self.first;
        while not self.works_on(d) {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    while len(self.days) <= n {
        d = self.days[-1] + timedelta(days=1);
        while not self.works_on(d) {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    return self.days[n];
}

impl calendar_of(start: str, holidays: list[str]) -> Calendar {
    return Calendar(first=date.fromisoformat(start), closed=set(holidays));
}

impl shown(d: date) -> str {
    return d.strftime("%a %Y-%m-%d");
}
