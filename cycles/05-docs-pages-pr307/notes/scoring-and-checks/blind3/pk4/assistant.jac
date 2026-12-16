"""The garden assistant: a chat in the terminal whose model reads and changes the garden through the tools here.

A planting next to a plant it harms, or that harms it, is refused with a warning the first time it is asked
for; it goes ahead only when asked again, confirmed, in a later turn, so the user has been asked between.
"""

import sys;
import os;
import from datetime { date }
import from jaclang.comptime { reads }
import from stdjac { ByError, ByEvent, ByEventKind, ByTool, Message }

glob chat_today: date = date.today(),
     turn: int = 0,
     warned_at: dict[str, int] = {};

glob RULES: str = "You are Plotkeeper, a friendly assistant for one vegetable garden. Read the "
    "garden only through the tools, and never guess what is planted. Change the garden only when "
    "the user asks for that change in their latest message (a yes to a question you just asked "
    "counts), and change nothing else: no extra watering, planting, removing or pairing the user "
    "did not ask for. If a request leaves out something a change needs (which bed, which plant) "
    "and the garden does not settle it, ask the user instead of guessing; a count left out is 1. "
    "When put_plants warns that the plant harms or is harmed by a plant in the bed, do not call it "
    "impossible: name the plants, ask the user whether to plant it anyway, and wait; when they say "
    "yes, call put_plants again with confirmed true. If a tool says it could not do something, "
    "tell the user why. Answer briefly, in plain words, without markdown tables.";

def refusal(e: Exception) -> str;

@reads
def show_garden -> str;

sem show_garden = "The beds, each with its room and free space, and its plantings: plant, count, "
    "date planted, date last watered.";

@reads
def show_plants -> str;

sem show_plants = "Every plant the garden knows, with its days between watering and its days to "
    "harvest.";

@reads
def show_pairs(plant: str) -> str;

sem show_pairs = "Which plants help or harm which, when they share a bed.";
sem show_pairs.plant = "Only the pairs with this plant; empty for every pair.";

@reads
def needs_water_today -> str;

sem needs_water_today = "The plantings that need water today, and how late each is.";

@reads
def ready_today -> str;

sem ready_today = "The plantings that are ready to harvest today.";

def what_can_go_in(bed: str) -> str;

sem what_can_go_in = "What can go in a bed given what is there: its free room, plants that help or "
    "are helped by its plants, plants that are fine, and plants to avoid because of harm.";
sem what_can_go_in.bed = "The bed's name.";

def removal_effects(plant: str, bed: str) -> str;

sem removal_effects = "If a plant were removed, every planting it helps, every planting those "
    "help, and so on, each once. Changes nothing.";
sem removal_effects.plant = "The plant that would be removed.";
sem removal_effects.bed = "Only its planting in this bed; empty for every bed it is in.";

def put_plants(plant: str, bed: str, count: int, planted_on: str, confirmed: bool) -> str;

sem put_plants = "Plant a number of one plant in a bed. Only when the user asked for it.";
sem put_plants.plant = "The plant, by its name in the garden, such as tomato.";
sem put_plants.bed = "The bed's name.";
sem put_plants.count = "How many.";
sem put_plants.planted_on = "The date it was planted, YYYY-MM-DD; empty for today.";
sem put_plants.confirmed = "True only when the user said yes to planting it next to a plant it "
    "harms or that harms it.";

def take_out(plant: str, bed: str, count: int) -> str;

sem take_out = "Take a plant out of a bed. Only when the user asked for it.";
sem take_out.plant = "The plant's name.";
sem take_out.bed = "The bed's name.";
sem take_out.count = "How many to take out; 0 for all of it.";

def record_watering(bed: str, plant: str, watered_on: str) -> str;

sem record_watering = "Record that a bed, or one plant in it, was watered. Only when the user says "
    "they watered it.";
sem record_watering.bed = "The bed's name.";
sem record_watering.plant = "Only this plant in the bed; empty for the whole bed.";
sem record_watering.watered_on = "The date, YYYY-MM-DD; empty for today.";

def create_bed(name: str, room: int) -> str;

sem create_bed = "Add a bed. Only when the user asked for it.";
sem create_bed.name = "The bed's name, as the user gave it, such as 'bed 3'.";
sem create_bed.room = "How many plants it has room for.";

def remove_empty_bed(name: str) -> str;

sem remove_empty_bed = "Remove a bed that holds no plantings. Only when the user asked for it.";
sem remove_empty_bed.name = "The bed's name.";

def create_plant(name: str, water_every: int, harvest_after: int) -> str;

sem create_plant = "Add a plant the garden can grow. Only when the user asked for it, with the "
    "days they gave or agreed to.";
sem create_plant.name = "The plant's name, singular, such as kale.";
sem create_plant.water_every = "Days between watering.";
sem create_plant.harvest_after = "Days from planting to harvest.";

def create_pair(first: str, kind: str, second: str) -> str;

sem create_pair = "Record that one plant helps or harms another when they share a bed. Only when "
    "the user asked for it.";
sem create_pair.first = "The plant that helps or harms.";
sem create_pair.kind = "'helps' or 'harms'.";
sem create_pair.second = "The plant it helps or harms.";

glob TOOLS: list[ByTool] = [
    show_garden,
    show_plants,
    show_pairs,
    needs_water_today,
    ready_today,
    what_can_go_in,
    removal_effects,
    put_plants,
    take_out,
    record_watering,
    create_bed,
    remove_empty_bed,
    create_plant,
    create_pair,
];

def gardener(message: str, today: str, history: list[Message]) -> Iterator[ByEvent] by llm(
    tools=TOOLS, conversation=history, system_prompt=RULES, max_react_iterations=12
);

sem gardener = "Answer the user's message about their garden, reading and changing it with the "
    "tools.";
sem gardener.message = "What the user said.";
sem gardener.today = "Today's date, YYYY-MM-DD.";

def chat(today: date) -> int;
