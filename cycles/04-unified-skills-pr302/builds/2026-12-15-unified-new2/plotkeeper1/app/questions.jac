"""The questions: what needs water, what is ready to harvest, what fits in a bed, and what removing a plant affects."""

import from datetime { date, timedelta }

obj WaterDue {
    has bed: str,
        plant: str,
        count: int,
        last: str,
        late: int;
}

obj Ripe {
    has bed: str,
        plant: str,
        count: int,
        planted: str,
        ready: str,
        over: int;
}

obj Fit {
    has plant: str,
        friends: list[str],
        room: int;
}

obj Affected {
    has bed: str,
        plant: str,
        count: int,
        via: str;
}

walker Spread {
    has gone: str,
        starts: list[Planting],
        seen: set[str] = set(),
        found: list[Affected] = [];

    can begin with Root entry;
    can reach with Planting entry;
}

def needs_water(day: date) -> list[WaterDue];

def ready_to_harvest(day: date) -> list[Ripe];

def room_in(bed_name: str) -> int;

def fits(bed_name: str) -> list[Fit];

def affected(plant_name: str, bed_name: str = "") -> list[Affected];
