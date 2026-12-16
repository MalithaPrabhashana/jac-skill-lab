"""The garden: beds, plants, which plants help or harm each other, and plantings, kept in a file.

Beds and plants hang off root. A Helps or Harms edge joins two plants; a bed Holds its plantings,
and each planting Grows one plant. The whole graph is written to plotkeeper.json in the folder
Plotkeeper is run in, and read back from it at the next run.
"""
import json;
import os;
import from datetime { date, timedelta }

glob garden_file: str = "plotkeeper.json",
     next_planting: int = 1;

obj UnknownName(Exception) {}

obj BadRequest(Exception) {}

obj Conflict(Exception) {}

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
        watered: str;
}

edge Helps: Plant --> Plant {}

edge Harms: Plant --> Plant {}

edge Holds: Bed --> Planting {}

edge Grows: Planting --> Plant {}

obj Pair {
    has giver: str,
        kind: str,
        taker: str;
}

def tidy(text: str) -> str;
def parse_day(text: str) -> date;
def day_text(day: date) -> str;
def days_from(start: str, days: int) -> date;

def seed_garden;
def clear_garden;
def load_garden(path: str = "");
def save_garden;
def garden_data -> dict[str, any];

def beds -> list[Bed];
def plants -> list[Plant];
def plantings -> list[Planting];
def pairs -> list[Pair];
def find_bed(name: str) -> Bed;
def find_plant(name: str) -> Plant;
def find_planting(id: int) -> Planting;
def plantings_in(bed: Bed) -> list[Planting];
def plant_of(planting: Planting) -> Plant;
def bed_of(planting: Planting) -> Bed;
def used_room(bed: Bed) -> int;
def helps(giver: Plant, taker: Plant) -> bool;
def harms(giver: Plant, taker: Plant) -> bool;
def harm_with(plant: Plant, bed: Bed) -> list[str];

def add_bed(name: str, room: int) -> Bed;
def remove_bed(name: str) -> int;
def add_plant(name: str, water_every: int, harvest_after: int) -> Plant;
def add_pair(giver: str, kind: str, taker: str) -> Pair;
def plant_in(plant: str, bed: str, count: int = 1, on: str = "", force: bool = False) -> Planting;
def unplant(plant: str, bed: str, count: int = 0) -> int;
def record_watering(bed: str, plant: str = "", on: str = "") -> list[Planting];

def planting_text(planting: Planting) -> str;
def beds_text -> str;
def plants_text -> str;
def pairs_text -> str;
def plantings_text -> str;
