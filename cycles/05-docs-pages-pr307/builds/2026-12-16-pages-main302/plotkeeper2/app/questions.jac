"""What the garden can be asked: what needs water, what is ready, what fits a bed, and what a removal affects."""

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
        days_ready: int;
}

obj Choice {
    has plant: str,
        why: str;
}

obj BedAdvice {
    has bed: str,
        room_left: int,
        good: list[Choice] = [],
        fine: list[str] = [],
        avoid: list[Choice] = [];
}

obj Affected {
    has bed: str,
        plant: str,
        count: int,
        planted: str,
        helped_by: str;
}

walker Ripple {
    has starts: list[Planting] = [],
        seen: set[str] = set(),
        found: list[Affected] = [],
        helper: dict[str, str] = {};

    can begin with Root entry;

    can spread with Planting entry;
}

def day_of(text: str) -> date;

def needs_water(today: date) -> list[Due];

def ready_to_harvest(today: date) -> list[Ready];

def what_fits(bed_name: str) -> BedAdvice;

def removal_affects(plant_name: str, bed_name: str = "") -> list[Affected];
