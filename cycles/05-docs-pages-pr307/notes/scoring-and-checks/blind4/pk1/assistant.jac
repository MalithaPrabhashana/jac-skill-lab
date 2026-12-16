"""The garden assistant: a chat whose model reads and changes the garden only through the actions given here.

Every action that changes the garden writes it back to the garden file at once. Planting next to a harmful
neighbour is refused by the action itself until the model says the user agreed, so the model cannot skip asking.
"""

import os;
import sys;
import from jaclang.comptime { reads }
import from stdjac { ByError, ByEvent, ByEventKind, Message }

glob CHANGES: list[str] = [
    "add_new_bed",
    "remove_whole_bed",
    "add_new_plant",
    "add_neighbour_pair",
    "plant_in_bed",
    "take_out",
    "record_watering",
];

def done(text: str) -> str;

@reads
def look_at_beds -> str;

sem look_at_beds = "Every bed: its name, how much of its room is used, and each planting in it "
    "(how many of which plant, when planted, when last watered).";

@reads
def look_at_plants -> str;

sem look_at_plants = "Every plant the garden knows, with its days between watering and days from "
    "planting to harvest.";

@reads
def look_at_pairs -> str;

sem look_at_pairs = "Which plants help, and which harm, another plant when they share a bed.";

@reads
def water_due -> str;

sem water_due = "The plantings that need water today, or are overdue.";

@reads
def harvest_due -> str;

sem harvest_due = "The plantings that are ready to harvest today.";

@reads
def what_can_go_in(bed: str) -> str;

sem what_can_go_in = "What can be planted in a bed given what is already there: room left, good "
    "neighbours, plants that are fine, and plants to keep out.";
sem what_can_go_in.bed = "The bed's name, such as 'bed 2'.";

def affected_by_removing(plant: str, bed: str) -> str;

sem affected_by_removing = "If a plant were removed, every planting it helps, every planting those "
    "help, and so on, each once. Changes nothing.";
sem affected_by_removing.plant = "The plant that would be removed, such as 'basil'.";
sem affected_by_removing.bed = "Only the plant in this bed; empty for the plant in every bed.";

def add_new_bed(name: str, room: int) -> str;

sem add_new_bed = "Add a bed. Only when the user asks for a new bed.";
sem add_new_bed.name = "The bed's name, such as 'bed 3'.";
sem add_new_bed.room = "How many plants fit in it.";

def remove_whole_bed(name: str) -> str;

sem remove_whole_bed = "Remove a bed and everything planted in it. Only when the user asks to "
    "remove that bed.";
sem remove_whole_bed.name = "The bed's name.";

def add_new_plant(name: str, water_every: int, harvest_after: int) -> str;

sem add_new_plant = "Teach the garden a plant it does not know. Only when the user asks, or agrees "
    "after being asked.";
sem add_new_plant.name = "The plant's name, singular and lower case, such as 'zucchini'.";
sem add_new_plant.water_every = "Days between watering.";
sem add_new_plant.harvest_after = "Days from planting to harvest.";

def add_neighbour_pair(first: str, relation: str, second: str) -> str;

sem add_neighbour_pair = "Record that the first plant helps, or harms, the second when they share "
    "a bed. Only when the user says so.";
sem add_neighbour_pair.relation = "'helps' or 'harms'.";

def plant_in_bed(
    plant: str, bed: str, count: int, planted_on: str, user_agreed_despite_harm: bool
) -> str;

sem plant_in_bed = "Plant a number of one plant in a bed. If it would share the bed with a plant "
    "it harms or that harms it, nothing is planted and the reply says which; then tell the user "
    "and ask whether to go ahead.";
sem plant_in_bed.plant = "The plant, such as 'tomato'.";
sem plant_in_bed.bed = "The bed's name, such as 'bed 2'.";
sem plant_in_bed.count = "How many to plant.";
sem plant_in_bed.planted_on = "The day it was planted, YYYY-MM-DD; empty for today.";
sem plant_in_bed.user_agreed_despite_harm = "True only when the user has been told of the harm in "
    "this conversation and said to plant anyway; otherwise false.";

def take_out(plant: str, bed: str, count: int) -> str;

sem take_out = "Take a plant out of a bed, newest planting first. Only when the user asks.";
sem take_out.count = "How many to take out; 0 for all of that plant in the bed.";

def record_watering(bed: str, plant: str, watered_on: str) -> str;

sem record_watering = "Record that a bed, or one plant in it, was watered. Only when the user says "
    "they watered it.";
sem record_watering.plant = "Only this plant in the bed; empty for everything in the bed.";
sem record_watering.watered_on = "The day it was watered, YYYY-MM-DD; empty for today.";

def assistant(message: str, today: str, history: list[Message]) -> Iterator[ByEvent] by llm(
    tools=[
        look_at_beds,
        look_at_plants,
        look_at_pairs,
        water_due,
        harvest_due,
        what_can_go_in,
        affected_by_removing,
        add_new_bed,
        remove_whole_bed,
        add_new_plant,
        add_neighbour_pair,
        plant_in_bed,
        take_out,
        record_watering,
    ],
    conversation=history,
);

sem assistant = "You are Plotkeeper, a friendly gardening assistant for the user's vegetable "
    "garden, talking in a terminal.\n"
    "Know the garden only through your actions: look before you answer, and never guess what is "
    "planted.\n"
    "Change the garden only when the user asks for that change, and only that change: never add, "
    "plant, remove or record anything they did not ask for.\n"
    "If a request is unclear (which bed? which plant? how many?), ask a short question instead of "
    "acting; the user's name for a bed may be a number, such as '2' for 'bed 2'.\n"
    "When planting is refused because of a harmful neighbour, tell the user which plant harms "
    "which and ask whether to plant anyway. Plant with user_agreed_despite_harm only after they "
    "say yes.\n"
    "When an action fails, say why in plain words. Answer briefly, in plain text without markdown.";
sem assistant.message = "What the user just said.";
sem assistant.today = "Today's date, YYYY-MM-DD.";

def has_key -> bool;

def chat -> int;
