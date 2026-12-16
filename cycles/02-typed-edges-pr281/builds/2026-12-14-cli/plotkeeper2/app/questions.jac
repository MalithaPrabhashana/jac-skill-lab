"""Questions about the garden: what needs water, what is ready to harvest, what fits in a bed, what a removal affects.

Removing a plant affects every planting it helps in the beds it shares, every planting those
help, and so on: the `Affected` walker follows `Helps` from planting to planting within a bed
and keeps each planting it reaches once.
"""

import from datetime { date, timedelta }

obj Fit {
    has plant: Plant,
        friends: list[str] = [],
        foes: list[str] = [];
}

walker Affected {
    has starts: list[Planting],
        seen: set[int] = set(),
        found: list[Planting] = [],
        helper: dict[int, str] = {};

    can begin with Garden entry;
    can reach with Planting entry;
}

def water_due(p: Planting) -> date;
def harvest_due(p: Planting) -> date;
def needs_water(g: Garden, today: date) -> list[Planting];
def ready_to_harvest(g: Garden, today: date) -> list[Planting];
def what_fits(g: Garden, bed: Bed) -> list[Fit];
def affected_by_removing(g: Garden, starts: list[Planting]) -> Affected;
