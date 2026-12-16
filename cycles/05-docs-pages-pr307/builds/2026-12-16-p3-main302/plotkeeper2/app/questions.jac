"""What the garden can be asked: beds, plants, pairs, water and harvest, what fits a bed, and what a removal affects."""

import from datetime { date }

def plural(n: int, word: str) -> str;

def planting_line(p: Planting) -> str;

def beds_text -> str;

def plants_text -> str;

def pairs_text(plant_name: str = "") -> str;

obj Fit {
    has plant: str,
        verdict: str,
        reasons: list[str] = [];
}

walker Affected {
    has seen: set[str] = set(),
        found: list[Planting] = [],
        via: dict[str, str] = {};

    can spread with Planting entry;
}

def needs_water(on: date) -> list[Planting];

def ready_to_harvest(on: date) -> list[Planting];

def water_text(on: str) -> str;

def harvest_text(on: str) -> str;

def what_fits(bed_name: str) -> list[Fit];

def fits_text(bed_name: str) -> str;

def affected_by(plant_name: str, bed_name: str = "") -> Affected;

def impact_text(plant_name: str, bed_name: str = "") -> str;
