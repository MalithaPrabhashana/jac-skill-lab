"""The questions the garden answers: what needs water, what is ready, what fits a bed, and what a removal affects."""
import from datetime { timedelta }

obj WaterDue {
    has bed: str,
        plant: str,
        count: int,
        watered: str,
        overdue: int;
}

obj Ready {
    has bed: str,
        plant: str,
        count: int,
        planted: str,
        ready_on: str;
}

obj Choice {
    has plant: str,
        verdict: str,
        reasons: list[str] = [];
}

obj Fit {
    has bed: str,
        room: int,
        choices: list[Choice] = [];
}

obj Affected {
    has bed: str,
        plant: str,
        count: int,
        helped_by: str;
}

walker HelpChain {
    has seen: set[str] = set(),
        starts: list[Planting] = [],
        found: list[Affected] = [];

    can begin with Root entry;
    can follow with Planting entry;
}

def needs_water(today: str = "") -> list[WaterDue];
def ready_to_harvest(today: str = "") -> list[Ready];
def what_fits(bed_name: str) -> Fit;
def affected_by_removing(plant_name: str, bed_name: str = "") -> list[Affected];

def show_water(today: str = "") -> str;
def show_harvest(today: str = "") -> str;
def show_fits(bed_name: str) -> str;
def show_affected(plant_name: str, bed_name: str = "") -> str;
