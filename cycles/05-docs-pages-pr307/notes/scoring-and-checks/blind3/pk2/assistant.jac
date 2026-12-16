"""The garden assistant: the actions a model may take on the garden, and the chat that streams its answers."""

import os;
import sys;
import from jaclang.comptime { reads }
import from stdjac { ByError, ByEvent, ByEventKind, ByTool, Message }

@reads
def show_beds -> str;

sem show_beds = "Every bed: its name, how many places are used of its room, and each planting in "
    "it with its count, planting date and last watering.";

@reads
def show_plants -> str;

sem show_plants = "Every plant the garden knows, with its days between watering and its days to "
    "harvest.";

@reads
def show_pairs -> str;

sem show_pairs = "Which plants help and which harm which, when they share a bed.";

@reads
def needs_water_today -> str;

sem needs_water_today = "The plantings that need water today, or are late for it.";

@reads
def ready_today -> str;

sem ready_today = "The plantings that are ready to harvest.";

@reads
def what_fits(bed: str) -> str;

sem what_fits = "What can go in a bed given what is there: the room left, good choices, other "
    "choices, and plants to keep out.";
sem what_fits.bed = "The bed's name, as show_beds gives it.";

def removal_affects(plant: str, bed: str) -> str;

sem removal_affects = "Every planting a plant helps, every planting those help, and so on: what "
    "removing the plant would affect. Changes nothing.";
sem removal_affects.plant = "The plant that would be removed.";
sem removal_affects.bed = "Only the plant in this bed; an empty string for the plant in every bed.";

def new_bed(name: str, room: int) -> str;

sem new_bed = "Add a bed. Only when the user asks for a new bed.";
sem new_bed.name = "The bed's name, as the user gave it.";
sem new_bed.room = "How many plants fit in it.";

def drop_bed(name: str) -> str;

sem drop_bed = "Remove a whole bed and every planting in it. Only when the user asks to remove "
    "that bed.";
sem drop_bed.name = "The bed's name.";

def new_plant(name: str, water_days: int, harvest_days: int) -> str;

sem new_plant = "Add a kind of plant the garden does not know yet. Ask the user for the days if "
    "they did not give them.";
sem new_plant.name = "The plant's name, singular, such as kale.";
sem new_plant.water_days = "Days between watering.";
sem new_plant.harvest_days = "Days from planting to harvest.";

def new_pair(first: str, kind: str, second: str) -> str;

sem new_pair = "Record that one plant helps, or harms, another when they share a bed.";
sem new_pair.first = "The plant that helps or harms.";
sem new_pair.kind = "Either 'helps' or 'harms'.";
sem new_pair.second = "The plant helped or harmed.";

def plant_in_bed(bed: str, plant: str, count: int, confirmed: bool) -> str;

sem plant_in_bed = "Plant a number of one plant in a bed, today. It refuses, changing nothing, "
    "when the plant harms or is harmed by one already in the bed.";
sem plant_in_bed.bed = "The bed's name.";
sem plant_in_bed.plant = "The plant's name, singular.";
sem plant_in_bed.count = "How many.";
sem plant_in_bed.confirmed = "False, unless this call repeats one that was refused for harm and "
    "the user has since said to go ahead anyway.";

def take_out(bed: str, plant: str, count: int) -> str;

sem take_out = "Take a plant out of a bed, newest planting first.";
sem take_out.bed = "The bed's name.";
sem take_out.plant = "The plant's name.";
sem take_out.count = "How many to take out; 0 for all of that plant in the bed.";

def mark_watered(bed: str, plant: str) -> str;

sem mark_watered = "Record that a bed, or one plant in it, was watered today.";
sem mark_watered.bed = "The bed's name.";
sem mark_watered.plant = "Only this plant in the bed; an empty string for the whole bed.";

glob TOOLS: list[ByTool] = [
    show_beds,
    show_plants,
    show_pairs,
    needs_water_today,
    ready_today,
    what_fits,
    removal_affects,
    new_bed,
    drop_bed,
    new_plant,
    new_pair,
    plant_in_bed,
    take_out,
    mark_watered,
];

def gardener(message: str, today: str, history: list[Message]) -> Iterator[ByEvent] by llm(
    tools=TOOLS, conversation=history
);

sem gardener = "You are Plotkeeper, who keeps the user's vegetable garden with the tools.\n"
    "Read the garden with the tools before answering; never guess what is planted.\n"
    "Change the garden only as the user asked, and nothing more: no extra beds, plants, plantings, "
    "waterings or removals.\n"
    "The garden changes only when you call a tool that changes it. When the user asks for a clear "
    "change, call that tool in this same turn, before you answer; then say what the tool answered. "
    "Never say something was done, or is being done, unless a tool's answer in this turn says it "
    "was.\n"
    "plant_in_bed itself checks for plants that harm each other, so call it rather than deciding "
    "from show_pairs.\n"
    "When a request is unclear, such as which bed, how many, or which plant, ask the user and "
    "change nothing until they answer.\n"
    "When plant_in_bed answers NOT PLANTED, tell the user which plants harm each other and ask "
    "whether to go ahead; only if they say yes, call it again with confirmed=true.\n"
    "When a tool fails, say why in plain words.\n"
    "Answer briefly, in plain text without markdown.";
sem gardener.message = "What the user just said.";
sem gardener.today = "Today's date, YYYY-MM-DD.";

def converse -> int;
