"""The calendar of working days, and the earliest schedule of the open items with the longest chain through them."""
import from datetime { date, timedelta }

obj Calendar {
    has first: date,
        holidays: set[date] = set(),
        days: list[date] = [];

    def is_working(d: date) -> bool;

    def day(i: int) -> date;
}

obj Slot {
    has item: Item,
        length: int,
        es: int = 0,
        ef: int = 0,
        ls: int = 0,
        lf: int = 0;

    def slack -> int;

    def critical -> bool;
}

obj Schedule {
    has cal: Calendar,
        slots: list[Slot] = [],
        end: int = 0;

    def starts(s: Slot) -> date;

    def finishes(s: Slot) -> date;

    def finish -> date;

    def slot_of(it: Item) -> Slot | None;
}

def calendar -> Calendar;

def gap_between(waiter: Item, on: Item) -> int;

def open_order(open_items: list[Item]) -> list[Item];

def make_schedule(extra: dict[str, int]) -> Schedule;
