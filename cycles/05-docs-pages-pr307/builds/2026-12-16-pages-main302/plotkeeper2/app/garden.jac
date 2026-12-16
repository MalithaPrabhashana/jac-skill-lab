"""The garden: beds, plants, which plants help or harm each other, plantings, and the file they are kept in.

Every bed and plant hangs off `root`; a planting is held by its bed and grows one plant. Changes raise
NoSuchName for a name the garden does not have, and Refused for a change it will not make.
"""

import json;
import os;
import from datetime { date }

obj NoSuchName(Exception) {}

obj Refused(Exception) {}

node Bed {
    has name: str,
        room: int;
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

obj Pair {
    has first: str,
        kind: str,
        second: str;
}

glob garden_path: str = "plotkeeper.json";

glob BUILTIN_PLANTS: list[tuple[str, int, int]] = [
    ("tomato", 2, 75),
    ("basil", 2, 30),
    ("carrot", 3, 70),
    ("onion", 4, 100),
    ("lettuce", 2, 45),
    ("bean", 3, 60),
    ("pea", 3, 60),
    ("corn", 3, 90),
    ("squash", 3, 55),
    ("cucumber", 2, 60),
    ("potato", 4, 90),
    ("marigold", 4, 50),
    ("dill", 3, 40),
    ("cabbage", 3, 80),
    ("garlic", 5, 240),
    ("strawberry", 2, 90),
];

glob BUILTIN_PAIRS: list[tuple[str, str, str]] = [
    ("basil", "helps", "tomato"),
    ("marigold", "helps", "tomato"),
    ("marigold", "helps", "bean"),
    ("onion", "helps", "carrot"),
    ("carrot", "helps", "onion"),
    ("bean", "helps", "corn"),
    ("corn", "helps", "bean"),
    ("bean", "helps", "squash"),
    ("squash", "helps", "corn"),
    ("dill", "helps", "cabbage"),
    ("garlic", "helps", "strawberry"),
    ("lettuce", "helps", "carrot"),
    ("onion", "harms", "bean"),
    ("onion", "harms", "pea"),
    ("garlic", "harms", "bean"),
    ("garlic", "harms", "pea"),
    ("potato", "harms", "tomato"),
    ("tomato", "harms", "potato"),
    ("dill", "harms", "carrot"),
    ("cabbage", "harms", "strawberry"),
    ("cucumber", "harms", "potato"),
];

def same_name(a: str, b: str) -> bool;

def all_beds -> list[Bed];

def all_plants -> list[Plant];

def find_bed(called: str) -> Bed;

def find_plant(called: str) -> Plant;

def bed_of(p: Planting) -> Bed;

def plant_of(p: Planting) -> Plant;

def plantings_in(b: Bed) -> list[Planting];

def plantings_of(p: Plant) -> list[Planting];

def all_plantings -> list[Planting];

def room_left(b: Bed) -> int;

def helps(a: Plant, b: Plant) -> bool;

def harms(a: Plant, b: Plant) -> bool;

def all_pairs -> list[Pair];

def clear_garden;

def new_plant(name: str, water_every: int, harvest_after: int) -> Plant;

def link(first: Plant, kind: str, second: Plant);

def seed_garden;

def open_garden(path: str);

def save_garden;

def check_date(text: str) -> str;

def add_bed(name: str, room: int) -> Bed;

def remove_bed(name: str) -> str;

def add_plant(name: str, water_every: int, harvest_after: int) -> Plant;

def add_pair(first: str, kind: str, second: str) -> Pair;

def conflicts(plant: Plant, bed: Bed) -> list[str];

def plant_in(plant_name: str, bed_name: str, count: int, on: str, anyway: bool = False) -> Planting;

def unplant(plant_name: str, bed_name: str, count: int = 0) -> int;

def water(bed_name: str, plant_name: str, on: str) -> int;
