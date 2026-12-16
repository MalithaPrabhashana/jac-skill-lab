"""The garden as a graph: beds, plants, which plants help or harm each other, and plantings, kept in a JSON file.

A `Garden` node holds every `Bed` and `Plant`. A `Planting` hangs off its bed by `Holds` and
points at its plant by `Of`. `Helps` and `Harms` join plants, one edge each way for every pair.
"""

import json;
import os;
import from datetime { date }

obj UnknownName(Exception) {}

obj Refused(Exception) {}

obj Clash(Refused) {}

enum Relation {
    HELPS = "helps",
    HARMS = "harms",
}

obj Pair {
    has first: str,
        second: str,
        relation: Relation;
}

node Bed {
    has name: str,
        size: int;

    def plantings -> list[Planting];
}

node Plant {
    has name: str,
        water_every: int,
        harvest_after: int;

    def helps -> list[Plant];
}

node Planting {
    has id: int,
        count: int,
        planted: date,
        watered: date | None = None;

    def kind -> Plant;
    def bed -> Bed;
}

edge Holds: Bed --> Planting {}

edge Of: Planting --> Plant {}

edge Helps: Plant --> Plant {}

edge Harms: Plant --> Plant {}

node Garden {
    has next_id: int = 1;

    def beds -> list[Bed];
    def plants -> list[Plant];
    def plantings -> list[Planting];
    def find_bed(name: str) -> Bed;
    def find_plant(name: str) -> Plant;
    def find_planting(id: int) -> Planting;
    def used(bed: Bed) -> int;
    def add_bed(name: str, size: int) -> Bed;
    def remove_bed(name: str) -> list[Planting];
    def add_plant(name: str, water_every: int, harvest_after: int) -> Plant;
    def add_pair(first: str, second: str, relation: Relation) -> Pair;
    def relation(first: Plant, second: Plant) -> Relation | None;
    def pairs -> list[Pair];
    def clashes(kind: Plant, bed: Bed) -> list[Plant];
    def put(kind: Plant, bed: Bed, count: int, planted: date, confirmed: bool) -> Planting;
    def take_out(id: int) -> Planting;
    def water(planting: Planting, day: date);
    def to_json -> dict[str, any];
    def save(path: str);
}

def parse_day(text: str) -> date;
def starter_garden -> Garden;
def garden_from_json(data: dict[str, any]) -> Garden;
def load_garden(path: str) -> Garden;
