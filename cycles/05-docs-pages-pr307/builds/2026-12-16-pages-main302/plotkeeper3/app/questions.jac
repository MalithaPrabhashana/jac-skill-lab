"""The garden's questions: what needs water, what is ready to harvest, what fits a bed, what removing a plant affects."""

import from datetime { date, timedelta }

obj Due {
    has bed: str,
        plant: str,
        count: int,
        watered: str,
        days_late: int;
}

obj Ready {
    has bed: str,
        plant: str,
        count: int,
        planted: str,
        days_over: int;
}

obj Candidate {
    has plant: str,
        friends: list[str] = [];
}

obj Fit {
    has bed: str,
        room_left: int,
        good: list[Candidate] = [],
        blocked: list[str] = [];
}

obj Link {
    has planting: Planting,
        helper: str;
}

walker Spread {
    has start: list[Planting],
        seen: set[str] = set(),
        found: list[Link] = [];

    can begin with Root entry;

    can at_planting with Planting entry;
}

def days_between(earlier: str, later: str) -> int;

def needs_water(today: str) -> list[Due];

def ready_to_harvest(today: str) -> list[Ready];

def fits(bed_name: str) -> Fit;

def affected(plant_name: str, bed_name: str) -> list[Link];
