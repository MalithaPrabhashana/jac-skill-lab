import from datetime { date }

obj Slot {
    has item: Item,
        begins: int,
        ends: int,
        room: int = 0;
}

walker Dating {
    has longer: Item | None = None,
        extra: int = 0,
        reports: list[Slot] = [],
        slots: dict[str, Slot] = {},
        undated: dict[str, int] = {},
        ends: int = 0;

    def length(item: Item) -> int;

    def held_by(item: Item, other: Item) -> bool;

    can begin with Plan entry;

    can earliest with Item entry;

    can latest with Item exit;
}

obj Dated {
    has item: Item,
        start: date,
        finish: date,
        room: int;
}

obj Schedule {
    has items: list[Dated],
        finish: date,
        length: int;
}

def schedule(plan: Plan, longer: Item | None = None, extra: int = 0) -> Schedule;
