impl Calendar.is_working(d: date) -> bool {
    return d.weekday() < 5 and d not in self.holidays;
}

impl Calendar.day(index: int) -> date {
    if index < 0 {
        index = 0;
    }
    if not self.days {
        first = self.start;
        while not self.is_working(first) {
            first = first + timedelta(days=1);
        }
        self.days.append(first);
    }
    while len(self.days) <= index {
        nxt = self.days[-1] + timedelta(days=1);
        while not self.is_working(nxt) {
            nxt = nxt + timedelta(days=1);
        }
        self.days.append(nxt);
    }
    return self.days[index];
}

impl parse_date(text: str) -> date {
    if len(text) != 10 or text[4] != "-" or text[7] != "-" {
        raise ValueError(f"'{text}' is not a date like 2027-01-04");
    }
    try {
        return date.fromisoformat(text);
    } except ValueError {
        raise ValueError(f"'{text}' is not a date like 2027-01-04");
    }
}

impl show_date(d: date) -> str {
    return d.strftime("%a %Y-%m-%d");
}

impl calendar_for(start: str, holidays: list[str]) -> Calendar {
    off: set[date] = set();
    for h in holidays {
        try {
            off.add(parse_date(h));
        } except ValueError {}
    }
    return Calendar(start=parse_date(start), holidays=off);
}
