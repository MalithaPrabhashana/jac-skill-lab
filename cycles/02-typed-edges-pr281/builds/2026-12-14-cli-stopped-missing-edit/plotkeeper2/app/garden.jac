"""The garden as a graph: beds, plants, plantings and companions, kept in plotkeeper.json in the current folder."""

import json;
import os;
import from datetime { date, timedelta }

glob GARDEN_FILE: str = "plotkeeper.json";

glob BUILTIN_PLANTS: list[tuple[str, int, int]] = [
    ("tomato", 2, 70),
    ("basil", 2, 30),
    ("carrot", 3, 75),
    ("onion", 4, 100),
    ("lettuce", 2, 45),
    ("bean", 3, 60),
    ("pea", 3, 65),
    ("cucumber", 2, 55),
    ("corn", 3, 90),
    ("squash", 3, 60),
    ("marigold", 4, 50),
    ("garlic", 5, 240),
    ("cabbage", 3, 80),
    ("potato", 4, 100),
    ("pepper", 2, 75),
    ("radish", 2, 25),
    ("dill", 3, 40),
    ("fennel", 3, 90),
];

glob BUILTIN_PAIRS: list[tuple[str, str, str]] = [
    ("basil", "helps", "tomato"),
    ("marigold", "helps", "tomato"),
    ("tomato", "helps", "pepper"),
    ("carrot", "helps", "onion"),
    ("onion", "helps", "carrot"),
    ("bean", "helps", "corn"),
    ("corn", "helps", "squash"),
    ("squash", "helps", "corn"),
    ("radish", "helps", "cucumber"),
    ("dill", "helps", "cabbage"),
    ("lettuce", "helps", "radish"),
    ("marigold", "helps", "pepper"),
    ("onion", "harms", "bean"),
    ("onion", "harms", "pea"),
    ("garlic", "harms", "pea"),
    ("garlic", "harms", "bean"),
    ("fennel", "harms", "tomato"),
    ("potato", "harms", "tomato"),
    ("dill", "harms", "carrot"),
    ("cucumber", "harms", "potato"),
    ("cabbage", "harms", "tomato"),
];

obj GardenError(Exception) {}

obj NotFound(GardenError) {}

obj Refused(GardenError) {}

obj Conflict(Refused) {}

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

edge Of: Planting --> Plant {}

edge Helps: Plant --> Plant {}

edge Harms: Plant --> Plant {}

def today_iso -> str;

def check_date(text: str) -> str;

def days_after(day: str, days: int) -> str;

def name_forms(name: str) -> list[str];

def clean_name(name: str) -> str;

def all_beds -> list[Bed];

def all_plants -> list[Plant];

def maybe_bed(name: str) -> Bed | None;

def find_bed(name: str) -> Bed;

def maybe_plant(name: str) -> Plant | None;

def find_plant(name: str) -> Plant;

def bed_of(p: Planting) -> Bed;

def plant_of(p: Planting) -> Plant;

def plantings_in(b: Bed) -> list[Planting];

def all_plantings -> list[Planting];

def used_room(b: Bed) -> int;

def room_left(b: Bed) -> int;

def plants_in(b: Bed) -> list[Plant];

def helps(a: Plant, b: Plant) -> bool;

def harms(a: Plant, b: Plant) -> bool;

def harm_notes(b: Bed, plant: Plant) -> list[str];

def make_bed(name: str, size: int) -> Bed;

def make_plant(name: str, water_every: int, harvest_after: int) -> Plant;

def link(a: Plant, relation: str, b: Plant);

def make_planting(b: Bed, plant: Plant, count: int, planted: str, watered: str) -> Planting;

def seed_builtins;

def garden_path -> str;

def load_garden;

def save_garden;

def add_bed(name: str, size: int) -> Bed;

def remove_bed(name: str) -> str;

def add_plant(name: str, water_every: int, harvest_after: int) -> Plant;

def add_pair(first: str, relation: str, second: str) -> str;

def plant_in(
    bed_name: str, plant_name: str, count: int, on: str = "", anyway: bool = False
) -> Planting;

def unplant(bed_name: str, plant_name: str, count: int = 0) -> int;

def water(bed_name: str, plant_name: str = "", on: str = "") -> list[Planting];

def water_due(p: Planting) -> str;

def harvest_on(p: Planting) -> str;

def describe_planting(p: Planting) -> str;

def describe_bed(b: Bed) -> str;

def describe_plant(p: Plant) -> str;

def describe_pairs(plant_name: str = "") -> list[str];
