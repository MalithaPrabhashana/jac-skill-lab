"""The schedule: the earliest start and finish of every open item in working days, and the plan's longest chain.

Days are counted from the project's start: day 0 is its first working day. An item that starts on day s
and takes d days finishes at the end of day s + d - 1; whatever waits for it with a gap of g can start
on day s + d + g. Done items hold nothing up. An item with no slack is on the longest chain.
"""
import from datetime { date }

obj Slot {
    has item: Item,
        length: int,
        start: int = 0,
        finish: int = 0,
        slack: int = 0;
}

obj Timeline {
    has calendar: Calendar,
        slots: list[Slot] = [],
        end: int = 0;

    def start_day(slot: Slot) -> date;
    def finish_day(slot: Slot) -> date;
    def end_day -> date;
    def critical -> list[Slot];
}

def schedule(extra: dict[str, int]) -> Timeline;
