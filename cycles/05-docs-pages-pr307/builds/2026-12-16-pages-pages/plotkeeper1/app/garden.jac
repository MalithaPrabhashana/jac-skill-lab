"""The garden: its beds, plants, which plants help or harm each other, its plantings, and the file it is kept in."""

import json;
import os;
import from datetime { date, timedelta }

obj UnknownName(Exception) {}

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
    has id: int,
        count: int,
        planted: str,
        watered: str;
}

edge Holds: Bed --> Planting {}

edge Of: Planting --> Plant {}

edge Helps: Plant --> Plant {}

edge Harms: Plant --> Plant {}

glob FILE_NAME: str = "plotkeeper.json",
     garden_file: str = "",
     today_text: str = "",
     next_id: int = 1;

glob BUILT_IN_PLANTS: list[tuple[str, int, int]] = [
    ("tomato", 2, 75),
    ("basil", 2, 30),
    ("carrot", 3, 70),
    ("onion", 4, 100),
    ("lettuce", 2, 45),
    ("radish", 2, 25),
    ("bean", 3, 60),
    ("pea", 3, 60),
    ("cucumber", 2, 55),
    ("marigold", 4, 50),
    ("potato", 5, 90),
    ("cabbage", 3, 80),
    ("garlic", 5, 240),
    ("dill", 3, 40),
    ("corn", 4, 85),
    ("squash", 3, 60),
];

glob BUILT_IN_PAIRS: list[tuple[str, str, str]] = [
    ("basil", "helps", "tomato"),
    ("marigold", "helps", "tomato"),
    ("carrot", "helps", "tomato"),
    ("onion", "helps", "carrot"),
    ("carrot", "helps", "onion"),
    ("radish", "helps", "lettuce"),
    ("bean", "helps", "corn"),
    ("corn", "helps", "squash"),
    ("bean", "helps", "squash"),
    ("dill", "helps", "cabbage"),
    ("dill", "helps", "cucumber"),
    ("garlic", "helps", "tomato"),
    ("marigold", "helps", "bean"),
    ("onion", "harms", "bean"),
    ("onion", "harms", "pea"),
    ("garlic", "harms", "bean"),
    ("garlic", "harms", "pea"),
    ("potato", "harms", "tomato"),
    ("cabbage", "harms", "tomato"),
    ("dill", "harms", "carrot"),
    ("cucumber", "harms", "potato"),
];

def today -> date;

def set_today(text: str);

def clean(name: str) -> str;

def open_garden(folder: str);

def seed;

def load_from(data: dict[str, any]);

def to_data -> dict[str, any];

def save;

def all_beds -> list[Bed];

def all_plants -> list[Plant];

def all_plantings -> list[Planting];

def plantings_in(bed: Bed) -> list[Planting];

def plant_of(planting: Planting) -> Plant;

def bed_of(planting: Planting) -> Bed;

def used_room(bed: Bed) -> int;

def find_bed(name: str) -> Bed;

def find_plant(name: str) -> Plant;

def helps(a: Plant, b: Plant) -> bool;

def harms(a: Plant, b: Plant) -> bool;

def clashes(a: Plant, b: Plant) -> bool;

def link(a: Plant, kind: str, b: Plant);

def add_bed(name: str, room: int) -> Bed;

def remove_bed(name: str) -> int;

def add_plant(name: str, water_days: int, harvest_days: int) -> Plant;

def add_pair(a: str, kind: str, b: str);

def clashes_in(bed: Bed, plant: Plant) -> list[str];

def sow(bed_name: str, plant_name: str, count: int, on: str, anyway: bool) -> Planting;

def uproot(bed_name: str, plant_name: str, count: int) -> int;

def water_bed(bed_name: str, plant_name: str) -> int;

def water_due(p: Planting) -> date;

def harvest_due(p: Planting) -> date;

def describe(p: Planting) -> str;

def beds_text -> str;

def plants_text -> str;

def pairs_text -> str;
