"""Every read and change of the garden as text: what the plain commands print and what the assistant's tools return.

A `Keeper` holds the garden, the day it takes as today, and the file it saves to after each
change. An empty `path` keeps the garden in memory only, which is what the tests use.
"""

import from datetime { date }

obj Keeper {
    has garden: Garden,
        today: date,
        path: str = "";

    def keep;
    def list_beds -> str;
    def list_plants -> str;
    def list_pairs(plant: str) -> str;
    def list_plantings(bed: str) -> str;
    def add_bed(name: str, size: int) -> str;
    def remove_bed(name: str) -> str;
    def add_plant(name: str, water_every: int, harvest_after: int) -> str;
    def add_pair(first: str, second: str, relation: str) -> str;
    def plant(plant: str, bed: str, count: int, planted: str, confirmed: bool) -> str;
    def remove_planting(id: int) -> str;
    def record_watering(ids: list[int], bed: str, all_due: bool) -> str;
    def needs_water -> str;
    def ready_to_harvest -> str;
    def what_fits(bed: str) -> str;
    def affected(plant: str, bed: str) -> str;
}

def open_keeper(path: str, today: date) -> Keeper;
def describe(p: Planting) -> str;
def plural(n: int, word: str) -> str;

sem Keeper.list_beds = "List every bed: its name, how many plants it has room for, how many are in "
    "it, and what.";
sem Keeper.list_plants = "List every plant the garden knows: days between watering and days to "
    "harvest.";
sem Keeper.list_pairs = "List which plants help or harm each other when they share a bed.";
sem Keeper.list_pairs.plant = "Only the pairs this plant is in, or an empty string for every pair.";
sem Keeper.list_plantings = "List the plantings, each with its number, plant, count, bed, planting "
    "date and last watering.";
sem Keeper.list_plantings.bed = "Only this bed's plantings, or an empty string for every bed.";
sem Keeper.add_bed = "Add a new bed. Only when the user asks for a new bed.";
sem Keeper.add_bed.name = "The bed's name, such as 'bed 3' or 'herb bed'.";
sem Keeper.add_bed.size = "How many plants the bed has room for.";
sem Keeper.remove_bed = "Remove a bed and everything planted in it. Only when the user asks to "
    "remove that bed.";
sem Keeper.add_plant = "Teach the garden a new kind of plant. Only when the user asks for it.";
sem Keeper.add_plant.water_every = "Days between waterings.";
sem Keeper.add_plant.harvest_after = "Days from planting to harvest.";
sem Keeper.add_pair = "Record that two plants help, or harm, each other when they share a bed.";
sem Keeper.add_pair.relation = "'helps' or 'harms'.";
sem Keeper.plant = "Plant some of a plant in a bed. Refuses when the bed has no room, and refuses "
    "when the plant harms something already in the bed unless confirmed is true.";
sem Keeper.plant.plant = "The plant's name, such as 'tomato'.";
sem Keeper.plant.bed = "The bed's name, exactly as the user or list_beds gives it.";
sem Keeper.plant.count = "How many plants.";
sem Keeper.plant.planted = "The planting date as YYYY-MM-DD, or an empty string for today.";
sem Keeper.plant.confirmed = "True only after the user, told which plants harm each other, has "
    "said to plant it anyway.";
sem Keeper.remove_planting = "Take a planting out of its bed, by its number.";
sem Keeper.remove_planting.id = "The planting's number, as list_plantings gives it.";
sem Keeper.record_watering = "Record that plantings were watered today.";
sem Keeper.record_watering.ids = "The numbers of the plantings watered; empty when a bed says "
    "which.";
sem Keeper.record_watering.bed = "Every planting in this bed was watered, or an empty string.";
sem Keeper.record_watering.all_due = "True when the user watered everything that needed water "
    "today.";
sem Keeper.needs_water = "What needs water today: every planting whose days between watering have "
    "passed since it was last watered, or planted.";
sem Keeper.ready_to_harvest = "What is ready to harvest today: every planting whose days to "
    "harvest have passed since it was planted.";
sem Keeper.what_fits = "What can go in a bed, given what is already there: how much room is left, "
    "the plants that help what is there, those that neither help nor harm, and those to keep out "
    "because they harm what is there.";
sem Keeper.what_fits.bed = "The bed's name.";
sem Keeper.affected = "What removing a plant (or one planting) would affect: every planting it "
    "helps in the same bed, every planting those help, and so on, each listed once.";
sem Keeper.affected.plant = "The plant's name, such as 'basil', or a planting's number written as "
    "'#3'.";
sem Keeper.affected.bed = "Only the plant's plantings in this bed, or an empty string for every "
    "bed it is in.";
