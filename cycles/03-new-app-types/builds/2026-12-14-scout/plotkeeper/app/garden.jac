"""The garden: beds, plants, which plants help or harm each other, plantings, and the file they are kept in."""
import json;
import os;
import from datetime { date }

obj GardenError(Exception) {}

obj UnknownName(GardenError) {}

obj Refused(GardenError) {}

obj Clash(Refused) {}

node Bed {
    has name: str,
        capacity: int;
}

node Plant {
    has name: str,
        water_every: int,
        harvest_days: int;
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

glob BUILTIN_PLANTS: list[tuple[str, int, int]] = [
    ("tomato", 2, 70),
    ("basil", 2, 30),
    ("carrot", 3, 70),
    ("onion", 4, 100),
    ("lettuce", 2, 45),
    ("radish", 2, 28),
    ("cucumber", 2, 60),
    ("bean", 3, 60),
    ("pea", 3, 60),
    ("corn", 3, 80),
    ("squash", 3, 55),
    ("marigold", 4, 50),
    ("pepper", 3, 75),
    ("potato", 4, 90),
    ("garlic", 5, 240),
    ("dill", 3, 40),
    ("cabbage", 3, 80),
    ("fennel", 3, 90),
    ("strawberry", 2, 90),
    ("spinach", 2, 40),
];

glob BUILTIN_HELPS: list[tuple[str, str]] = [
    ("basil", "tomato"),
    ("marigold", "tomato"),
    ("tomato", "carrot"),
    ("carrot", "onion"),
    ("onion", "lettuce"),
    ("radish", "cucumber"),
    ("bean", "corn"),
    ("corn", "squash"),
    ("squash", "bean"),
    ("dill", "cabbage"),
    ("basil", "pepper"),
    ("marigold", "pepper"),
    ("garlic", "strawberry"),
    ("lettuce", "radish"),
];

glob BUILTIN_HARMS: list[tuple[str, str]] = [
    ("fennel", "tomato"),
    ("onion", "bean"),
    ("garlic", "pea"),
    ("potato", "tomato"),
    ("cabbage", "strawberry"),
    ("dill", "carrot"),
    ("cucumber", "potato"),
    ("fennel", "bean"),
    ("onion", "pea"),
];

def norm(name: str) -> str;

def all_beds -> list[Bed];

def all_plants -> list[Plant];

def bed_named(name: str) -> Bed | None;

def plant_named(name: str) -> Plant | None;

def find_bed(name: str) -> Bed;

def find_plant(name: str) -> Plant;

def check_name(name: str) -> str;

def check_day(text: str) -> str;

def days_between(earlier: str, later: str) -> int;

def bed_of(p: Planting) -> Bed;

def plant_of(p: Planting) -> Plant;

def plantings_in(b: Bed) -> list[Planting];

def all_plantings -> list[Planting];

def used(b: Bed) -> int;

def room_left(b: Bed) -> int;

def helps(a: Plant, b: Plant) -> bool;

def harms(a: Plant, b: Plant) -> bool;

def clashes(plant: Plant, b: Bed) -> list[str];

def add_bed(name: str, capacity: int) -> Bed;

def remove_bed(name: str) -> str;

def add_plant(name: str, water_every: int, harvest_days: int) -> Plant;

def add_pair(kind: str, first: str, second: str) -> str;

def sow(name: str, bed: str, count: int, day: str, confirmed: bool = False) -> Planting;

def unplant(name: str, bed: str, count: int = 0) -> int;

def water(bed: str, name: str, day: str) -> int;

def seed;

def clear;

def load(path: str);

def save(path: str);
