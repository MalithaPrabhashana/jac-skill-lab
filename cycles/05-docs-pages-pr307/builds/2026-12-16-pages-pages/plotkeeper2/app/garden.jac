"""The garden: beds, plants, which plants help or harm each other, plantings, and the file they are kept in.

Every change goes through the functions here, which raise NotFound for a name the garden does not
have and Refused for a change it will not make, so the commands and the assistant act alike.
"""
import json;
import os;
import from datetime { date, timedelta }

obj NotFound(Exception) {}

obj Refused(Exception) {}

node Bed {
    has name: str,
        capacity: int;
}

node Plant {
    has name: str,
        water_every: int,
        days_to_harvest: int;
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

obj Clash {
    has newcomer: str,
        neighbour: str,
        harmer: str,
        harmed: str;
}

glob DATA_FILE: str = "plotkeeper.json",
     garden_path: str = "";

def builtin_plants -> list[tuple[str, int, int]];
def builtin_pairs -> list[tuple[str, str, str]];

def today_iso -> str;
def parse_day(text: str) -> date;
def day_or_today(text: str) -> str;

def clean(name: str) -> str;
def beds -> list[Bed];
def plants -> list[Plant];
def plantings -> list[Planting];
def find_bed(called: str) -> Bed;
def find_plant(called: str) -> Plant;
def bed_of(p: Planting) -> Bed;
def plant_of(p: Planting) -> Plant;
def plantings_in(b: Bed) -> list[Planting];
def used(b: Bed) -> int;
def helps(a: Plant, b: Plant) -> bool;
def harms(a: Plant, b: Plant) -> bool;
def clashes(newcomer: Plant, b: Bed) -> list[Clash];

def add_bed(name: str, capacity: int) -> Bed;
def remove_bed(name: str) -> int;
def add_plant(name: str, water_every: int, days_to_harvest: int) -> Plant;
def add_pair(first: str, relation: str, second: str) -> str;
def plant_in(
    plant_name: str, bed_name: str, count: int, when: str = "", anyway: bool = False
) -> Planting;
def unplant(plant_name: str, bed_name: str, count: int = 0) -> int;
def record_watering(bed_name: str = "", plant_name: str = "", when: str = "") -> int;

def seed;
def clear;
def load_garden(path: str);
def save_garden;
def open_garden(path: str = "");
