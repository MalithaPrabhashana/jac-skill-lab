"""The garden: beds, plants, which plants help or harm each other, plantings, and the file they are kept in."""

import json;
import os;
import from datetime { date }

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
        planted: str,
        watered: str;
}

edge Holds: Bed --> Planting {}

edge Grows: Planting --> Plant {}

edge Helps: Plant --> Plant {}

edge Harms: Plant --> Plant {}

obj WrongName(Exception) {}

obj Refused(Exception) {}

obj BadValue(Exception) {}

glob GARDEN_FILE: str = "plotkeeper.json";

glob kept_at: str = GARDEN_FILE;

glob BUILTIN_PLANTS: list[tuple[str, int, int]] = [
    ("basil", 2, 60),
    ("bean", 3, 60),
    ("cabbage", 3, 90),
    ("carrot", 3, 70),
    ("corn", 3, 85),
    ("cucumber", 1, 55),
    ("dill", 4, 70),
    ("fennel", 4, 90),
    ("garlic", 5, 240),
    ("lettuce", 2, 45),
    ("marigold", 3, 50),
    ("nasturtium", 4, 50),
    ("onion", 4, 100),
    ("pea", 3, 60),
    ("pepper", 2, 70),
    ("potato", 4, 100),
    ("radish", 2, 25),
    ("squash", 2, 60),
    ("strawberry", 2, 90),
    ("tomato", 2, 75),
];

glob BUILTIN_PAIRS: list[tuple[str, str, str]] = [
    ("basil", "helps", "tomato"),
    ("basil", "helps", "pepper"),
    ("marigold", "helps", "tomato"),
    ("tomato", "helps", "carrot"),
    ("onion", "helps", "carrot"),
    ("carrot", "helps", "onion"),
    ("nasturtium", "helps", "cucumber"),
    ("bean", "helps", "corn"),
    ("corn", "helps", "bean"),
    ("squash", "helps", "corn"),
    ("dill", "helps", "cabbage"),
    ("radish", "helps", "lettuce"),
    ("fennel", "harms", "tomato"),
    ("fennel", "harms", "bean"),
    ("onion", "harms", "bean"),
    ("garlic", "harms", "pea"),
    ("potato", "harms", "tomato"),
    ("tomato", "harms", "potato"),
    ("cabbage", "harms", "strawberry"),
    ("dill", "harms", "carrot"),
];

def parse_day(text: str) -> date;

def same_name(a: str, b: str) -> bool;

def reset_garden;

def seed_garden;

def load_garden(path: str = GARDEN_FILE);

def save_garden;

def all_beds -> list[Bed];

def all_plants -> list[Plant];

def find_bed(name: str) -> Bed;

def find_plant(name: str) -> Plant;

def plantings_in(bed: Bed) -> list[Planting];

def plant_of(p: Planting) -> Plant;

def bed_of(p: Planting) -> Bed;

def used(bed: Bed) -> int;

def helps(a: Plant, b: Plant) -> bool;

def harms(a: Plant, b: Plant) -> bool;

def pairs_of(plant: Plant) -> list[str];

def all_pairs -> list[str];

def conflicts(bed: Bed, plant: Plant) -> list[str];

def add_bed(name: str, size: int) -> Bed;

def remove_bed(name: str, force: bool = False) -> int;

def add_plant(name: str, water_every: int, harvest_after: int) -> Plant;

def add_pair(first: str, kind: str, second: str) -> str;

def plant_in(
    bed_name: str, plant_name: str, count: int, day: date, force: bool = False
) -> Planting;

def unplant(bed_name: str, plant_name: str, count: int = 0) -> int;

def record_watering(bed_name: str, plant_name: str, day: date) -> int;

def describe_planting(p: Planting) -> str;

def describe_bed(bed: Bed) -> str;
