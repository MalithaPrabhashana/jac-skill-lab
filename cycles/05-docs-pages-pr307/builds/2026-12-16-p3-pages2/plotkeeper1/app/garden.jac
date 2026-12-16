"""The garden: beds, plants, which plants help or harm each other, plantings, and the file they are kept in."""

import json;
import os;
import from datetime { date, timedelta }

node Plant {
    has name: str,
        water_days: int,
        harvest_days: int;
}

node Bed {
    has name: str,
        room: int;
}

node Planting {
    has count: int,
        planted: date,
        watered: date;
}

edge Helps: Plant --> Plant {}

edge Harms: Plant --> Plant {}

edge Holds: Bed --> Planting {}

edge Grows: Planting --> Plant {}

obj GardenError(Exception) {}

obj UnknownName(GardenError) {}

obj Clash(GardenError) {}

glob STARTER_PLANTS: list[tuple[str, int, int]] = [
    ("tomato", 2, 75),
    ("basil", 2, 30),
    ("carrot", 3, 70),
    ("onion", 4, 100),
    ("garlic", 5, 240),
    ("lettuce", 2, 45),
    ("bean", 3, 60),
    ("pea", 3, 60),
    ("corn", 3, 80),
    ("squash", 3, 55),
    ("cucumber", 2, 60),
    ("potato", 4, 90),
    ("cabbage", 3, 80),
    ("dill", 3, 40),
    ("marigold", 4, 50),
    ("fennel", 3, 80),
    ("radish", 2, 25),
    ("strawberry", 3, 90),
    ("pepper", 3, 70),
];

glob STARTER_HELPS: list[tuple[str, str]] = [
    ("basil", "tomato"),
    ("basil", "pepper"),
    ("marigold", "tomato"),
    ("tomato", "carrot"),
    ("onion", "carrot"),
    ("carrot", "onion"),
    ("bean", "corn"),
    ("corn", "bean"),
    ("squash", "corn"),
    ("dill", "cabbage"),
    ("radish", "cucumber"),
    ("pea", "carrot"),
    ("lettuce", "radish"),
    ("garlic", "strawberry"),
];

glob STARTER_HARMS: list[tuple[str, str]] = [
    ("fennel", "tomato"),
    ("potato", "tomato"),
    ("onion", "bean"),
    ("onion", "pea"),
    ("garlic", "bean"),
    ("garlic", "pea"),
    ("cabbage", "strawberry"),
    ("dill", "carrot"),
    ("cucumber", "potato"),
    ("fennel", "bean"),
];

glob garden_path: str = "plotkeeper.json";

def default_path -> str;

def seed_starter_garden;

def open_garden(path: str);

def save_garden;

def all_plants -> list[Plant];

def all_beds -> list[Bed];

def same_name(a: str, b: str) -> bool;

def find_bed(called: str) -> Bed;

def plant_or_none(called: str) -> Plant | None;

def find_plant(called: str) -> Plant;

def plantings_in(bed: Bed) -> list[Planting];

def plant_of(p: Planting) -> Plant;

def bed_of(p: Planting) -> Bed;

def all_plantings -> list[Planting];

def room_used(bed: Bed) -> int;

def helps(a: Plant, b: Plant) -> bool;

def harms(a: Plant, b: Plant) -> bool;

def clashes(bed: Bed, newcomer: Plant) -> list[str];

def add_bed(name: str, room: int) -> Bed;

def remove_bed(name: str) -> int;

def resize_bed(name: str, room: int) -> Bed;

def add_plant(name: str, water_days: int, harvest_days: int) -> Plant;

def add_pair(first: str, helpful: bool, second: str) -> str;

def plant_in(bed_name: str, plant_name: str, count: int, on: date, anyway: bool) -> Planting;

def unplant(bed_name: str, plant_name: str) -> int;

def water(bed_name: str, plant_name: str, on: date) -> int;

def plural(n: int, word: str) -> str;

def describe_planting(p: Planting) -> str;

def describe_beds -> str;

def describe_plants -> str;

def describe_pairs(plant_name: str) -> str;
