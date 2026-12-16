"""The garden: its beds, the plants it knows, which plants help or harm each other, and what is planted where.

Beds and plants hang off root. A planting is a node of its own, held by its bed and leading to its plant,
so a bed's neighbours are one hop from any of its plantings.
"""

import from datetime { date, timedelta }

obj WrongName(Exception) {}

obj Refused(Exception) {}

obj Harmful(Refused) {}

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

glob pretend_today: str = "";

glob BUILTIN_PLANTS: list[tuple[str, int, int]] = [
    ("tomato", 2, 75),
    ("basil", 2, 60),
    ("carrot", 3, 70),
    ("onion", 4, 100),
    ("lettuce", 2, 45),
    ("bean", 3, 60),
    ("pea", 3, 65),
    ("cucumber", 2, 55),
    ("marigold", 4, 50),
    ("potato", 5, 90),
    ("cabbage", 3, 80),
    ("corn", 4, 85),
    ("squash", 3, 60),
    ("garlic", 5, 180),
    ("fennel", 4, 80),
    ("dill", 3, 50),
    ("radish", 2, 25),
    ("spinach", 2, 40),
    ("pepper", 2, 80),
    ("strawberry", 3, 90),
];

glob BUILTIN_HELPS: list[tuple[str, str]] = [
    ("basil", "tomato"),
    ("basil", "pepper"),
    ("marigold", "tomato"),
    ("marigold", "bean"),
    ("tomato", "carrot"),
    ("onion", "carrot"),
    ("carrot", "onion"),
    ("pea", "carrot"),
    ("bean", "corn"),
    ("corn", "bean"),
    ("squash", "corn"),
    ("bean", "squash"),
    ("dill", "cabbage"),
    ("radish", "cucumber"),
    ("radish", "lettuce"),
    ("garlic", "tomato"),
    ("spinach", "strawberry"),
];

glob BUILTIN_HARMS: list[tuple[str, str]] = [
    ("fennel", "tomato"),
    ("fennel", "bean"),
    ("onion", "bean"),
    ("onion", "pea"),
    ("garlic", "bean"),
    ("garlic", "pea"),
    ("potato", "tomato"),
    ("tomato", "potato"),
    ("cucumber", "potato"),
    ("dill", "carrot"),
    ("cabbage", "strawberry"),
];

def tidy(name: str) -> str;

def today_iso -> str;

def set_today(text: str);

def check_date(text: str) -> str;

def seed_builtins;

def clear_garden;

def beds -> list[Bed];

def plants -> list[Plant];

def find_bed(name: str) -> Bed;

def find_plant(name: str) -> Plant;

def add_bed(name: str, room: int) -> Bed;

def remove_bed(name: str) -> int;

def add_plant(name: str, water_every: int, harvest_after: int) -> Plant;

def add_pair(first: str, relation: str, second: str) -> str;

def plantings_in(b: Bed) -> list[Planting];

def plant_of(p: Planting) -> Plant;

def bed_of(p: Planting) -> Bed;

def used(b: Bed) -> int;

def helps(a: Plant, b: Plant) -> bool;

def harms(a: Plant, b: Plant) -> bool;

def conflicts(b: Bed, p: Plant) -> list[str];

def plant_in(plant_name: str, bed_name: str, count: int, on: str, despite_harm: bool) -> Planting;

def unplant(plant_name: str, bed_name: str, count: int) -> int;

def water(bed_name: str, plant_name: str, on: str) -> int;

def due_on(start: str, days: int) -> date;
