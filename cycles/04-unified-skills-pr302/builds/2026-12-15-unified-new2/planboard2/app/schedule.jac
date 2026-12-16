"""The schedule: earliest start and finish of every open item in working days, and the longest chain.

Day numbers count working days from the project's first one, which is day 0. An item that starts
on day s and takes d days ends before day s + d. Done items hold nothing up, so their gaps no
longer count.
"""

obj Slot {
    has item: Item,
        days: int,
        start: int,
        end: int,
        slack: int = 0;

    def critical -> bool;
}

obj Timeline {
    has slots: list[Slot] = [],
        end: int = 0;

    def slot_of(called: str) -> Slot | None;
}

def build_timeline(longer: str = "", extra: int = 0) -> Timeline;
def open_order(items: list[Item]) -> list[Item];
