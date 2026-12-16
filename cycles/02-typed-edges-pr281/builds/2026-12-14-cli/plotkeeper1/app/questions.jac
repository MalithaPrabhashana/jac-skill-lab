"""Questions about the garden: what needs water, what is ready to harvest, what fits a bed, what removing a plant affects."""

import from datetime { date }

obj Effect {
    has planting: Planting,
        via: Planting;
}

obj Candidate {
    has plant: Plant,
        reasons: list[str] = [];
}

obj BedFit {
    has bed: Bed,
        good: list[Candidate] = [],
        fine: list[Candidate] = [],
        bad: list[Candidate] = [];
}

walker Affected {
    has removed: Plant,
        starts: list[Planting] = [],
        seen: set[str] = set(),
        found: list[Effect] = [],
        helper: dict[str, Planting] = {};

    can begin with Garden entry;
    can spread with Planting entry;
}

def helped_in_bed(t: Planting) -> list[Planting];

def needs_water(g: Garden, on: date) -> list[Planting];

def ready_to_harvest(g: Garden, on: date) -> list[Planting];

def what_fits(g: Garden, bed_name: str) -> BedFit;

def affected_by_removing(g: Garden, plant_name: str, bed_name: str = "") -> list[Effect];

def water_text(g: Garden, on: date) -> str;

def harvest_text(g: Garden, on: date) -> str;

def fits_text(g: Garden, bed_name: str) -> str;

def affected_text(g: Garden, plant_name: str, bed_name: str = "") -> str;
