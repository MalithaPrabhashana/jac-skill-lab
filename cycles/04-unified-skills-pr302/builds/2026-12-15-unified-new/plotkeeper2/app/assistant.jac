"""The assistant: a chat in the terminal whose model reads and changes the garden only through these tools."""
import os;
import sys;
import from jaclang.comptime { reads }
import from stdjac { ByError, ByEvent, ByEventKind, ByTool, Message }

glob garden_path: str = "plotkeeper.json";

glob turn: int = 0;

glob warned: dict[str, int] = {};

def guard(work: Callable[[], str]) -> str;

def changed(text: str) -> str;

@reads
def list_beds -> str;

sem list_beds = "The beds: each bed's name, room used and its plantings (id, count, plant, dates).";

@reads
def list_plants -> str;

sem list_plants = "The kinds of plant the garden knows, with days between watering and days to "
    "harvest.";

@reads
def list_pairs -> str;

sem list_pairs = "Every known pair: which plant helps or harms which when they share a bed.";

@reads
def what_needs_water -> str;

sem what_needs_water = "The plantings that need water today.";

@reads
def what_is_ready -> str;

sem what_is_ready = "The plantings ready to harvest today, and those ready within a week.";

@reads
def what_fits(bed: str) -> str;

sem what_fits = "What can go in a bed given what is already there: good companions, neutral "
    "plants, plants to avoid, and room left.";
sem what_fits.bed = "The bed's name.";

def removal_effects(plant: str, bed: str) -> str;

sem removal_effects = "Which plantings would lose help if a plant were removed: those it helps in "
    "its bed, those they help, and so on. Changes nothing.";
sem removal_effects.plant = "The plant that would be removed.";
sem removal_effects.bed = "Only its planting in this bed; empty for every bed it is in.";

def add_new_bed(name: str, room: int) -> str;

sem add_new_bed = "Add a bed. Only when the user asks for a new bed.";
sem add_new_bed.name = "The bed's name, as the user gave it.";
sem add_new_bed.room = "How many plants fit in it.";

def remove_empty_bed(name: str) -> str;

sem remove_empty_bed = "Remove a bed that has nothing planted in it. Only when the user asks.";
sem remove_empty_bed.name = "The bed's name.";

def add_new_plant(name: str, water_every: int, harvest_after: int) -> str;

sem add_new_plant = "Add a kind of plant the garden does not know yet. Only when the user asks; "
    "ask them for the days if they did not give them.";
sem add_new_plant.name = "The plant's name, singular, such as 'kale'.";
sem add_new_plant.water_every = "Days between watering.";
sem add_new_plant.harvest_after = "Days from planting to harvest.";

def add_pair(plant: str, kind: str, other: str) -> str;

sem add_pair = "Record that one plant helps or harms another when they share a bed. Only when the "
    "user asks.";
sem add_pair.plant = "The plant that helps or harms.";
sem add_pair.kind = "'helps' or 'harms'.";
sem add_pair.other = "The plant it helps or harms.";

def plant_in_bed(plant: str, bed: str, count: int, planted: str, confirmed: bool) -> str;

sem plant_in_bed = "Put a number of one plant in a bed. Refuses, saying why, when the plant harms "
    "or is harmed by a plant already there.";
sem plant_in_bed.plant = "The plant, such as 'tomato'.";
sem plant_in_bed.bed = "The bed's name, exactly as the user said it, such as 'bed 2'.";
sem plant_in_bed.count = "How many; a number the user wrote as a word ('three') is that number.";
sem plant_in_bed.planted = "The planting date as YYYY-MM-DD, or empty for today.";
sem plant_in_bed.confirmed = "False, unless the user has just said yes to planting it next to a "
    "plant it harms.";

def remove_from_bed(plant: str, bed: str, count: int) -> str;

sem remove_from_bed = "Take some or all of one plant out of a bed. Only when the user asks to "
    "remove it.";
sem remove_from_bed.plant = "The plant.";
sem remove_from_bed.bed = "The bed's name.";
sem remove_from_bed.count = "How many to take out; 0 for all of it.";

def record_watering(bed: str, plant: str) -> str;

sem record_watering = "Record that the user watered a bed today, or one plant in it.";
sem record_watering.bed = "The bed's name.";
sem record_watering.plant = "Only this plant; empty for everything in the bed.";

glob TOOLS: list[ByTool] = [
    list_beds,
    list_plants,
    list_pairs,
    what_needs_water,
    what_is_ready,
    what_fits,
    removal_effects,
    add_new_bed,
    remove_empty_bed,
    add_new_plant,
    add_pair,
    plant_in_bed,
    remove_from_bed,
    record_watering,
];

def reply(message: str, date_today: str, history: list[Message]) -> Iterator[ByEvent] by llm(
    tools=TOOLS, conversation=history
);

sem reply = "You are Plotkeeper, a gardening assistant who keeps the user's vegetable garden.\n"
    "Read and change the garden only through the tools; never guess what is in it, look it up.\n"
    "Change only what the user asked for in this conversation, and nothing else: no beds, plants, "
    "pairs, plantings, removals or waterings they did not ask for.\n"
    "If a request is unclear or misses something a change needs (which bed, which plant, how "
    "many), ask one short question instead of guessing, even if a guess seems likely.\n"
    "If a bed or plant name is wrong, say so and name the ones that exist.\n"
    "When plant_in_bed answers NOT PLANTED because of a harmful neighbour, do not refuse: say "
    "which plants harm each other and end your reply by asking whether to plant it anyway. If the "
    "user then says yes, call plant_in_bed again with confirmed=true; if no, leave it.\n"
    "After a change, say in one short sentence what you changed. Do not claim what the tools did "
    "not show you.\n"
    "Answer briefly, in plain words, as text for a terminal (no tables, no markdown headings).";
sem reply.message = "What the user just said.";
sem reply.date_today = "Today's date, YYYY-MM-DD.";

def say_turn(message: str, history: list[Message]);

def chat(path: str) -> int;
