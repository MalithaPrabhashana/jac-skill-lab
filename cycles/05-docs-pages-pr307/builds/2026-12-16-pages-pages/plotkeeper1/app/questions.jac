"""Questions about the garden: what needs water, what is ready, what fits a bed, and what a removal affects."""

walker Spread {
    has starts: list[int] = [],
        seen: list[int] = [],
        found: list[Planting] = [];

    can at_planting with Planting entry;
}

def helped_by(p: Planting) -> list[Planting];

def needs_water -> list[Planting];

def ready_to_harvest -> list[Planting];

def water_text -> str;

def harvest_text -> str;

def fits_text(bed_name: str) -> str;

def affected(plant_name: str, bed_name: str) -> list[Planting];

def affected_text(plant_name: str, bed_name: str) -> str;
