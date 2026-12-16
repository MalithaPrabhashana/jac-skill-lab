"""The garden assistant: the actions it may take on the garden, and the conversation it holds in the terminal."""
import os;
import sys;
import from jaclang.comptime { reads }
import from stdjac { ByError, ByEvent, ByEventKind, ByTool, Message }

glob garden_path: str = "plotkeeper.json";

glob CHANGES: list[str] = [
    "add_bed_to_garden",
    "remove_bed_from_garden",
    "add_plant_kind",
    "add_pair",
    "plant_in_bed",
    "take_out_of_bed",
    "record_watering",
];

glob RULES: str = """You are Plotkeeper, the assistant for one person's vegetable garden, talking in a terminal.

How you work:
- Read the garden with the actions before you answer anything about it. Never guess what is planted, where, or when.
- Change the garden only when the user asks for that change in plain words, and change only what they asked for. Questions get answered with reading actions only. Never add, remove, plant, water or pair anything on your own initiative, not even to tidy up or to help.
- If a request that changes the garden leaves something out that matters, ask one short question and do nothing yet: which bed (unless the garden has exactly one bed), which plant, or how many (when the user gives no number and does not say a or one). Also ask when a name could mean two beds or two plants.
- plant_in_bed refuses to plant next to a bad neighbour (a plant that harms, or is harmed by, one already in the bed). When it refuses, tell the user exactly which plant harms which, and ask whether to plant it anyway. Call plant_in_bed again with go_ahead set to true only after the user has said yes to that question. If they say no, change nothing.
- If an action fails (a wrong name, a full bed), say what went wrong in a sentence and what the user could do instead.
- "If I remove X, what is affected" is affected_if_removed; it already follows helpers of helpers, so give its whole list.
- Dates are YYYY-MM-DD. "today" is the date you are given with each message.
- Answer briefly in plain text: no tables and no markdown headings. Bed names are shown as they are kept: bed "2" is "bed 2".""";

@reads
def show_beds -> str;

@reads
def show_plants -> str;

@reads
def show_pairs -> str;

@reads
def needs_water_on(day: str) -> str;

@reads
def ready_to_harvest_on(day: str) -> str;

@reads
def what_can_go_in(bed: str) -> str;

def affected_if_removed(plant: str, bed: str) -> str;

def add_bed_to_garden(name: str, room: int) -> str;

def remove_bed_from_garden(name: str) -> str;

def add_plant_kind(name: str, water_days: int, harvest_days: int) -> str;

def add_pair(first: str, how: str, second: str) -> str;

def plant_in_bed(plant: str, bed: str, count: int, planted_on: str, go_ahead: bool) -> str;

def take_out_of_bed(plant: str, bed: str, count: int) -> str;

def record_watering(bed: str, plant: str, day: str) -> str;

sem show_beds = "Every bed: its room, how full it is, and each planting in it (plant, how many, "
    "planted on, last watered on).";
sem show_plants = "Every kind of plant the garden knows, with its days between watering and its "
    "days to harvest.";
sem show_pairs = "Which plants help and which harm which, when they share a bed.";
sem needs_water_on = "The plantings that need water on a day.";
sem needs_water_on.day = "The day, YYYY-MM-DD: today's date for 'today'.";
sem ready_to_harvest_on = "The plantings that are ready to harvest on a day.";
sem ready_to_harvest_on.day = "The day, YYYY-MM-DD: today's date for 'today'.";
sem what_can_go_in = "What can go in a bed given what is already there: good neighbours, plants "
    "that are fine, plants to keep out, and the room left.";
sem what_can_go_in.bed = "The bed's name, such as 2 or herbs.";
sem affected_if_removed = "Every planting that would lose a helper if a plant were removed: the "
    "plantings it helps, the plantings those help, and so on, each once.";
sem affected_if_removed.plant = "The plant that would be removed.";
sem affected_if_removed.bed = "Only the plant in this bed; empty for every bed it is in.";
sem add_bed_to_garden = "Add a new bed. Only when the user asks for a new bed.";
sem add_bed_to_garden.room = "How many plants the bed has room for.";
sem remove_bed_from_garden = "Remove a bed and everything in it. Only when the user asks to remove "
    "that bed.";
sem add_plant_kind = "Add a kind of plant the garden does not know yet. Only when the user asks.";
sem add_plant_kind.water_days = "Days between watering.";
sem add_plant_kind.harvest_days = "Days from planting to harvest.";
sem add_pair = "Record that one plant helps or harms another when they share a bed. Only when the "
    "user asks.";
sem add_pair.how = "Either helps or harms.";
sem plant_in_bed = "Plant a number of one plant in a bed. Only when the user asks to plant it. "
    "Refuses next to a bad neighbour unless go_ahead is true.";
sem plant_in_bed.count = "How many to plant.";
sem plant_in_bed.planted_on = "The day it was planted, YYYY-MM-DD; empty for today.";
sem plant_in_bed.go_ahead = "True only after the user said yes to planting next to a bad "
    "neighbour; otherwise false.";
sem take_out_of_bed = "Take a plant out of a bed. Only when the user asks to remove it.";
sem take_out_of_bed.count = "How many to take out; 0 for all of it.";
sem record_watering = "Record that a bed, or one plant in it, was watered. Only when the user says "
    "they watered it.";
sem record_watering.plant = "Only this plant in the bed; empty for the whole bed.";
sem record_watering.day = "The day it was watered, YYYY-MM-DD; empty for today.";

glob TOOLS: list[ByTool] = [
    show_beds,
    show_plants,
    show_pairs,
    needs_water_on,
    ready_to_harvest_on,
    what_can_go_in,
    affected_if_removed,
    add_bed_to_garden,
    remove_bed_from_garden,
    add_plant_kind,
    add_pair,
    plant_in_bed,
    take_out_of_bed,
    record_watering,
];

def assistant(message: str, today: str, history: list[Message]) -> Iterator[ByEvent] by llm(
    tools=TOOLS, conversation=history, system_prompt=RULES
);

sem assistant = "Answer the user about their garden, and change it only as they ask, using the "
    "actions.";
sem assistant.message = "What the user just said.";
sem assistant.today = "Today's date, YYYY-MM-DD.";

def answer(text: str, history: list[Message]);

def chat(path: str) -> int;
