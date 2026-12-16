impl Calendar.is_workday(day: date) -> bool {
    return day.weekday() < 5 and day.isoformat() not in self.holidays;
}

impl Calendar.day(index: int) -> date {
    if index < 0 {
        index = 0;
    }
    while len(self.days) <= index {
        next_day = self.start;
        if self.days {
            next_day = self.days[-1] + timedelta(days=1);
        }
        while not self.is_workday(next_day) {
            next_day = next_day + timedelta(days=1);
        }
        self.days.append(next_day);
    }
    return self.days[index];
}

impl is_date(text: str) -> bool {
    try {
        parse_date(text);
    } except ValueError {
        return False;
    }
    return True;
}

impl parse_date(text: str) -> date {
    if len(text) != 10 {
        raise ValueError(f"'{text}' is not a date (YYYY-MM-DD)");
    }
    return date.fromisoformat(text);
}
