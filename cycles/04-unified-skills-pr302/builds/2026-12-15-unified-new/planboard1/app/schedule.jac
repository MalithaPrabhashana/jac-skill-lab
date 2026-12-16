"""The schedule: earliest start and finish of every open item, the longest chain, and what-ifs."""

obj Slot {
    has item: Item,
        length: int,
        early: int = 0,
        late: int = 0;

    def finish -> int;
    def slack -> int;
    def critical -> bool;
}

obj Schedule {
    has slots: list[Slot] = [],
        end: int = 0;

    def slot_of(name: str) -> Slot | None;
}

def open_order(items: list[Item]) -> list[Item];
def plan_schedule(extra: dict[str, int]) -> Schedule;
