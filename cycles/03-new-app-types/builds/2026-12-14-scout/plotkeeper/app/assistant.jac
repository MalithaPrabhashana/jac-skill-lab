"""The garden assistant: a chat with a language model that reads and changes the garden through tools."""
import os;
import sys;
import from jaclang.comptime { reads }
import from stdjac { ByError, ByEvent, ByEventKind, Message }

glob garden_path: str = "plotkeeper.json";

glob today_text: str = "";

glob turn: int = 0;

glob warned: dict[str, int] = {};

def kept(did: str) -> str;

def refused(e: GardenError) -> str;

@reads
def list_beds -> str;

sem list_beds = "The beds: each one's name, how many plants it has room for, how many it holds, "
    "and what.";

@reads
def list_plants -> str;

sem list_plants = "The kinds of plant the garden knows, with days between watering and days to "
    "harvest.";

@reads
def list_pairs -> str;

sem list_pairs = "Every recorded pair: which plant helps or harms which when they share a bed.";

@reads
def list_plantings -> str;

sem list_plantings = "Every planting: its bed, plant, how many, the date planted and the date last "
    "watered.";

@reads
def what_needs_water -> str;

sem what_needs_water = "The plantings that need water today.";

@reads
def what_to_harvest -> str;

sem what_to_harvest = "The plantings ready to harvest today.";

@reads
def what_fits(bed: str) -> str;

sem what_fits = "What can go in a bed given what is already in it: room left, and plants that "
    "clash with nothing there, best companions first.";
sem what_fits.bed = "The bed's name, as the user or list_beds gives it.";

@reads
def plant_companions(plant: str) -> str;

sem plant_companions = "What a plant helps, is helped by, harms and is harmed by. For 'what can go "
    "next to X?', use it, and when X is already planted, also what_fits for X's bed, and answer "
    "with the plants that fit there, the helpful ones first.";
sem plant_companions.plant = "The kind of plant.";

def affected_by_removing(plant: str) -> str;

sem affected_by_removing = "If a plant is removed, every planting it helps, every planting those "
    "help, and so on, each once.";
sem affected_by_removing.plant = "The kind of plant that would be removed.";

def plant_in_bed(plant: str, bed: str, count: int, confirmed: bool) -> str;

sem plant_in_bed = "Plant some of one kind of plant in one bed, dated today. Only when the user "
    "asked for it. Call it with confirmed=false as soon as the plant, bed and count are clear: it "
    "checks the bed's room and clashes itself. If the plant would share the bed with a plant it "
    "harms or is harmed by, nothing is planted and the reply names the clash: tell the user and "
    "ask before going ahead.";
sem plant_in_bed.plant = "The kind of plant, such as tomato.";
sem plant_in_bed.bed = "The bed's name. Never guess it: ask the user when they did not say.";
sem plant_in_bed.count = "How many plants.";
sem plant_in_bed.confirmed = "True only when the user, after being warned of a clash, said to "
    "plant anyway.";

def remove_planting(plant: str, bed: str, count: int) -> str;

sem remove_planting = "Take a plant out of a bed. Only when the user asked for it.";
sem remove_planting.plant = "The kind of plant.";
sem remove_planting.bed = "The bed's name. Ask the user when they did not say.";
sem remove_planting.count = "How many to take out; 0 takes them all.";

def record_watering(bed: str, plant: str) -> str;

sem record_watering = "Record that a bed, or one plant in it, was watered today. Only when the "
    "user says they watered it.";
sem record_watering.bed = "The bed's name.";
sem record_watering.plant = "Only this plant in the bed; empty for the whole bed.";

def new_bed(name: str, capacity: int) -> str;

sem new_bed = "Add a bed. Only when the user asked for it.";
sem new_bed.name = "The bed's name, such as 'bed 3'.";
sem new_bed.capacity = "How many plants it has room for. Ask the user when they did not say.";

def drop_bed(name: str) -> str;

sem drop_bed = "Remove an empty bed. Only when the user asked for it.";
sem drop_bed.name = "The bed's name.";

def new_plant(name: str, water_every: int, harvest_days: int) -> str;

sem new_plant = "Add a kind of plant the garden does not know yet. Only when the user asked for it.";
sem new_plant.name = "The plant's name, singular.";
sem new_plant.water_every = "Days between watering.";
sem new_plant.harvest_days = "Days from planting to harvest.";

def new_pair(kind: str, plant: str, other: str) -> str;

sem new_pair = "Record that one plant helps or harms another when they share a bed. Only when the "
    "user asked for it.";
sem new_pair.kind = "'helps' or 'harms'.";
sem new_pair.plant = "The plant that helps or harms.";
sem new_pair.other = "The plant it helps or harms.";

def assistant(message: str, today: str, history: list[Message]) -> Iterator[ByEvent] by llm(
    tools=[
        list_beds,
        list_plants,
        list_pairs,
        list_plantings,
        what_needs_water,
        what_to_harvest,
        what_fits,
        plant_companions,
        affected_by_removing,
        plant_in_bed,
        remove_planting,
        record_watering,
        new_bed,
        drop_bed,
        new_plant,
        new_pair,
    ],
    conversation=history,
    max_react_iterations=10,
);

sem assistant = "You are Plotkeeper, the assistant for the user's vegetable garden, talking in a "
    "terminal.\n"
    "Read the garden only through the tools; never invent beds, plants or plantings.\n"
    "Change the garden only when the user asks for that change, and only that change: never add, "
    "remove, plant or record anything they did not ask for.\n"
    "If a request is unclear (which bed? how many? which plant?), ask a short question instead of "
    "guessing; do not call a changing tool until it is clear.\n"
    "Never decide yourself whether plants clash or whether a bed has room: to plant, call "
    "plant_in_bed and report what it says.\n"
    "When a tool reports a clash (a plant that harms or is harmed by one already in the bed), tell "
    "the user which plants clash and ask whether to go ahead; plant with confirmed=true only after "
    "they say yes.\n"
    "Plant names are singular (tomato, not tomatoes). Answer briefly, in plain text without "
    "Markdown.";
sem assistant.message = "What the user just said.";
sem assistant.today = "Today's date, YYYY-MM-DD.";

def chat(path: str, today: str) -> int;
