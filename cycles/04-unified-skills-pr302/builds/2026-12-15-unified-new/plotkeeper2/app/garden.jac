"""The garden as a graph: beds, plants, helps and harms between plants, plantings; read from and written to a file."""
import json;
import os;
import from datetime { date }

glob GARDEN_FILE: str = "plotkeeper.json";

obj NotFound(Exception) {}

obj Refused(Exception) {}

obj Conflict(Refused) {}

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
    has id: int,
        count: int,
        planted: str,
        watered: str = "";
}

edge Holds: Bed --> Planting {}

edge Of: Planting --> Plant {}

edge Helps: Plant --> Plant {}

edge Harms: Plant --> Plant {}

obj Pair {
    has a: str,
        kind: str,
        b: str;
}

glob BUILT_IN_PLANTS: list[tuple[str, int, int]] = [
    ("tomato", 2, 75),
    ("basil", 2, 30),
    ("marigold", 3, 50),
    ("carrot", 3, 70),
    ("onion", 4, 100),
    ("beans", 3, 55),
    ("corn", 3, 80),
    ("squash", 3, 60),
    ("dill", 3, 40),
    ("cabbage", 3, 70),
    ("radish", 2, 25),
    ("cucumber", 2, 55),
    ("lettuce", 2, 45),
    ("pepper", 2, 70),
    ("potato", 4, 90),
    ("garlic", 5, 240),
    ("peas", 3, 60),
    ("strawberry", 2, 90),
    ("fennel", 3, 80),
    ("spinach", 2, 40),
];

glob BUILT_IN_PAIRS: list[tuple[str, str, str]] = [
    ("basil", "helps", "tomato"),
    ("basil", "helps", "pepper"),
    ("marigold", "helps", "tomato"),
    ("carrot", "helps", "tomato"),
    ("onion", "helps", "carrot"),
    ("carrot", "helps", "onion"),
    ("beans", "helps", "corn"),
    ("corn", "helps", "beans"),
    ("squash", "helps", "corn"),
    ("dill", "helps", "cabbage"),
    ("radish", "helps", "cucumber"),
    ("radish", "helps", "lettuce"),
    ("onion", "harms", "beans"),
    ("garlic", "harms", "beans"),
    ("garlic", "harms", "peas"),
    ("tomato", "harms", "potato"),
    ("potato", "harms", "tomato"),
    ("dill", "harms", "carrot"),
    ("cabbage", "harms", "strawberry"),
    ("fennel", "harms", "tomato"),
    ("cucumber", "harms", "potato"),
];

def norm(name: str) -> str;

def today -> str;

def check_day(text: str) -> str;

def beds -> list[Bed];

def plants -> list[Plant];

def plantings_in(bed: Bed) -> list[Planting];

def all_plantings -> list[Planting];

def plant_of(planting: Planting) -> Plant;

def bed_of(planting: Planting) -> Bed;

def used(bed: Bed) -> int;

def find_bed(name: str) -> Bed;

def plant_forms(name: str) -> list[str];

def find_plant(name: str) -> Plant;

def has_bed(name: str) -> bool;

def has_plant(name: str) -> bool;

def add_bed(name: str, room: int) -> Bed;

def remove_bed(name: str) -> Bed;

def add_plant(name: str, water_every: int, harvest_after: int) -> Plant;

def helps(a: Plant, b: Plant) -> bool;

def harms(a: Plant, b: Plant) -> bool;

def relate(a_name: str, kind: str, b_name: str) -> Pair;

def pairs -> list[Pair];

def conflicts(plant: Plant, bed: Bed) -> list[str];

def put(plant_name: str, bed_name: str, count: int, planted: str, anyway: bool) -> Planting;

def take(plant_name: str, bed_name: str, count: int) -> int;

def water(bed_name: str, plant_name: str, day: str) -> list[Planting];

def seed;

def clear;

def load(path: str);

def save(path: str);
