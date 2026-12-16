"""The questions the garden answers: what needs water, what is ready, what fits a bed, what a removal affects."""

import from datetime { date }

obj Due {
    has bed: str,
        plant: str,
        count: int,
        last: str,
        late: int;
}

obj Ready {
    has bed: str,
        plant: str,
        count: int,
        planted: date,
        days: int;
}

obj Fit {
    has plant: str,
        score: int,
        why: list[str],
        present: bool;
}

obj Blocked {
    has plant: str,
        why: list[str];
}

obj BedPlan {
    has bed: str,
        room: int,
        fits: list[Fit],
        blocked: list[Blocked];
}

obj Hit {
    has bed: str,
        plant: str,
        count: int,
        planted: date,
        via: str,
        depth: int;
}

walker Affected {
    has removed: Plant,
        bed_only: Bed | None = None,
        seen: set[str] = set(),
        depth: dict[str, int] = {},
        hits: list[Hit] = [];

    can start with Plant entry;

    can spread with Planting entry;
}

def needs_water(today: date) -> list[Due];

def ready_to_harvest(today: date) -> list[Ready];

def plan_bed(bed_name: str) -> BedPlan;

def affected_by(name: str, bed_name: str = "") -> list[Hit];

def describe_water(today: date) -> str;

def describe_harvest(today: date) -> str;

def describe_fits(bed_name: str) -> str;

def describe_affected(name: str, bed_name: str = "") -> str;
