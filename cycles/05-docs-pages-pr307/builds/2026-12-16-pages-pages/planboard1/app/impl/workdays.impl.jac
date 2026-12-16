impl Calendar.is_workday(d: date) -> bool {
    return d.weekday() < 5 and d not in self.holidays;
}

impl Calendar.day(index: int) -> date {
    if not self.days {
        d = self.start;
        while not self.is_workday(d) {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    while len(self.days) <= index {
        d = self.days[-1] + timedelta(days=1);
        while not self.is_workday(d) {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    return self.days[max(index, 0)];
}

impl Calendar.finish_of(begin: int, end: int) -> date {
    if end > begin {
        return self.day(end - 1);
    }
    return self.day(begin - 1) if begin > 0 else self.day(0);
}

impl Calendar.label(d: date) -> str {
    return d.strftime("%a %Y-%m-%d");
}
