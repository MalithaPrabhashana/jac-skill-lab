"""The garden: beds, plants, which plants help or harm each other, plantings, and the file they are kept in."""

import json;
import os;
import from datetime { date }

glob GARDEN_FILE: str = "plotkeeper.json";

obj NotFound(Exception) {}

obj Refused(Exception) {}

obj BadValue(Exception) {}

obj HarmfulNeighbours(Refused) {}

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
        watered: str = "";
}

edge Holds: Bed --> Planting {}

edge Of: Planting --> Plant {}

edge Helps: Plant --> Plant {}

edge Harms: Plant --> Plant {}

glob BUILTIN_PLANTS: list[tuple[str, int, int]] = [
    ("basil", 2, 60),
    ("beans", 3, 60),
    ("cabbage", 3, 80),
    ("carrot", 3, 70),
    ("corn", 3, 85),
    ("cucumber", 2, 60),
    ("dill", 3, 60),
    ("fennel", 3, 80),
    ("garlic", 5, 240),
    ("lettuce", 2, 45),
    ("marigold", 3, 50),
    ("nasturtium", 4, 55),
    ("onion", 4, 100),
    ("peas", 3, 65),
    ("pepper", 2, 75),
    ("potato", 4, 90),
    ("radish", 2, 25),
    ("spinach", 2, 40),
    ("squash", 2, 55),
    ("strawberry", 2, 90),
    ("tomato", 2, 75),
];

glob BUILTIN_PAIRS: list[tuple[str, str, str]] = [
    ("basil", "helps", "tomato"),
    ("basil", "helps", "pepper"),
    ("marigold", "helps", "tomato"),
    ("beans", "helps", "corn"),
    ("corn", "helps", "beans"),
    ("squash", "helps", "corn"),
    ("onion", "helps", "carrot"),
    ("carrot", "helps", "onion"),
    ("nasturtium", "helps", "cucumber"),
    ("nasturtium", "helps", "squash"),
    ("dill", "helps", "cabbage"),
    ("dill", "helps", "cucumber"),
    ("radish", "helps", "lettuce"),
    ("fennel", "harms", "tomato"),
    ("fennel", "harms", "beans"),
    ("onion", "harms", "beans"),
    ("onion", "harms", "peas"),
    ("garlic", "harms", "beans"),
    ("potato", "harms", "tomato"),
    ("cabbage", "harms", "strawberry"),
    ("dill", "harms", "carrot"),
    ("cucumber", "harms", "potato"),
];

def key(text: str) -> str;

def parse_day(text: str) -> date;

def today_text -> str;

def beds -> list[Bed];

def plants -> list[Plant];

def find_bed(called: str) -> Bed;

def plural_of(word: str, wanted: str) -> bool;

def find_plant(called: str) -> Plant;

def plant_of(p: Planting) -> Plant;

def bed_of(p: Planting) -> Bed;

def plantings_in(b: Bed) -> list[Planting];

def all_plantings -> list[Planting];

def used(b: Bed) -> int;

def helps(a: Plant, b: Plant) -> bool;

def harms(a: Plant, b: Plant) -> bool;

def describe_planting(p: Planting) -> str;

def check_number(value: int, what: str);

def add_bed(name: str, room: int) -> Bed;

def remove_bed(called: str) -> str;

def add_plant(name: str, water_every: int, harvest_after: int) -> Plant;

def add_pair(first: str, how: str, second: str) -> str;

def pairs -> list[tuple[str, str, str]];

def harmful_neighbours(b: Bed, newcomer: Plant) -> list[str];

def plant_in(bed: str, plant: str, count: int, on: str, anyway: bool) -> Planting;

def remove_planting(bed: str, plant: str, count: int) -> int;

def mark_watered(bed: str, plant: str, on: str) -> list[Planting];

def seed;

def sample_garden;

def clear;

def load(path: str);

def save(path: str);
