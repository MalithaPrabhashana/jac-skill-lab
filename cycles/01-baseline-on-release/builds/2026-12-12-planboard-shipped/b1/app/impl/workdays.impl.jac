impl Calendar.day(n: int) -> date {
    while len(self.days) <= n {
        next_day = self.days[-1] + timedelta(days=1) if self.days else self.start;
        while next_day.weekday() > 4 or next_day in self.holidays {
            next_day += timedelta(days=1);
        }
        self.days.append(next_day);
    }
    return self.days[n];
}
