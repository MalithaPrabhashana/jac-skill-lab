"""The garden's questions: what needs water, what is ready, what fits a bed, and what removing a plant affects."""
import from datetime { date }

obj Fit {
    has plant: Plant,
        reasons: list[str] = [];
}

walker Affected {
    has starts: list[Planting],
        found: list[Planting] = [],
        helper: dict[str, str] = {},
        seen: set[str] = set();

    can begin with Root entry;
    can reach with Planting entry;
}

def needs_water(on: date) -> list[Planting];
def ready_to_harvest(on: date) -> list[Planting];
def good_fits(bed: Bed) -> list[Fit];
def bad_fits(bed: Bed) -> list[Fit];
def affected_by(plant: Plant, bed: Bed | None = None) -> Affected;
