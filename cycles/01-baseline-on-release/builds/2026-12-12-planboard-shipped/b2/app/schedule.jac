import from datetime { date, timedelta }

obj Calendar {
    has holidays: set[date],
        next_day: date,
        days: list[date] = [];

    def day(n: int) -> date;
}

obj Slot {
    has item: Item,
        start: int,
        finish: int,
        room: int = 0;
}

obj Schedule {
    has calendar: Calendar,
        slots: list[Slot],
        finish: int;

    def first_day(slot: Slot) -> date;

    def last_day(slot: Slot) -> date;

    def finish_day -> date;
}

def place(order: list[Item], late: Item | None, extra: int) -> dict[str, Slot];

def measure_room(order: list[Item], slots: dict[str, Slot], finish: int);

def make_schedule(plan: Plan, late: Item | None = None, extra: int = 0) -> Schedule;
