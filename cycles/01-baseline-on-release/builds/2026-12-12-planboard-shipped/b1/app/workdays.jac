import from datetime { date, timedelta }

obj Calendar {
    has start: date,
        holidays: set[date],
        days: list[date] = [];

    def day(n: int) -> date;
}
