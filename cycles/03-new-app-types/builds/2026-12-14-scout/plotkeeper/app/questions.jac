"""Questions about the garden: watering, harvest, what fits a bed, companions, and what removing a plant affects."""

obj Due {
    has bed: str,
        plant: str,
        count: int,
        days: int,
        late: int;
}

obj Ready {
    has bed: str,
        plant: str,
        count: int,
        planted: str,
        days_over: int;
}

obj Fit {
    has plant: str,
        helped_by: list[str],
        helps: list[str];
}

obj Companions {
    has plant: str,
        helps: list[str],
        helped_by: list[str],
        harms: list[str],
        harmed_by: list[str];
}

obj Hit {
    has bed: str,
        plant: str,
        count: int,
        via: str;
}

walker Affected {
    has origin: str,
        seen: set[str] = set(),
        hits: list[Hit] = [],
        cause: dict[str, str] = {};

    can start with Plant entry;

    can spread with Planting entry;
}

def needs_water(today: str) -> list[Due];

def ready_to_harvest(today: str) -> list[Ready];

def fits(bed: str) -> list[Fit];

def companions(name: str) -> Companions;

def affected(name: str) -> list[Hit];

def plural(n: int, word: str) -> str;

def show_beds -> str;

def show_plants -> str;

def show_pairs -> str;

def show_plantings -> str;

def show_water(today: str) -> str;

def show_harvest(today: str) -> str;

def show_fits(bed: str) -> str;

def show_companions(name: str) -> str;

def show_affected(name: str) -> str;
