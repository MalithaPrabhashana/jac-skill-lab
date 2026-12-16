"""The schedule: each open item's earliest start and finish, its slack, the longest chain, and the project's finish.

Positions count working days from the plan's first working day: an item at `early` starts that day and
finishes before `early + days`. Items already done are finished before day 0, and their gaps count from it.
"""
import from datetime { date }

obj Slot {
    has item: Item,
        days: int,
        early: int = 0,
        late: int = 0;

    def finish -> int;
    def slack -> int;
    def critical -> bool;
}

obj Schedule {
    has slots: list[Slot],
        finish: int,
        calendar: Calendar;

    def slot(it: Item) -> Slot;
    def open_slots -> list[Slot];
    def finish_day -> date;
}

def calendar_of(proj: Project) -> Calendar;
def in_order(items: list[Item]) -> list[Item];
def make_schedule(extra: dict[str, int]) -> Schedule;
