"""The garden assistant: a chat in the terminal whose model reads and changes the garden through tools."""

import os;
import sys;
import from jaclang.comptime { reads }
import from stdjac { ByError, ByEvent, ByEventKind, ByTool, Message }

glob kept_at: str = "",
     on_day: str = "",
     turn: int = 0,
     warned: dict[str, int] = {};

def keep;

def failed(e: Exception) -> str;

@reads
def list_beds -> str;

sem list_beds = "The beds, how full each is, and what is planted in each with its planting and "
    "last watering dates.";

@reads
def list_plants -> str;

sem list_plants = "Every plant Plotkeeper knows, with its days between watering and days to "
    "harvest.";

@reads
def plant_pairs(plant: str) -> str;

sem plant_pairs = "Which plants help and which harm each other when they share a bed: for one "
    "plant, or for all when plant is empty. Use it for 'what can go next to X?'.";
sem plant_pairs.plant = "One plant's name, or an empty string for every pair.";

@reads
def needs_water_today -> str;

sem needs_water_today = "The plantings that need water today.";

@reads
def ready_today -> str;

sem ready_today = "The plantings that are ready to harvest today.";

def what_fits(bed: str) -> str;

sem what_fits = "What can go in a bed given what is already there, what should not, and the room "
    "left.";
sem what_fits.bed = "The bed's name, as the user said it (like 'bed 2' or '2').";

def removing_affects(plant: str, bed: str) -> str;

sem removing_affects = "If a plant is removed, every planting it helps, every planting those help, "
    "and so on: the answer to 'if I remove X, what is affected?'. Changes nothing.";
sem removing_affects.plant = "The plant that would be removed.";
sem removing_affects.bed = "Only the plant in this bed, or an empty string for every bed.";

def plant_in_bed(plant: str, bed: str, count: int, confirmed_harm: bool) -> str;

sem plant_in_bed = "Put a number of one plant in a bed, planted today. Only when the user asked "
    "for this planting. If the bed holds a plant it harms, it plants nothing and says so: then "
    "tell the user and ask.";
sem plant_in_bed.plant = "The plant, like tomato.";
sem plant_in_bed.bed = "The bed the user named. Never guess it.";
sem plant_in_bed.count = "How many, 1 if the user did not say.";
sem plant_in_bed.confirmed_harm = "True only when the user has just said yes to planting it next "
    "to a plant it harms, after you warned them. Otherwise false.";

def remove_plants(plant: str, bed: str, count: int) -> str;

sem remove_plants = "Take a plant out of a bed, the latest planted first. Only when the user asked "
    "for it.";
sem remove_plants.count = "How many, or 0 for all of that plant in the bed.";

def record_watered(bed: str, plant: str) -> str;

sem record_watered = "Record that a bed, or one plant in it, was watered today. Only when the user "
    "says they watered it.";
sem record_watered.plant = "Only this plant, or an empty string for every plant in the bed.";

def new_bed(name: str, room: int) -> str;

sem new_bed = "Add a bed with a name and room for a number of plants. Only when the user asked for "
    "it.";

def drop_bed(name: str) -> str;

sem drop_bed = "Remove a bed and everything planted in it. Only when the user asked to remove that "
    "bed.";

def new_plant(name: str, water_every: int, harvest_after: int) -> str;

sem new_plant = "Add a kind of plant Plotkeeper does not know yet. Ask the user for the days if "
    "they did not give them.";
sem new_plant.water_every = "Days between waterings.";
sem new_plant.harvest_after = "Days from planting to harvest.";

def new_pair(plant: str, how: str, other: str) -> str;

sem new_pair = "Record that one plant helps or harms another when they share a bed. Only when the "
    "user tells you so.";
sem new_pair.how = "'helps' or 'harms'.";

glob TOOLS: list[ByTool] = [
    list_beds,
    list_plants,
    plant_pairs,
    needs_water_today,
    ready_today,
    what_fits,
    removing_affects,
    plant_in_bed,
    remove_plants,
    record_watered,
    new_bed,
    drop_bed,
    new_plant,
    new_pair,
];

def assistant(message: str, today: str, history: list[Message]) -> Iterator[ByEvent] by llm(
    tools=TOOLS, conversation=history, max_react_iterations=10
);

sem assistant = "You are Plotkeeper, the assistant for the user's vegetable garden, in a "
    "terminal.\n"
    "Read the garden with the tools before you answer anything about it; never guess what is "
    "planted where.\n"
    "Change the garden only when the user asks for a change, and make only the change they asked "
    "for.\n"
    "If a request leaves something open (which bed, which plant), ask a short question and change "
    "nothing.\n"
    "When plant_in_bed says the plant harms something in the bed, tell the user which plants and "
    "ask whether to go ahead.\n"
    "Asked what can go next to a plant, name its good neighbours and what to keep away from it, "
    "and, where it is planted, what fits that bed (what_fits).\n"
    "Answer briefly, in plain text without markdown.";
sem assistant.message = "What the user said.";
sem assistant.today = "Today's date.";

def chat(path: str, day: str) -> int;
