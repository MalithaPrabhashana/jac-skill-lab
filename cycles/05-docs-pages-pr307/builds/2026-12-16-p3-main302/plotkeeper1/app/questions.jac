"""The garden's questions: what needs water, what is ready, what fits in a bed, and what removing a plant affects."""

import from datetime { date }

obj Fit {
    has plant: str,
        friends: list[str] = [],
        foes: list[str] = [];
}

obj BedAdvice {
    has bed: str,
        room: int,
        good: list[Fit] = [],
        fine: list[Fit] = [],
        bad: list[Fit] = [];
}

walker Affected {
    has bed_name: str = "",
        seen: set[str] = set(),
        found: list[Planting] = [],
        via: dict[int, str] = {};

    can from_plant with Plant entry;

    can spread with Planting entry;
}

def needs_water(on: date) -> list[Planting];

def ready_to_harvest(on: date) -> list[Planting];

def advise(bed_name: str) -> BedAdvice;

def affected_by(name: str, bed_name: str = "") -> Affected;
