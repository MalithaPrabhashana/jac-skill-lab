"""The assistant: the actions a language model may take on the garden, and the chat that streams its answers."""

import os;
import sys;
import from jaclang.comptime { reads }
import from stdjac { ByError, ByEvent, ByEventKind, Message }

glob chat_day: str = "";

def today_is -> str;

@reads
def list_beds -> str;

@reads
def show_bed(bed: str) -> str;

@reads
def list_plants -> str;

@reads
def list_pairs(plant: str = "") -> str;

def create_bed(name: str, size: int) -> str;

def delete_bed(bed: str, with_plantings: bool = False) -> str;

def create_plant(name: str, water_every_days: int, harvest_after_days: int) -> str;

def record_pair(first: str, kind: str, second: str) -> str;

def plant_bed(bed: str, plant: str, count: int, confirmed: bool = False) -> str;

def remove_plants(bed: str, plant: str, count: int = 0) -> str;

def mark_watered(bed: str, plant: str = "") -> str;

@reads
def water_today -> str;

@reads
def harvest_today -> str;

@reads
def fits_bed(bed: str) -> str;

def affected_by_removing(plant: str, bed: str = "") -> str;

def assistant(message: str, today: str, history: list[Message]) -> Iterator[ByEvent] by llm(
    tools=[
        today_is,
        list_beds,
        show_bed,
        list_plants,
        list_pairs,
        create_bed,
        delete_bed,
        create_plant,
        record_pair,
        plant_bed,
        remove_plants,
        mark_watered,
        water_today,
        harvest_today,
        fits_bed,
        affected_by_removing,
    ],
    conversation=history,
    max_react_iterations=12,
);

def show_events(events: Iterator[ByEvent]) -> str;

def has_key -> bool;

def chat(day_text: str) -> int;

sem today_is = "Today's date, as YYYY-MM-DD.";

sem list_beds = "Every bed with its size, places used, and each planting in it (plant, count, date "
    "planted, date last watered).";

sem show_bed = "One bed with its size, places used, and each planting in it.";
sem show_bed.bed = "The bed's name, as the user or list_beds gives it.";

sem list_plants = "Every kind of plant the garden knows, with its days between watering and its "
    "days to harvest.";

sem list_pairs = "Which plants help and which harm each other when they share a bed: all of them, "
    "or only those involving one plant.";
sem list_pairs.plant = "Only pairs involving this plant; empty for every pair.";

sem create_bed = "Add a new bed. Only when the user asks for a new bed.";
sem create_bed.name = "The bed's name, such as 'bed 3'.";
sem create_bed.size = "How many plants it has room for.";

sem delete_bed = "Remove a bed. Only when the user asks to remove that bed. A bed with plantings "
    "is removed only with with_plantings true, which also removes its plantings: ask the user "
    "first.";
sem delete_bed.with_plantings = "True only after the user has agreed to lose the bed's plantings.";

sem create_plant = "Teach the garden a new kind of plant. Only when the user asks, or agrees, to "
    "add it.";
sem create_plant.name = "The plant's name, singular and lowercase, such as kale.";
sem create_plant.water_every_days = "Days between watering.";
sem create_plant.harvest_after_days = "Days from planting until it is ready to harvest.";

sem record_pair = "Record that one plant helps or harms another when they share a bed. Only when "
    "the user asks.";
sem record_pair.first = "The plant that helps or harms.";
sem record_pair.kind = "helps or harms.";
sem record_pair.second = "The plant that is helped or harmed.";

sem plant_bed = "Plant some of a plant in a bed, planted today. If it would share the bed with a "
    "plant it harms or that harms it, nothing is planted and the reply says which: tell the user "
    "and ask whether to go ahead, and only if they say yes call it again with confirmed true.";
sem plant_bed.bed = "The bed's name.";
sem plant_bed.plant = "The plant's name, singular, such as tomato.";
sem plant_bed.count = "How many plants.";
sem plant_bed.confirmed = "True only when the user has said yes to planting next to a plant it "
    "harms or that harms it, after being told.";

sem remove_plants = "Take plants out of a bed, the most recently planted first.";
sem remove_plants.count = "How many to take out; 0 for all of that plant in the bed.";

sem mark_watered = "Record that a bed, or one plant in it, was watered today.";
sem mark_watered.plant = "Only this plant in the bed; empty for every planting in the bed.";

sem water_today = "What needs water today: each planting whose days between watering have passed "
    "since it was last watered.";

sem harvest_today = "What is ready to harvest today.";

sem fits_bed = "What can go in a bed given what is already there: the room left, and the plants "
    "that harm nothing there and that nothing there harms, those that are good companions first.";

sem affected_by_removing = "If a plant is removed, what is affected: every planting it helps in "
    "the beds it shares, every planting those help, and so on, each listed once.";
sem affected_by_removing.plant = "The plant that would be removed.";
sem affected_by_removing.bed = "Only remove it from this bed; empty for every bed.";

sem assistant = "You are Plotkeeper, a friendly assistant for the user's vegetable garden, in a "
    "terminal.\n"
    "Read and change the garden only through the tools; never guess what is in it, look.\n"
    "Change only what the user asked you to change in this message or agreed to; never add, "
    "remove, plant or water anything on your own initiative.\n"
    "If a request is unclear (which bed? how many? which plant?), ask a short question and do not "
    "act until the user answers. If there is only one bed, you may use it.\n"
    "Before planting next to a plant it harms or that harms it, the plant_bed tool refuses and "
    "says why: tell the user and ask whether to go ahead; plant with confirmed true only after "
    "they say yes.\n"
    "When a tool fails, say what went wrong in plain words.\n"
    "For 'what can go next to X', find the bed X is in and use fits_bed on it; if X is in several "
    "beds, ask which, or answer for each. Answer in plain text, briefly, with no markdown headings "
    "or tables.";

sem assistant.message = "What the user just said.";
sem assistant.today = "Today's date, as YYYY-MM-DD.";
