"""The garden: its beds, plants, which plants help or harm each other, plantings, and the file it is kept in."""

import json;
import os;
import from datetime { date }

obj GardenError(Exception) {}

obj WrongName(GardenError) {}

obj BadValue(GardenError) {}

obj Refused(GardenError) {}

obj Clash(Refused) {}

node Garden {}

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
    has count: int,
        planted: str,
        watered: str = "";
}

edge Holds: Bed --> Planting {}

edge Of: Planting --> Plant {}

edge Helps: Plant --> Plant {}

edge Harms: Plant --> Plant {}

obj PlantingView {
    has bed: str,
        plant: str,
        count: int,
        planted: str,
        watered: str;
}

obj BedView {
    has name: str,
        room: int,
        used: int,
        plantings: list[PlantingView] = [];
}

obj PlantView {
    has name: str,
        water_days: int,
        harvest_days: int;
}

obj PairView {
    has first: str,
        relation: str,
        second: str;
}

glob BUILT_IN_PLANTS: list[tuple[str, int, int]] = [
    ("tomato", 2, 75),
    ("basil", 2, 30),
    ("carrot", 3, 70),
    ("onion", 4, 100),
    ("bean", 3, 60),
    ("corn", 3, 80),
    ("squash", 3, 55),
    ("cucumber", 2, 60),
    ("lettuce", 2, 45),
    ("pepper", 3, 70),
    ("cabbage", 3, 80),
    ("dill", 4, 50),
    ("marigold", 4, 50),
    ("potato", 5, 90),
    ("garlic", 6, 180),
    ("strawberry", 2, 90),
];

glob BUILT_IN_PAIRS: list[tuple[str, str, str]] = [
    ("basil", "helps", "tomato"),
    ("basil", "helps", "pepper"),
    ("marigold", "helps", "tomato"),
    ("tomato", "helps", "carrot"),
    ("carrot", "helps", "onion"),
    ("onion", "helps", "carrot"),
    ("onion", "helps", "lettuce"),
    ("bean", "helps", "corn"),
    ("corn", "helps", "squash"),
    ("squash", "helps", "bean"),
    ("dill", "helps", "cabbage"),
    ("dill", "helps", "cucumber"),
    ("garlic", "helps", "strawberry"),
    ("tomato", "harms", "potato"),
    ("bean", "harms", "onion"),
    ("bean", "harms", "garlic"),
    ("cabbage", "harms", "strawberry"),
    ("potato", "harms", "cucumber"),
    ("dill", "harms", "carrot"),
    ("pepper", "harms", "bean"),
];

def new_garden -> Garden;

def load_garden(path: str) -> Garden;

def save_garden(g: Garden, path: str);

def clean(name: str) -> str;

def find_bed(g: Garden, called: str) -> Bed;

def find_plant(g: Garden, called: str) -> Plant;

def check_date(text: str) -> str;

def plant_of(p: Planting) -> Plant;

def bed_of(p: Planting) -> Bed;

def view(p: Planting) -> PlantingView;

def used(b: Bed) -> int;

def list_beds(g: Garden) -> list[BedView];

def list_plants(g: Garden) -> list[PlantView];

def list_pairs(g: Garden) -> list[PairView];

def add_bed(g: Garden, name: str, room: int) -> BedView;

def remove_bed(g: Garden, name: str) -> BedView;

def add_plant(g: Garden, name: str, water_days: int, harvest_days: int) -> PlantView;

def add_pair(g: Garden, first: str, relation: str, second: str) -> PairView;

def harmed_neighbours(b: Bed, p: Plant) -> list[str];

def plant(
    g: Garden, bed: str, plant_name: str, count: int, on: str, confirmed: bool = False
) -> PlantingView;

def unplant(g: Garden, bed: str, plant_name: str, count: int = 0) -> list[PlantingView];

def mark_watered(g: Garden, bed: str, plant_name: str, on: str) -> list[PlantingView];
