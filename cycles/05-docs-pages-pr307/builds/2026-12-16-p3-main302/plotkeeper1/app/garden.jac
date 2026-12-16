"""The garden as a graph: beds, plants, which plants help or harm each other, plantings, and the file it is kept in."""

import json;
import os;
import from datetime { date, timedelta }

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
    has num: int,
        count: int,
        planted: str,
        watered: str;
}

node Counter {
    has next_num: int = 1;
}

edge Helps: Plant --> Plant {}

edge Harms: Plant --> Plant {}

edge Holds: Bed --> Planting {}

edge Grows: Planting --> Plant {}

obj UnknownName(Exception) {}

obj Refused(Exception) {}

glob DATA_FILE: str = "plotkeeper.json",
     today_text: str = "";

glob BUILTIN_PLANTS: list[tuple[str, int, int]] = [
    ("tomato", 2, 75),
    ("basil", 2, 60),
    ("carrot", 3, 70),
    ("onion", 4, 100),
    ("lettuce", 2, 45),
    ("bean", 3, 60),
    ("pea", 3, 60),
    ("cucumber", 2, 55),
    ("marigold", 4, 50),
    ("potato", 4, 90),
    ("pepper", 3, 80),
    ("garlic", 5, 180),
    ("cabbage", 3, 85),
    ("dill", 3, 50),
    ("radish", 2, 28),
    ("squash", 3, 60),
    ("corn", 3, 85),
    ("fennel", 3, 80),
];

glob BUILTIN_HELPS: list[tuple[str, str]] = [
    ("basil", "tomato"),
    ("marigold", "tomato"),
    ("carrot", "tomato"),
    ("onion", "carrot"),
    ("carrot", "onion"),
    ("bean", "corn"),
    ("corn", "bean"),
    ("bean", "squash"),
    ("marigold", "bean"),
    ("dill", "cabbage"),
    ("radish", "cucumber"),
    ("basil", "pepper"),
    ("lettuce", "radish"),
    ("garlic", "tomato"),
];

glob BUILTIN_HARMS: list[tuple[str, str]] = [
    ("fennel", "tomato"),
    ("fennel", "bean"),
    ("onion", "bean"),
    ("onion", "pea"),
    ("garlic", "bean"),
    ("garlic", "pea"),
    ("potato", "tomato"),
    ("dill", "carrot"),
    ("cucumber", "potato"),
    ("cabbage", "tomato"),
];

def set_today(day: str);

def today -> date;

def key(name: str) -> str;

def beds -> list[Bed];

def plants -> list[Plant];

def plantings -> list[Planting];

def bed_of(p: Planting) -> Bed;

def plant_of(p: Planting) -> Plant;

def plantings_in(b: Bed) -> list[Planting];

def room_left(b: Bed) -> int;

def bed_named(name: str) -> Bed | None;

def plant_named(name: str) -> Plant | None;

def find_bed(name: str) -> Bed;

def find_plant(name: str) -> Plant;

def find_planting(num: int) -> Planting;

def counter -> Counter;

def add_bed(name: str, room: int) -> Bed;

def remove_bed(name: str) -> str;

def add_plant(name: str, water_every: int, harvest_after: int) -> Plant;

def helps(a: Plant, b: Plant) -> bool;

def harms(a: Plant, b: Plant) -> bool;

def add_pair(first: str, relation: str, second: str) -> str;

def pairs -> list[tuple[str, str, str]];

def clashes(p: Plant, b: Bed) -> list[str];

def put_in(
    bed_name: str, plant_name: str, count: int, on: str = "", force: bool = False
) -> Planting;

def take_out(num: int) -> str;

def water(num: int, on: str = "") -> Planting;

def next_water(pl: Planting) -> date;

def harvest_day(pl: Planting) -> date;

def seed;

def data_path -> str;

def clear;

def load(path: str = "");

def save(path: str = "");
