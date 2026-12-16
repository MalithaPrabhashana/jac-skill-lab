"""Questions about the garden: what needs water or is ready on a day, what fits a bed, what removing a plant affects."""

obj Fit {
    has plant: str,
        helps: list[str] = [],
        helped_by: list[str] = [];
}

obj BedFit {
    has bed: str,
        free: int,
        fits: list[Fit] = [],
        kept_out: list[str] = [];
}

obj Companions {
    has plant: str,
        helps: list[str] = [],
        helped_by: list[str] = [],
        keep_away: list[str] = [];
}

walker Affected {
    has starts: list[Planting] = [],
        seen: set[str] = set(),
        found: list[Planting] = [];

    can begin with Root entry;
    can spread with Planting entry;
}

def water_due(p: Planting) -> str;

def harvest_due(p: Planting) -> str;

def needs_water(on: str = "") -> list[Planting];

def ready_to_harvest(on: str = "") -> list[Planting];

def fits_in(bed_name: str) -> BedFit;

def companions_of(plant_name: str) -> Companions;

def affected_by(plant_name: str, bed_name: str = "") -> list[Planting];
