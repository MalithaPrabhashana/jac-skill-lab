"""The schedule: working days, the earliest start and finish of every open item, and the longest chain.

Days are counted as working-day numbers from the project's first working day, so day 0 is the
first Monday-to-Friday on or after the start date that is not a holiday. An item of length L that
starts on day s works days s to s+L-1, and an item that waits for it with a gap of g can start on
day s+L+g at the earliest. Done items are behind us: what waits for them waits for nothing more."""
import from datetime { date, timedelta }

obj Calendar {
    has start: date,
        holidays: list[date] = [],
        first: date postinit;

    def postinit;
    def day(n: int) -> date;
}

obj Slot {
    has item: Item,
        length: int,
        early_start: int = 0,
        early_end: int = 0,
        late_start: int = 0,
        late_end: int = 0;

    def slack -> int;
    def critical -> bool;
    def first_day(cal: Calendar) -> date;
    def last_day(cal: Calendar) -> date;
}

obj Timeline {
    has calendar: Calendar,
        slots: list[Slot] = [],
        end: int = 0;

    def finish -> date | None;
    def slot_of(it: Item) -> Slot | None;
}

def weekdays_after(day: date, n: int) -> date;

def open_order(plan: Plan) -> list[Item];

def schedule(plan: Plan, extra: dict[str, int]) -> Timeline;
