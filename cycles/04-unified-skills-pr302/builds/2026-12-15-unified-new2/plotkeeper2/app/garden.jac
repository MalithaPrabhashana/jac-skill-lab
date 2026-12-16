"""The garden: beds, plants, which plants help or harm each other, plantings, and the file it is kept in.

Beds and plants hang off root. A planting is a node a bed holds, with an edge to its plant. Helps and Harms are
edges between plants: `a +>:Helps:+> b` says a helps b when they share a bed.
"""

import json;
import os;
import from datetime { date, timedelta }

glob garden_path: str = "plotkeeper.json";

obj UnknownName(Exception) {}

obj Refused(Exception) {}

obj BadDate(Exception) {}

obj Harmful(Refused) {}

node Bed {
    has name: str,
        room: int;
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

edge Helps: Plant --> Plant {}

edge Harms: Plant --> Plant {}

edge Holds: Bed --> Planting {}

edge Of: Planting --> Plant {}

def today -> str;

def check_day(text: str) -> str;

def day_after(day: str, days: int) -> str;

def norm(text: str) -> str;

def beds -> list[Bed];

def plants -> list[Plant];

def find_bed(called: str) -> Bed;

def find_plant(called: str) -> Plant;

def plantings_in(bed: Bed) -> list[Planting];

def all_plantings -> list[Planting];

def plant_of(p: Planting) -> Plant;

def bed_of(p: Planting) -> Bed;

def used(bed: Bed) -> int;

def free(bed: Bed) -> int;

def describe(p: Planting) -> str;

def helps(a: Plant, b: Plant) -> bool;

def harms(a: Plant, b: Plant) -> bool;

def clashes_with(plant: Plant, bed: Bed) -> list[str];

def make_bed(called: str, room: int) -> Bed;

def drop_bed(called: str) -> int;

def make_plant(called: str, water_every: int, harvest_days: int) -> Plant;

def relate(first: str, kind: str, second: str) -> str;

def put(plant_name: str, bed_name: str, count: int, on: str = "", anyway: bool = False) -> Planting;

def pull(plant_name: str, bed_name: str, count: int = 0) -> int;

def water_bed(bed_name: str, plant_name: str = "", on: str = "") -> list[Planting];

def seed;

def snapshot -> dict[str, any];

def restore(data: dict[str, any]);

def wipe;

def open_garden(path: str = "");

def keep;
