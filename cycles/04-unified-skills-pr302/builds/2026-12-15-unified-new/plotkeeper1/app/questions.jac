"""Questions about the garden: what needs water, what is ready, what fits a bed, what a removal affects.

None of them changes the garden.
"""
import from datetime { date }

obj Candidate {
    has plant: str,
        good: list[str] = [],
        present: bool = False;
}

walker Affected {
    has starts: list[Planting] = [],
        seen: set[int] = set(),
        found: list[Planting] = [];

    can begin with Root entry;
    can spread with Planting entry;
}

def needs_water(today: date) -> list[Planting];
def ready_to_harvest(today: date) -> list[Planting];
def what_fits(bed: str) -> list[Candidate];
def affected_by(plant: str, bed: str = "") -> list[Planting];

def water_text(today: date) -> str;
def harvest_text(today: date) -> str;
def fits_text(bed: str) -> str;
def affected_text(plant: str, bed: str = "") -> str;
