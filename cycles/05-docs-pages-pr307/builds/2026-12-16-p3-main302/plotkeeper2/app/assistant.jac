"""The assistant: a chat in the terminal whose model reads and changes the garden through the tools it is given."""

import os;
import sys;
import from jaclang.comptime { reads }
import from stdjac { ByError, ByEvent, ByEventKind, ByTool, Message }

glob garden_path: str = "",
     turn: int = 0,
     warned: dict[str, int] = {};

@reads
def show_beds -> str;

sem show_beds = "List every bed: its name, how many places are used of its room, and its plantings "
    "(plant, count, date planted, date last watered).";

@reads
def show_plants -> str;

sem show_plants = "List the plants the garden knows, with days between watering and days to "
    "harvest.";

@reads
def show_pairs(plant: str) -> str;

sem show_pairs = "List which plants help, and which harm, a plant they share a bed with.";
sem show_pairs.plant = "Only the pairs this plant is in; empty for every pair.";

@reads
def needs_water(day: str) -> str;

sem needs_water = "The plantings that need water on a day.";
sem needs_water.day = "The day, YYYY-MM-DD; empty for today.";

@reads
def ready_to_harvest(day: str) -> str;

sem ready_to_harvest = "The plantings ready to harvest on a day.";
sem ready_to_harvest.day = "The day, YYYY-MM-DD; empty for today.";

@reads
def what_fits_in(bed: str) -> str;

sem what_fits_in = "What can go in a bed given what is already there: good companions, plants with "
    "no known effect, and plants to keep out, with the room left.";
sem what_fits_in.bed = "The bed's name.";

def removal_impact(plant: str, bed: str) -> str;

sem removal_impact = "If a plant were removed: every planting it helps, every planting those help, "
    "and so on, each listed once. Changes nothing.";
sem removal_impact.plant = "The plant that would be removed.";
sem removal_impact.bed = "Only its planting in this bed; empty for every bed it is in.";

def saved(said: str) -> str;

def plant_in_bed(bed: str, plant: str, count: int, confirmed: bool) -> str;

sem plant_in_bed = "Plant a number of a plant in a bed, dated today. Use only when the user asked "
    "to plant it. If it would share the bed with a plant it harms or that harms it, nothing is "
    "planted and the result says so: tell the user and ask before going ahead.";
sem plant_in_bed.bed = "The bed's name, as the user named it.";
sem plant_in_bed.plant = "The plant, such as tomato.";
sem plant_in_bed.count = "How many to plant.";
sem plant_in_bed.confirmed = "False at first. True only when the user has answered yes to a "
    "warning this tool gave for this plant and bed.";

def remove_from_bed(bed: str, plant: str, count: int) -> str;

sem remove_from_bed = "Take a plant out of a bed, the newest plantings first. Use only when the "
    "user asked to remove it.";
sem remove_from_bed.bed = "The bed's name.";
sem remove_from_bed.plant = "The plant to take out.";
sem remove_from_bed.count = "How many to take out; 0 for all of them.";

def record_watering(bed: str, plant: str) -> str;

sem record_watering = "Record that the user watered a bed today, or one plant in it. Use only when "
    "the user says they watered.";
sem record_watering.bed = "The bed's name.";
sem record_watering.plant = "Only this plant; empty for every planting in the bed.";

def make_bed(name: str, room: int) -> str;

sem make_bed = "Add a new bed. Use only when the user asked for a new bed.";
sem make_bed.name = "The bed's name, such as 'bed 3'.";
sem make_bed.room = "How many plants it has room for.";

def drop_bed(name: str) -> str;

sem drop_bed = "Remove a bed and everything planted in it. Use only when the user asked to remove "
    "that bed.";
sem drop_bed.name = "The bed's name.";

def make_plant(name: str, water_every: int, harvest_after: int) -> str;

sem make_plant = "Add a kind of plant the garden does not know yet. Use only when the user asked, "
    "and ask them for the days if they did not give them.";
sem make_plant.name = "The plant's name, singular and lowercase.";
sem make_plant.water_every = "Days between watering.";
sem make_plant.harvest_after = "Days from planting to harvest.";

def make_pair(plant: str, kind: str, other: str, both_ways: bool) -> str;

sem make_pair = "Record that one plant helps or harms another when they share a bed. Use only when "
    "the user says so.";
sem make_pair.plant = "The plant that helps or harms.";
sem make_pair.kind = "'helps' or 'harms'.";
sem make_pair.other = "The plant it helps or harms.";
sem make_pair.both_ways = "True when the user says it goes both ways.";

glob TOOLS: list[ByTool] = [
    show_beds,
    show_plants,
    show_pairs,
    needs_water,
    ready_to_harvest,
    what_fits_in,
    removal_impact,
    plant_in_bed,
    remove_from_bed,
    record_watering,
    make_bed,
    drop_bed,
    make_plant,
    make_pair,
];

def reply(message: str, today_is: str, history: list[Message]) -> Iterator[ByEvent] by llm(
    tools=TOOLS, conversation=history
);

sem reply = "You are Plotkeeper, a friendly assistant for the user's vegetable garden, talking in "
    "a terminal.\n"
    "You see and change the garden only through your tools; look things up with them rather than "
    "guessing, and never invent beds, plants or plantings.\n"
    "Rules:\n"
    "1. Change the garden only when the user asks for that change, and change exactly what they "
    "asked: never plant, remove, water, add or pair anything on your own initiative, and never "
    "tidy up or fix something they did not mention. Reading is always fine.\n"
    "2. If a request leaves out something a change needs, or could mean more than one thing (which "
    "bed? which plant? how many?), ask one short question instead of guessing. Ask which bed "
    "whenever the user does not name it, even if you could guess. 'a' or 'an' means one.\n"
    "3. Planting: always call plant_in_bed with confirmed=false first. If it says NOT PLANTED "
    "because plants would harm each other, tell the user which plants harm which and ask whether "
    "to plant anyway. Call it with confirmed=true only after the user answers yes.\n"
    "4. After a change, say in a sentence what changed. Keep answers short and plain, no markdown "
    "tables.\n"
    "Dates are YYYY-MM-DD; today_is is today's date.";
sem reply.message = "What the user just said.";
sem reply.today_is = "Today's date, YYYY-MM-DD.";

def is_change(tool: str) -> bool;

def say(message: str, history: list[Message]);

def chat(path: str) -> int;
