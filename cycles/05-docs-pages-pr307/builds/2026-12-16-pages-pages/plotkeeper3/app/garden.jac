"""The garden: beds, plants, which plants help or harm each other, plantings, and the file it is kept in."""
import json;
import os;
import from datetime { date }

glob GARDEN_FILE: str = "plotkeeper.json";

obj BadName(Exception) {}

obj Refused(Exception) {}

obj Harmful(Refused) {}

node Bed {
    has name: str,
        room: int;
}

node Plant {
    has name: str,
        water_days: int,
        harvest_days: int;
}

node Planting {
    has count: int,
        planted: str,
        watered: str;
}

edge Holds: Bed --> Planting {}

edge Of: Planting --> Plant {}

edge Helps: Plant --> Plant {}

edge Harms: Plant --> Plant {}

obj Due {
    has bed: str,
        plant: str,
        count: int,
        days: int;
}

obj Fit {
    has plant: str,
        verdict: str,
        reasons: list[str] = [];
}

glob BUILTIN_PLANTS: list[tuple[str, int, int]] = [
    ("tomato", 2, 75),
    ("basil", 2, 30),
    ("carrot", 3, 70),
    ("marigold", 3, 50),
    ("bean", 3, 55),
    ("corn", 3, 80),
    ("squash", 3, 50),
    ("nasturtium", 4, 45),
    ("cucumber", 2, 55),
    ("dill", 3, 40),
    ("cabbage", 3, 80),
    ("onion", 4, 100),
    ("lettuce", 2, 45),
    ("radish", 2, 25),
    ("fennel", 4, 80),
    ("potato", 4, 90),
    ("strawberry", 3, 90),
    ("garlic", 5, 240),
    ("pea", 3, 60),
];

glob BUILTIN_HELPS: list[tuple[str, str]] = [
    ("basil", "tomato"),
    ("marigold", "tomato"),
    ("tomato", "carrot"),
    ("onion", "carrot"),
    ("carrot", "onion"),
    ("bean", "corn"),
    ("corn", "bean"),
    ("squash", "corn"),
    ("nasturtium", "cucumber"),
    ("dill", "cabbage"),
    ("radish", "lettuce"),
];

glob BUILTIN_HARMS: list[tuple[str, str]] = [
    ("fennel", "tomato"),
    ("potato", "tomato"),
    ("onion", "bean"),
    ("garlic", "pea"),
    ("cabbage", "strawberry"),
    ("dill", "carrot"),
];

def clean(name: str) -> str;

def iso(day: str) -> str;

def today_iso -> str;

def days_between(start: str, end: str) -> int;

def beds -> list[Bed];

def plants -> list[Plant];

def plantings_in(bed: Bed) -> list[Planting];

def all_plantings -> list[Planting];

def plant_of(p: Planting) -> Plant;

def bed_of(p: Planting) -> Bed;

def used(bed: Bed) -> int;

def free(bed: Bed) -> int;

def helps(a: Plant) -> list[Plant];

def harms(a: Plant) -> list[Plant];

def bed_candidates(name: str) -> list[str];

def plant_candidates(name: str) -> list[str];

def find_bed(name: str) -> Bed;

def find_plant(name: str) -> Plant;

def has_bed(name: str) -> bool;

def has_plant(name: str) -> bool;

def add_bed(name: str, room: int) -> Bed;

def remove_bed(name: str) -> int;

def add_plant(name: str, water_days: int, harvest_days: int) -> Plant;

def relate(first: str, how: str, second: str) -> str;

def pairs(how: str) -> list[tuple[str, str]];

def bad_neighbours(plant: Plant, bed: Bed) -> list[str];

def good_neighbours(plant: Plant, bed: Bed) -> list[str];

def put(plant_name: str, bed_name: str, count: int, on: str, anyway: bool) -> Planting;

def drop_planting(p: Planting);

def take_out(plant_name: str, bed_name: str, count: int) -> int;

def water(bed_name: str, plant_name: str, on: str) -> int;

def needs_water(on: str) -> list[Due];

def ready_to_harvest(on: str) -> list[Due];

def what_fits(bed_name: str) -> list[Fit];

walker Affected {
    has starts: list[Planting] = [],
        seen: set[str] = set(),
        found: list[Planting] = [];

    can begin with Root entry;

    can spread with Planting entry;
}

def removal_starts(plant_name: str, bed_name: str) -> list[Planting];

def affected_by_removal(plant_name: str, bed_name: str) -> list[Planting];

def forget_all;

def seed;

def load(path: str);

def save(path: str);
