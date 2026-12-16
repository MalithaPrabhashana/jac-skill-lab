"""The garden: beds, plants, which plants help or harm each other, plantings, and the file that keeps them.

Beds and plants hang off root. A planting hangs off its bed by Holds and points at its plant by Grows.
Helps and Harms join plants: `a ->:Helps:-> b` means a helps b when they share a bed.
"""
import json;
import os;
import from datetime { date, timedelta }

obj NotFound(Exception) {}

obj Refused(Exception) {}

glob garden_path: str = "",
     today_text: str = "",
     next_planting: int = 1;

glob GARDEN_FILE: str = "plotkeeper.json";

node Bed {
    has name: str,
        size: int;
}

node Plant {
    has name: str,
        water_days: int,
        harvest_days: int;
}

node Planting {
    has num: int,
        count: int,
        planted: str,
        watered: str = "";
}

edge Helps: Plant --> Plant {}

edge Harms: Plant --> Plant {}

edge Holds: Bed --> Planting {}

edge Grows: Planting --> Plant {}

glob BUILTIN_PLANTS: list[tuple[str, int, int]] = [
    ("tomato", 2, 75),
    ("basil", 2, 30),
    ("carrot", 3, 70),
    ("onion", 4, 100),
    ("garlic", 5, 240),
    ("lettuce", 2, 45),
    ("cucumber", 2, 55),
    ("bean", 3, 60),
    ("pea", 3, 60),
    ("corn", 3, 85),
    ("squash", 3, 60),
    ("potato", 5, 90),
    ("pepper", 3, 70),
    ("cabbage", 3, 80),
    ("dill", 4, 40),
    ("marigold", 4, 50),
];

glob BUILTIN_PAIRS: list[tuple[str, str, str]] = [
    ("basil", "helps", "tomato"),
    ("basil", "helps", "pepper"),
    ("marigold", "helps", "tomato"),
    ("marigold", "helps", "pepper"),
    ("tomato", "helps", "carrot"),
    ("onion", "helps", "carrot"),
    ("carrot", "helps", "onion"),
    ("pea", "helps", "carrot"),
    ("bean", "helps", "corn"),
    ("corn", "helps", "bean"),
    ("squash", "helps", "corn"),
    ("bean", "helps", "squash"),
    ("dill", "helps", "cabbage"),
    ("dill", "helps", "lettuce"),
    ("lettuce", "helps", "carrot"),
    ("onion", "harms", "bean"),
    ("onion", "harms", "pea"),
    ("garlic", "harms", "bean"),
    ("garlic", "harms", "pea"),
    ("potato", "harms", "tomato"),
    ("tomato", "harms", "potato"),
    ("cucumber", "harms", "potato"),
    ("dill", "harms", "carrot"),
    ("cabbage", "harms", "tomato"),
];

def clean_name(text: str) -> str;

def use_today(text: str);

def today -> date;

def parse_day(text: str) -> date;

def beds -> list[Bed];

def plants -> list[Plant];

def plantings -> list[Planting];

def plantings_in(b: Bed) -> list[Planting];

def plantings_of(p: Plant) -> list[Planting];

def plant_of(p: Planting) -> Plant;

def bed_of(p: Planting) -> Bed;

def find_bed(called: str) -> Bed;

def find_plant(called: str) -> Plant;

def find_planting(num: int) -> Planting;

def used(b: Bed) -> int;

def room(b: Bed) -> int;

def plants_in(b: Bed) -> list[Plant];

def helps(a: Plant, b: Plant) -> bool;

def harms(a: Plant, b: Plant) -> bool;

def conflicts(p: Plant, b: Bed) -> list[str];

def add_bed(called: str, size: int) -> Bed;

def remove_bed(called: str) -> str;

def resize_bed(called: str, size: int) -> Bed;

def add_plant(called: str, water_days: int, harvest_days: int) -> Plant;

def add_pair(first: str, relation: str, second: str) -> str;

def plant_in(
    plant_name: str, bed_name: str, count: int, on: str = "", force: bool = False
) -> Planting;

def unplant(num: int, count: int = 0) -> str;

def record_watering(nums: list[int], on: str = "") -> str;

def describe_planting(p: Planting) -> str;

def bed_lines -> str;

def plant_lines -> str;

def pair_lines -> str;

def planting_lines -> str;

def seed_garden;

def open_garden(path: str);

def garden_data -> dict[str, any];

def save_garden;
