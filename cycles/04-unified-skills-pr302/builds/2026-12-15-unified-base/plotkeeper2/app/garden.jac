"""The garden: beds, plants, which plants help or harm each other, plantings, and the file that keeps them."""

import json;
import os;
import from datetime { date }

glob GARDEN_FILE: str = "plotkeeper.json";

obj GardenError(Exception) {}

obj NotFound(GardenError) {}

obj Refused(GardenError) {}

obj HarmWarning(Refused) {
    has plant: str,
        bed: str,
        harmed: list[str];

    def __str__ -> str;
}

node Garden {}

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
        planted: date,
        watered: date | None = None;
}

edge HasBed: Garden --> Bed {}

edge Knows: Garden --> Plant {}

edge Holds: Bed --> Planting {}

edge Of: Planting --> Plant {}

edge Helps: Plant --> Plant {}

edge Harms: Plant --> Plant {}

glob BUILTIN_PLANTS: list[tuple[str, int, int]] = [
    ("tomato", 2, 75),
    ("basil", 2, 60),
    ("carrot", 3, 70),
    ("onion", 4, 100),
    ("bean", 3, 60),
    ("corn", 3, 85),
    ("squash", 3, 55),
    ("lettuce", 2, 45),
    ("cucumber", 2, 60),
    ("potato", 4, 90),
    ("marigold", 3, 50),
    ("fennel", 3, 80),
    ("cabbage", 3, 80),
    ("strawberry", 2, 90),
    ("pepper", 2, 70),
    ("garlic", 5, 180),
    ("radish", 2, 25),
    ("spinach", 2, 40),
];

glob BUILTIN_HELPS: list[tuple[str, str]] = [
    ("basil", "tomato"),
    ("marigold", "tomato"),
    ("garlic", "tomato"),
    ("carrot", "onion"),
    ("onion", "carrot"),
    ("bean", "corn"),
    ("corn", "bean"),
    ("squash", "corn"),
    ("bean", "squash"),
    ("radish", "cucumber"),
    ("marigold", "pepper"),
    ("basil", "pepper"),
    ("onion", "cabbage"),
    ("spinach", "strawberry"),
    ("lettuce", "radish"),
];

glob BUILTIN_HARMS: list[tuple[str, str]] = [
    ("fennel", "tomato"),
    ("fennel", "bean"),
    ("fennel", "pepper"),
    ("onion", "bean"),
    ("garlic", "bean"),
    ("potato", "tomato"),
    ("tomato", "potato"),
    ("cucumber", "potato"),
    ("cabbage", "strawberry"),
    ("strawberry", "cabbage"),
];

def garden -> Garden;

def new_garden -> Garden;

def seed_garden -> Garden;

def beds -> list[Bed];

def plants -> list[Plant];

def plantings_in(bed: Bed) -> list[Planting];

def plant_of(planting: Planting) -> Plant;

def bed_of(planting: Planting) -> Bed;

def used(bed: Bed) -> int;

def room_left(bed: Bed) -> int;

def plants_in(bed: Bed) -> list[Plant];

def helps(a: Plant, b: Plant) -> bool;

def harms(a: Plant, b: Plant) -> bool;

def clash(a: Plant, b: Plant) -> bool;

def bed_key(name: str) -> str;

def find_bed(name: str) -> Bed;

def plant_key(name: str) -> str;

def find_plant(name: str) -> Plant;

def add_bed(name: str, room: int) -> Bed;

def remove_bed(name: str) -> int;

def resize_bed(name: str, room: int) -> Bed;

def add_plant(name: str, water_every: int, harvest_after: int) -> Plant;

def add_pair(a: str, b: str, helpful: bool) -> str;

def harmed_by_planting(kind: Plant, bed: Bed) -> list[str];

def plant(name: str, bed_name: str, count: int, on: date, force: bool = False) -> Planting;

def unplant(name: str, bed_name: str, count: int = 0) -> int;

def water(bed_name: str, name: str, on: date) -> int;

def garden_to_json -> dict[str, any];

def garden_from_json(data: dict[str, any]) -> Garden;

def load_garden(path: str = GARDEN_FILE) -> Garden;

def save_garden(path: str = GARDEN_FILE);

def describe_beds -> str;

def describe_plants -> str;

def describe_pairs(name: str = "") -> str;
