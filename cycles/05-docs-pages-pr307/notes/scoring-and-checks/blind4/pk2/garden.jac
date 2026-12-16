"""The garden as a graph under root: beds, plants, which plants help or harm each other, and the plantings in each bed."""

import os;
import from datetime { date }

node Plant {
    has name: str,
        water_every: int,
        harvest_after: int;
}

node Bed {
    has name: str,
        room: int;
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

obj UnknownName(Exception) {}

obj BadValue(Exception) {}

obj Refused(Exception) {}

obj Harmful(Refused) {}

glob BUILTIN_PLANTS: list[tuple[str, int, int]] = [
    ("tomato", 2, 75),
    ("basil", 2, 30),
    ("carrot", 3, 70),
    ("onion", 4, 100),
    ("garlic", 5, 240),
    ("bean", 3, 60),
    ("corn", 3, 85),
    ("squash", 3, 55),
    ("cucumber", 2, 60),
    ("lettuce", 2, 45),
    ("radish", 2, 25),
    ("cabbage", 3, 80),
    ("potato", 4, 90),
    ("marigold", 4, 50),
    ("nasturtium", 4, 50),
    ("dill", 3, 40),
    ("fennel", 3, 65),
    ("chive", 3, 60),
];

glob BUILTIN_PAIRS: list[tuple[str, str, str]] = [
    ("basil", "helps", "tomato"),
    ("marigold", "helps", "tomato"),
    ("tomato", "helps", "carrot"),
    ("onion", "helps", "carrot"),
    ("carrot", "helps", "onion"),
    ("chive", "helps", "carrot"),
    ("bean", "helps", "corn"),
    ("corn", "helps", "bean"),
    ("bean", "helps", "squash"),
    ("squash", "helps", "corn"),
    ("nasturtium", "helps", "cucumber"),
    ("dill", "helps", "cabbage"),
    ("radish", "helps", "lettuce"),
    ("lettuce", "helps", "radish"),
    ("onion", "harms", "bean"),
    ("garlic", "harms", "bean"),
    ("fennel", "harms", "tomato"),
    ("fennel", "harms", "bean"),
    ("potato", "harms", "tomato"),
    ("tomato", "harms", "potato"),
    ("dill", "harms", "carrot"),
    ("cabbage", "harms", "tomato"),
    ("potato", "harms", "cucumber"),
];

def tidy(name: str) -> str;

def today -> date;

def parse_day(text: str) -> date;

def all_beds -> list[Bed];

def all_plants -> list[Plant];

def find_bed(name: str) -> Bed;

def find_plant(name: str) -> Plant;

def plantings_in(bed: Bed) -> list[Planting];

def plant_of(p: Planting) -> Plant;

def bed_of(p: Planting) -> Bed;

def all_plantings -> list[Planting];

def used(bed: Bed) -> int;

def helps(a: Plant, b: Plant) -> bool;

def harms(a: Plant, b: Plant) -> bool;

def plants_in(bed: Bed) -> list[Plant];

def conflicts(bed: Bed, plant: Plant) -> list[str];

def clear_garden;

def new_plant(name: str, water_every: int, harvest_after: int) -> Plant;

def new_bed(name: str, room: int) -> Bed;

def link(a: Plant, kind: str, b: Plant);

def seed_builtin;

def add_bed(name: str, room: int) -> str;

def remove_bed(name: str) -> str;

def add_plant(name: str, water_every: int, harvest_after: int) -> str;

def add_pair(first: str, kind: str, second: str, both_ways: bool = False) -> str;

def plant_in(bed_name: str, plant_name: str, count: int, on: str, anyway: bool = False) -> str;

def unplant(bed_name: str, plant_name: str, count: int = 0) -> str;

def mark_watered(bed_name: str, plant_name: str, on: str) -> str;
