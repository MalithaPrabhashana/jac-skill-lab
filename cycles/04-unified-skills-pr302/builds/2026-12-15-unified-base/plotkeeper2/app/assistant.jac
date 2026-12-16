"""The gardening assistant: a model that talks with the user and reads and changes the garden through tools."""

import os;
import sys;
import from datetime { date }
import from stdjac { ByError, ByEvent, ByEventKind, Message }

def on_day(day: str) -> date;

def list_beds -> str;

sem list_beds = "Every bed: its name, how many places it has and uses, and each planting in it "
    "with the day it was planted and last watered.";

def list_plants -> str;

sem list_plants = "Every plant the garden knows, with its days between watering and its days from "
    "planting to harvest.";

def list_pairs(plant: str) -> str;

sem list_pairs = "Which plants help and which harm others when they share a bed.";
sem list_pairs.plant = "Only the pairs this plant is in; an empty string for every pair.";

def water_due(day: str) -> str;

sem water_due = "The plantings that need water on a day: never watered, or their days between "
    "watering have passed.";
sem water_due.day = "The day, as YYYY-MM-DD; an empty string for today.";

def harvest_ready(day: str) -> str;

sem harvest_ready = "The plantings whose days to harvest have passed on a day.";
sem harvest_ready.day = "The day, as YYYY-MM-DD; an empty string for today.";

def bed_options(bed: str) -> str;

sem bed_options = "What can go in a bed given what is already there: how much room is left, good "
    "companions, plants that are fine, and plants to keep out because they harm or are harmed by "
    "what is there.";
sem bed_options.bed = "The bed's name, as the user said it.";

def removal_effects(plant: str, bed: str) -> str;

sem removal_effects = "If a plant were removed, every planting that would lose help: those it "
    "helps in a bed they share, those that they help, and so on.";
sem removal_effects.plant = "The plant that would be removed.";
sem removal_effects.bed = "Only remove it from this bed; an empty string for every bed.";

def create_bed(name: str, room: int) -> str;

sem create_bed = "Add a new bed. Only when the user asks for one.";
sem create_bed.name = "The bed's name, as the user gave it.";
sem create_bed.room = "How many plants fit in it.";

def delete_bed(name: str) -> str;

sem delete_bed = "Remove a bed and every planting in it. Only when the user plainly asks to remove "
    "that bed.";

def change_bed_room(name: str, room: int) -> str;

sem change_bed_room = "Change how many plants a bed has room for.";

def learn_plant(name: str, water_every: int, harvest_after: int) -> str;

sem learn_plant = "Teach the garden a plant it does not know yet. Ask the user for the days if "
    "they did not say them.";
sem learn_plant.water_every = "Days between watering.";
sem learn_plant.harvest_after = "Days from planting to harvest.";

def record_pair(plant: str, helps_it: bool, other: str, both_ways: bool) -> str;

sem record_pair = "Record that one plant helps, or harms, another when they share a bed. Only when "
    "the user asks.";
sem record_pair.helps_it = "True when it helps, False when it harms.";
sem record_pair.both_ways = "True when it works both ways.";

def plant_in_bed(plant_name: str, bed: str, count: int, day: str, confirmed: bool) -> str;

sem plant_in_bed = "Plant a number of one plant in a bed.";
sem plant_in_bed.plant_name = "What to plant, such as tomato.";
sem plant_in_bed.bed = "The bed, as the user named it.";
sem plant_in_bed.count = "How many.";
sem plant_in_bed.day = "The day it was planted, as YYYY-MM-DD; an empty string for today.";
sem plant_in_bed.confirmed = "False, unless the user has just said yes to planting it next to a "
    "plant it harms.";

def take_out(plant_name: str, bed: str, count: int) -> str;

sem take_out = "Take a plant out of a bed, oldest first.";
sem take_out.count = "How many; 0 for all of it.";

def mark_watered(bed: str, plant_name: str, day: str) -> str;

sem mark_watered = "Record that the user watered a bed, or one plant in it.";
sem mark_watered.plant_name = "Only this plant in the bed; an empty string for the whole bed.";
sem mark_watered.day = "The day, as YYYY-MM-DD; an empty string for today.";

def gardener(message: str, today: str, history: list[Message]) -> Iterator[ByEvent] by llm(
    tools=[
        list_beds,
        list_plants,
        list_pairs,
        water_due,
        harvest_ready,
        bed_options,
        removal_effects,
        create_bed,
        delete_bed,
        change_bed_room,
        learn_plant,
        record_pair,
        plant_in_bed,
        take_out,
        mark_watered,
    ],
    conversation=history,
    max_react_iterations=12,
);

sem gardener = "You are Plotkeeper, a friendly assistant for the user's vegetable garden, talking "
    "in a terminal.\n"
    "Read the garden only through the tools; never guess what is planted, where, or when.\n"
    "Change the garden only when the user asks for that change, and only that change: never add, "
    "remove, plant, water or record anything they did not ask for.\n"
    "If a request is unclear (which bed, which plant, how many, or a bed or plant that does not "
    "exist), ask a short question instead of guessing. A number of plants the user did not give is "
    "one.\n"
    "When plant_in_bed answers NOT PLANTED, tell the user which plants harm each other and ask "
    "whether to go ahead; call it again with confirmed=true only after the user says yes in a "
    "later message.\n"
    "To answer what can go in a bed, or next to a plant, call bed_options for that bed (for a "
    "plant, the bed it grows in; ask which if it grows in several) and name the plants it lists as "
    "good companions and as fine, the ones to keep out, and the room left.\n"
    "When a tool fails, say why in plain words.\n"
    "Answer in a few short sentences or a short list, in plain text without Markdown headings.";
sem gardener.message = "What the user just said.";
sem gardener.today = "Today's date, as YYYY-MM-DD.";

def show_event(event: ByEvent);

def chat_loop -> int;
