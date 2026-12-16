"""The garden: beds, plants, which plants help or harm each other, plantings, and the file that keeps them."""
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
    has count: int,
        planted: str,
        watered: str;
}

edge Helps: Plant --> Plant {}

edge Harms: Plant --> Plant {}

edge Holds: Bed --> Planting {}

edge Grows: Planting --> Plant {}

obj UnknownName(Exception) {}

obj Refused(Exception) {}

obj HarmfulNeighbour(Refused) {}

glob garden_file: str = "plotkeeper.json",
     today_text: str = "";

def norm(text: str) -> str;
def set_today(text: str);
def today -> date;
def day(text: str) -> date;

def open_garden(path: str = "plotkeeper.json");
def save_garden;
def seed_garden;

def beds -> list[Bed];
def plants -> list[Plant];
def find_bed(called: str) -> Bed;
def find_plant(called: str) -> Plant;
def plantings_in(bed: Bed) -> list[Planting];
def all_plantings -> list[Planting];
def plant_of(planting: Planting) -> Plant;
def bed_of(planting: Planting) -> Bed;
def used_room(bed: Bed) -> int;
def free_room(bed: Bed) -> int;
def helps(a: Plant, b: Plant) -> bool;
def harms(a: Plant, b: Plant) -> bool;
def plants_in(bed: Bed) -> list[Plant];
def conflicts(plant: Plant, bed: Bed) -> list[str];

def add_bed(name: str, room: int) -> Bed;
def remove_bed(name: str);
def add_plant(name: str, water_every: int, harvest_after: int) -> Plant;
def add_pair(first: str, kind: str, second: str) -> str;
def remove_pair(first: str, kind: str, second: str) -> str;
def plant_in(
    plant_name: str, bed_name: str, count: int = 1, on: str = "", anyway: bool = False
) -> Planting;
def remove_from(bed_name: str, plant_name: str, count: int = 0) -> int;
def record_watering(bed_name: str, plant_name: str = "", on: str = "") -> int;

def water_due(p: Planting) -> date;
def harvest_due(p: Planting) -> date;
def describe_planting(p: Planting) -> str;
