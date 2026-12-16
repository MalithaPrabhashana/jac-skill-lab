"""The garden as a graph: beds, plants, which plants help or harm each other, and what is planted where and when."""

import from datetime { date }

obj UnknownName(Exception) {}

obj Refused(Exception) {}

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

edge Holds: Bed --> Planting {}

edge Of: Planting --> Plant {}

edge Helps: Plant --> Plant {}

edge Harms: Plant --> Plant {}

def clean(text: str) -> str;

def iso(text: str) -> str;

def beds -> list[Bed];

def plants -> list[Plant];

def find_bed(called: str) -> Bed;

def find_plant(called: str) -> Plant;

def plantings_in(bed: Bed) -> list[Planting];

def kind_of(planting: Planting) -> Plant;

def bed_of(planting: Planting) -> Bed;

def plantings_of(plant: Plant) -> list[Planting];

def used(bed: Bed) -> int;

def helps(plant: Plant) -> list[Plant];

def helped_by(plant: Plant) -> list[Plant];

def enemies(plant: Plant) -> list[Plant];

def conflicts(plant: Plant, bed: Bed) -> list[str];

def add_bed(name: str, room: int) -> Bed;

def remove_bed(called: str) -> str;

def add_plant(name: str, water_every: int, harvest_after: int) -> Plant;

def add_pair(first: str, how: str, second: str) -> str;

def put(plant_name: str, bed_name: str, count: int, on: str, force: bool) -> Planting;

def take_out(plant_name: str, bed_name: str, count: int | None) -> int;

def record_watering(bed_name: str, plant_name: str, on: str) -> int;

def clear;

def seed;
