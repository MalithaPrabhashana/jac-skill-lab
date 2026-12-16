"""The earliest schedule of the open items, and the longest chain: the items with no room to slip."""

obj Slot {
    has item: Item,
        start: int,
        finish: int,
        slack: int = 0;

    def critical -> bool;
}

obj Timetable {
    has slots: list[Slot],
        end: int;
}

def open_order(plan: Plan) -> list[Item];

def timetable(plan: Plan, slipped: str = "", extra: int = 0) -> Timetable;
