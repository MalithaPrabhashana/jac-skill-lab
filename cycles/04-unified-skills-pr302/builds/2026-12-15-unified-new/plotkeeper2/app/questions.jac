"""Questions about the garden: what needs water, what is ready, what fits a bed, what removing a plant affects."""
import from datetime { date, timedelta }

obj Fit {
    has plant: str,
        verdict: str,
        why: str;
}

def days_after(day: str, n: int) -> str;

def water_due(p: Planting) -> str;

def harvest_day(p: Planting) -> str;

def needs_water(day: str) -> list[Planting];

def ready(day: str) -> list[Planting];

def soon(day: str, within: int) -> list[Planting];

def fits(bed_name: str) -> list[Fit];

walker Ripple {
    has starts: list[Planting] = [],
        seen: set[int] = set(),
        found: list[Planting] = [];

    can begin with Root entry;

    can spread with Planting entry;
}

def removal_starts(plant_name: str, bed_name: str) -> list[Planting];

def affected(plant_name: str, bed_name: str) -> list[Planting];
