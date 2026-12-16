"""The garden: beds, plants, which plants help or harm each other, plantings, and the file they are kept in.

Every bed and plant hangs off `root`. A bed holds its plantings (`Holds`), each planting is of one
plant (`Of`), and plants help (`Helps`) or harm (`Harms`) other plants that share a bed with them.
"""
import json;
import os;
import from datetime { date, timedelta }

glob GARDEN_FILE: str = "plotkeeper.json";

node Bed {
    has name: str,
        size: int;
}

node Plant {
    has name: str,
        water_every: int,
        harvest_after: int;
}

node Planting {
    has count: int,
        planted: date,
        watered: date;
}

edge Holds: Bed --> Planting {}

edge Of: Planting --> Plant {}

edge Helps: Plant --> Plant {}

edge Harms: Plant --> Plant {}

obj GardenError(Exception) {}

obj UnknownName(GardenError) {}

obj Refused(GardenError) {}

obj HarmWarning(Refused) {}

obj Pair {
    has helper: str,
        relation: str,
        other: str;
}

obj Conflict {
    has plant: str,
        neighbour: str,
        plant_harms: bool;
}

obj Candidate {
    has plant: str,
        helps: list[str],
        helped_by: list[str],
        already: int;
}

obj Excluded {
    has plant: str,
        reasons: list[str];
}

obj Fit {
    has bed: str,
        room: int,
        good: list[Candidate],
        bad: list[Excluded];
}

obj Effect {
    has bed: str,
        plant: str,
        count: int,
        planted: date,
        helped_by: str;
}

walker Spread {
    has removed: list[Plant],
        starts: list[Planting],
        seen: set[str] = set(),
        found: list[Effect] = [];

    can begin with Root entry;

    can reach with Planting entry;
}

glob STARTER_PLANTS: list[tuple[str, int, int]] = [
    ("tomato", 2, 80),
    ("basil", 2, 60),
    ("carrot", 3, 75),
    ("onion", 4, 100),
    ("lettuce", 2, 45),
    ("bean", 3, 60),
    ("pea", 3, 65),
    ("corn", 3, 90),
    ("squash", 3, 95),
    ("cucumber", 2, 60),
    ("potato", 4, 100),
    ("cabbage", 3, 85),
    ("dill", 3, 50),
    ("garlic", 5, 240),
    ("marigold", 3, 50),
    ("radish", 2, 28),
    ("pepper", 2, 75),
    ("spinach", 2, 40),
];

glob STARTER_PAIRS: list[tuple[str, str, str]] = [
    ("basil", "helps", "tomato"),
    ("basil", "helps", "pepper"),
    ("marigold", "helps", "tomato"),
    ("marigold", "helps", "bean"),
    ("carrot", "helps", "tomato"),
    ("onion", "helps", "carrot"),
    ("carrot", "helps", "onion"),
    ("bean", "helps", "corn"),
    ("corn", "helps", "bean"),
    ("bean", "helps", "squash"),
    ("squash", "helps", "corn"),
    ("dill", "helps", "cabbage"),
    ("radish", "helps", "cucumber"),
    ("garlic", "helps", "lettuce"),
    ("bean", "harms", "onion"),
    ("onion", "harms", "bean"),
    ("garlic", "harms", "bean"),
    ("onion", "harms", "pea"),
    ("pea", "harms", "onion"),
    ("potato", "harms", "tomato"),
    ("tomato", "harms", "potato"),
    ("dill", "harms", "carrot"),
    ("cabbage", "harms", "tomato"),
    ("potato", "harms", "squash"),
    ("cucumber", "harms", "potato"),
];

def clean(name: str) -> str;

def plant_of(p: Planting) -> Plant;

def bed_of(p: Planting) -> Bed;

def all_beds -> list[Bed];

def all_plants -> list[Plant];

def plantings_in(bed: Bed) -> list[Planting];

def used(bed: Bed) -> int;

def room_left(bed: Bed) -> int;

def bed_names -> str;

def lookup_bed(name: str) -> Bed | None;

def find_bed(name: str) -> Bed;

def lookup_plant(name: str) -> Plant | None;

def find_plant(name: str) -> Plant;

def helps(a: Plant, b: Plant) -> bool;

def harms(a: Plant, b: Plant) -> bool;

def add_bed(name: str, size: int) -> Bed;

def remove_bed(name: str) -> int;

def resize_bed(name: str, size: int) -> Bed;

def add_plant(name: str, water_every: int, harvest_after: int) -> Plant;

def add_pair(first: str, relation: str, second: str) -> Pair;

def all_pairs(about: str = "") -> list[Pair];

def conflicts(bed: Bed, plant: Plant) -> list[Conflict];

def describe_conflict(c: Conflict) -> str;

def sow(bed_name: str, plant_name: str, count: int, on: date, anyway: bool = False) -> Planting;

def unplant(bed_name: str, plant_name: str, count: int = 0) -> int;

def mark_watered(bed_name: str, plant_name: str, on: date) -> list[Planting];

def water_due(p: Planting) -> date;

def harvest_due(p: Planting) -> date;

def every_planting -> list[Planting];

def needs_water(today: date) -> list[Planting];

def ready_to_harvest(today: date) -> list[Planting];

def what_fits(bed_name: str) -> Fit;

def affected_by_removal(plant_name: str, bed_name: str = "") -> list[Effect];

def clear_garden;

def seed_garden;

def garden_path(folder: str = "") -> str;

def load_garden(path: str);

def save_garden(path: str);
