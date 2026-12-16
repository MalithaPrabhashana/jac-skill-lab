"""The questions the garden answers: what needs water, what is ready, what fits a bed, and what a removal affects."""

import from datetime { date, timedelta }

obj WaterDue {
    has bed: str,
        plant: str,
        count: int,
        last_watered: str,
        due: str,
        days_late: int;
}

obj HarvestDue {
    has bed: str,
        plant: str,
        count: int,
        planted: str,
        ready_on: str;
}

obj BedFit {
    has bed: str,
        room_left: int,
        good: list[str] = [],
        neutral: list[str] = [],
        bad: list[str] = [];
}

walker Affected {
    has starts: set[str] = set(),
        seen: set[str] = set(),
        found: list[Planting] = [];

    can at_planting with Planting entry;
}

def days_after(day: str, n: int) -> str;

def needs_water(g: Garden, today: str) -> list[WaterDue];

def ready_to_harvest(g: Garden, today: str) -> list[HarvestDue];

def what_fits(g: Garden, bed: str) -> BedFit;

def affected_by(g: Garden, plant_name: str, bed: str = "") -> list[PlantingView];
