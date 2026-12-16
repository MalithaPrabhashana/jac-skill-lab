"""The garden's questions: what needs water, what is ready, what fits in a bed, and what removing a plant affects."""

import from datetime { date, timedelta }

obj Fit {
    has plant: str,
        friends: list[str] = [];
}

walker Affected {
    has removing: Plant,
        starts: list[Planting] = [],
        seen: set[str] = set(),
        via: dict[str, str] = {},
        found: list[Planting] = [];

    can begin with Root entry;

    can at_planting with Planting entry;
}

def water_due(p: Planting) -> date;

def harvest_due(p: Planting) -> date;

def needs_water(today: date) -> list[Planting];

def ready_to_harvest(today: date) -> list[Planting];

def describe_water(today: date) -> str;

def describe_harvest(today: date) -> str;

def friends_in(bed: Bed, newcomer: Plant) -> list[str];

def what_fits(bed_name: str) -> list[Fit];

def kept_out(bed_name: str) -> list[str];

def clashing_plants(bed_name: str) -> list[str];

def describe_fits(bed_name: str) -> str;

def helped_in_bed(p: Planting) -> list[Planting];

def affected_by(plant_name: str, bed_name: str) -> Affected;

def describe_affected(plant_name: str, bed_name: str) -> str;
