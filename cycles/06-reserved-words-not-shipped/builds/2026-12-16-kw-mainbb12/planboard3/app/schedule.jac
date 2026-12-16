"""The schedule of the open items in working days: earliest start and finish, slack, and the longest chain."""

obj Slot {
    has item: Item,
        length: int,
        early: int = 0,
        finish: int = 0,
        late: int = 0,
        slack: int = 0;
}

obj Schedule {
    has slots: list[Slot] = [],
        end: int = 0;

    def slot(name: str) -> Slot | None;
}

def open_links(links: list[Link]) -> list[Link];

def plan_schedule(extra: dict[str, int]) -> Schedule;
