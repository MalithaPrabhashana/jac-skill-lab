"""The garden: beds, plants, which plants help or harm each other, plantings, and the file that keeps them."""

import json;
import os;
import from datetime { date, timedelta }

glob GARDEN_FILE: str = "plotkeeper.json";

obj GardenError(Exception) {}

obj WrongName(GardenError) {}

obj Refused(GardenError) {}

node Garden {
    has path: str = "";

    def beds -> list[Bed];
    def plants -> list[Plant];
    def plantings -> list[Planting];
    def bed(name: str) -> Bed;
    def plant(name: str) -> Plant;
    def add_bed(name: str, room: int) -> Bed;
    def remove_bed(name: str) -> int;
    def add_plant(name: str, water_every: int, harvest_after: int) -> Plant;
    def relate(first: str, kind: str, second: str) -> str;
    def conflicts(bed: Bed, plant: Plant) -> list[str];
    def put(bed_name: str, plant_name: str, count: int, on: date, force: bool = False) -> Planting;
    def take_out(bed_name: str, plant_name: str, count: int = 0) -> int;
    def record_watering(bed_name: str, plant_name: str, on: date) -> int;
    def save;
}

node Bed {
    has name: str,
        room: int;

    def plantings -> list[Planting];
    def used -> int;
    def free -> int;
}

node Plant {
    has name: str,
        water_every: int,
        harvest_after: int;

    def helps -> list[Plant];
    def harms -> list[Plant];
    def helped_by -> list[Plant];
    def harmed_by -> list[Plant];
}

node Planting {
    has count: int,
        planted: str,
        watered: str;

    def bed -> Bed;
    def plant -> Plant;
    def planted_on -> date;
    def watered_on -> date;
    def next_water -> date;
    def harvest_on -> date;
    def label -> str;
}

edge HasBed: Garden --> Bed {}

edge HasPlant: Garden --> Plant {}

edge Helps: Plant --> Plant {}

edge Harms: Plant --> Plant {}

edge Holds: Bed --> Planting {}

edge Of: Planting --> Plant {}

glob STARTER_PLANTS: list[tuple[str, int, int]] = [
    ("tomato", 2, 75),
    ("basil", 2, 60),
    ("carrot", 3, 70),
    ("onion", 4, 100),
    ("lettuce", 2, 45),
    ("cucumber", 2, 60),
    ("bean", 3, 55),
    ("pea", 3, 60),
    ("corn", 3, 85),
    ("squash", 3, 55),
    ("marigold", 3, 50),
    ("fennel", 4, 90),
    ("potato", 5, 90),
    ("garlic", 5, 240),
    ("cabbage", 2, 80),
];

glob STARTER_HELPS: list[tuple[str, str]] = [
    ("basil", "tomato"),
    ("marigold", "tomato"),
    ("tomato", "carrot"),
    ("carrot", "onion"),
    ("onion", "carrot"),
    ("bean", "corn"),
    ("corn", "squash"),
    ("squash", "bean"),
    ("marigold", "cucumber"),
    ("garlic", "tomato"),
    ("lettuce", "carrot"),
    ("onion", "cabbage"),
];

glob STARTER_HARMS: list[tuple[str, str]] = [
    ("fennel", "tomato"),
    ("fennel", "bean"),
    ("onion", "bean"),
    ("onion", "pea"),
    ("garlic", "bean"),
    ("garlic", "pea"),
    ("potato", "tomato"),
    ("cucumber", "potato"),
    ("cabbage", "tomato"),
];

def parse_day(text: str) -> date;

def plant_key(name: str) -> str;

def starter_garden(path: str) -> Garden;

def load_garden(folder: str = "") -> Garden;
