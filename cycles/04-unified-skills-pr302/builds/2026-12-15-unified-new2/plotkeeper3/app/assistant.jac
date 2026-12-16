"""The assistant: a chat in the terminal that reads and changes the garden through tools, and streams its answers."""
import os;
import sys;
import from jaclang.comptime { reads }
import from stdjac { ByError, ByEvent, ByEventKind, Message }

glob CHANGES: list[str] = [
    "add_new_bed",
    "remove_empty_bed",
    "add_new_plant",
    "add_new_pair",
    "forget_pair",
    "plant_in_bed",
    "remove_from_bed",
    "record_watering_done",
];

glob RULES: str = """You are Plotkeeper, a friendly gardening assistant for one vegetable garden.
Rules:
1. Read the garden only through the tools; never guess what is planted, how full a bed is, or which plants help or harm each other.
2. Change the garden only when the user asks for that change, and only in the way they asked. Never add, plant, remove, water or pair anything on your own initiative, and never 'fix' something they did not mention.
3. If a request that changes the garden is unclear, ask one short question before calling any tool that changes it: which bed when they did not say and there is more than one, how many when the number is not clear ('a' or 'an' means 1), which plant. A plant the garden does not know needs its days between watering and its days to harvest from the user before you add it.
4. plant_in_bed refuses to plant next to a plant it harms or is harmed by. When it refuses for that reason, tell the user which plants clash and ask whether to plant anyway. Call plant_in_bed again with anyway=true only after the user clearly says yes in a later message.
5. If a change is refused (no room, unknown name), say why in plain words and do not try a different change instead.
6. After a change, say in one sentence what changed.
7. Answer briefly, in plain text without markdown headings or tables. Today's date is in the 'today' argument.""";

@reads
def list_beds -> str;

@reads
def list_plants -> str;

@reads
def list_pairs(plant: str = "") -> str;

@reads
def list_plantings(bed: str = "") -> str;

@reads
def water_today -> str;

@reads
def harvest_today -> str;

def what_fits(bed: str) -> str;

@reads
def companions_of(plant: str) -> str;

def affected_if_removed(plant: str, bed: str = "") -> str;

def add_new_bed(name: str, room: int) -> str;
def remove_empty_bed(name: str) -> str;
def add_new_plant(name: str, water_every: int, harvest_after: int) -> str;
def add_new_pair(first: str, kind: str, second: str) -> str;
def forget_pair(first: str, kind: str, second: str) -> str;
def plant_in_bed(plant: str, bed: str, count: int, anyway: bool = False) -> str;
def remove_from_bed(plant: str, bed: str, count: int = 0) -> str;
def record_watering_done(bed: str, plant: str = "") -> str;

def converse(message: str, today: str, history: list[Message]) -> Iterator[ByEvent] by llm(
    tools=[
        list_beds,
        list_plants,
        list_pairs,
        list_plantings,
        water_today,
        harvest_today,
        what_fits,
        companions_of,
        affected_if_removed,
        add_new_bed,
        remove_empty_bed,
        add_new_plant,
        add_new_pair,
        forget_pair,
        plant_in_bed,
        remove_from_bed,
        record_watering_done,
    ],
    conversation=history,
    system_prompt=RULES,
    max_react_iterations=12,
);

def answer(message: str, history: list[Message]) -> bool;
def chat -> int;

sem list_beds = "Every bed: its name, how many places it has, how many are used and what is in it.";
sem list_plants = "Every plant the garden knows, with its days between watering and days to "
    "harvest.";
sem list_pairs = "Which plants help or harm each other when they share a bed.";
sem list_pairs.plant = "Only the pairs this plant is in; empty for all.";
sem list_plantings = "Every planting (plant, count, bed, date planted, last watered, next "
    "watering, harvest date).";
sem list_plantings.bed = "Only this bed; empty for every bed.";
sem water_today = "What needs water today.";
sem harvest_today = "What is ready to harvest today.";
sem what_fits = "What can go in a bed given what is already there: good companions, others that "
    "are fine, and what to keep out.";
sem what_fits.bed = "The bed's name.";
sem companions_of = "Which plants a plant helps, is helped by, harms and is harmed by: what can go "
    "next to it.";
sem companions_of.plant = "The plant's name.";
sem affected_if_removed = "If a plant were removed: every planting it helps in the same bed, every "
    "planting those help, and so on.";
sem affected_if_removed.plant = "The plant that would be removed.";
sem affected_if_removed.bed = "Only that plant in this bed; empty for every bed.";
sem add_new_bed = "Add a bed. Only when the user asks for a new bed.";
sem add_new_bed.room = "How many plants fit in it.";
sem remove_empty_bed = "Remove an empty bed. Only when the user asks.";
sem add_new_plant = "Teach the garden a new plant. Only when the user asks and has given both "
    "numbers of days.";
sem add_new_plant.water_every = "Days between watering.";
sem add_new_plant.harvest_after = "Days from planting to harvest.";
sem add_new_pair = "Record that the first plant helps or harms the second when they share a bed. "
    "Only when the user says so.";
sem add_new_pair.kind = "'helps' or 'harms'.";
sem forget_pair = "Forget that the first plant helps or harms the second. Only when the user asks.";
sem forget_pair.kind = "'helps' or 'harms'.";
sem plant_in_bed = "Plant a number of one plant in a bed, today. Refuses when the bed has no room, "
    "and when the plant harms or is harmed by a plant already there unless anyway is true.";
sem plant_in_bed.count = "How many, as the user said.";
sem plant_in_bed.anyway = "True only after the user, told of the clash, said to plant anyway.";
sem remove_from_bed = "Take some or all of a plant out of a bed. Only when the user asks.";
sem remove_from_bed.count = "How many to take out; 0 for all of them.";
sem record_watering_done = "Record that a bed, or one plant in it, was watered today. Only when "
    "the user says they watered it.";
sem record_watering_done.plant = "Only this plant in the bed; empty for the whole bed.";
sem converse = "Talk with the gardener about their garden, using the tools to read it and to make "
    "the changes they ask for.";
sem converse.message = "What the gardener just said.";
sem converse.today = "Today's date, YYYY-MM-DD.";
