"""The schedule: earliest start and finish of every open item, the finish date and the longest chain.

Times are working-day numbers counted from the project's first working day: an item that
starts on day s and takes d days occupies days s to s + d - 1, and its finish is s + d.
"""

import from datetime { date }

obj Slot {
    has item: Item,
        length: int,
        start: int = 0,
        finish: int = 0,
        slack: int = 0;
}

obj Schedule {
    has slots: list[Slot] = [],
        end: int = 0;
}

def open_items(plan: Plan) -> list[Item];

def order_or_loop(plan: Plan, items: list[Item]) -> list[Item];

def schedule_of(plan: Plan, slower: Item | None = None, extra: int = 0) -> Schedule;

def start_day(cal: Calendar, s: Slot) -> date;

def finish_day(cal: Calendar, s: Slot) -> date;

def end_day(cal: Calendar, sched: Schedule) -> date;
