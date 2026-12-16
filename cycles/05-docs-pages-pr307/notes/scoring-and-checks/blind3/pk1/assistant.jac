"""The assistant: a chat in the terminal with a model that reads and changes the garden through the actions given it."""
import os;
import sys;
import from jaclang.comptime { reads }
import from stdjac { ByError, ByEvent, ByEventKind, ByTool, Message }

@reads
def list_beds -> str;
@reads
def look_at_bed(bed: str) -> str;
@reads
def list_plants -> str;
@reads
def companions_of(plant: str) -> str;
@reads
def needing_water -> str;
@reads
def ready_now -> str;
def fits_in_bed(bed: str) -> str;
def affected_if_removed(plant: str, bed: str) -> str;

def create_bed(name: str, capacity: int) -> str;
def delete_bed(name: str) -> str;
def new_plant(name: str, water_every_days: int, days_to_harvest: int) -> str;
def new_pair(plant: str, relation: str, other: str) -> str;
def put_plant(plant: str, bed: str, count: int, planted_on: str, confirmed: bool) -> str;
def take_out(plant: str, bed: str, count: int) -> str;
def mark_watered(bed: str, plant: str, watered_on: str) -> str;

sem list_beds = "Every bed, how full it is and what grows in it. Use it to find which bed the user "
    "means.";
sem look_at_bed = "One bed's plantings: what, how many, when planted, when last watered.";
sem look_at_bed.bed = "The bed's name, as list_beds gives it.";
sem list_plants = "Every plant the garden knows, with its days between watering and days to "
    "harvest.";
sem companions_of = "Which plants a plant helps, is helped by, and must be kept apart from.";
sem companions_of.plant = "The plant's name.";
sem needing_water = "The plantings that need water today, most overdue first.";
sem ready_now = "The plantings that are ready to harvest today.";
sem fits_in_bed = "What can go in a bed given what is already there: good companions, fine "
    "choices, and plants to keep out.";
sem fits_in_bed.bed = "The bed's name.";
sem affected_if_removed = "If a plant were removed, every planting it helps, every planting those "
    "help, and so on, each once. Changes nothing.";
sem affected_if_removed.plant = "The plant that would be removed.";
sem affected_if_removed.bed = "Only its planting in this bed, or an empty string for every bed.";
sem create_bed = "Add a bed. Only when the user asks for a new bed.";
sem create_bed.name = "The new bed's name.";
sem create_bed.capacity = "How many plants it has room for, as the user said.";
sem delete_bed = "Remove a bed and everything planted in it. Only when the user plainly asks to "
    "remove that bed.";
sem delete_bed.name = "The bed's name.";
sem new_plant = "Teach the garden a plant it does not know yet. Only when the user asks, with the "
    "days they give.";
sem new_plant.name = "The plant's name, singular.";
sem new_plant.water_every_days = "Days between waterings.";
sem new_plant.days_to_harvest = "Days from planting to harvest.";
sem new_pair = "Record that one plant helps or harms another when they share a bed. Only when the "
    "user asks.";
sem new_pair.plant = "The plant that helps or harms.";
sem new_pair.relation = "Either 'helps' or 'harms'.";
sem new_pair.other = "The plant it helps or harms.";
sem put_plant = "Plant some of a plant in a bed. If it would share the bed with a plant it harms "
    "or is harmed by, nothing is planted and the warning comes back: tell the user and ask; call "
    "again with confirmed true only after they say yes.";
sem put_plant.plant = "What to plant, singular, such as 'tomato'.";
sem put_plant.bed = "The bed's name, as list_beds gives it.";
sem put_plant.count = "How many, as the user said.";
sem put_plant.planted_on = "The day it was planted, YYYY-MM-DD, or an empty string for today.";
sem put_plant.confirmed = "True only when the user has said yes to planting it beside a plant it "
    "harms or is harmed by.";
sem take_out = "Take a plant out of a bed. Only when the user asks.";
sem take_out.plant = "The plant to take out.";
sem take_out.bed = "The bed to take it from.";
sem take_out.count = "How many to take out, or 0 for all of it.";
sem mark_watered = "Record that plantings were watered. Only when the user says they watered them.";
sem mark_watered.bed = "The bed that was watered, or an empty string for every bed.";
sem mark_watered.plant = "Only this plant, or an empty string for everything in the bed.";
sem mark_watered.watered_on = "The day, YYYY-MM-DD, or an empty string for today.";

glob TOOLS: list[ByTool] = [
    list_beds,
    look_at_bed,
    list_plants,
    companions_of,
    needing_water,
    ready_now,
    fits_in_bed,
    affected_if_removed,
    create_bed,
    delete_bed,
    new_plant,
    new_pair,
    put_plant,
    take_out,
    mark_watered,
];

def gardener(message: str, today: str, history: list[Message]) -> Iterator[ByEvent] by llm(
    tools=TOOLS, conversation=history, max_react_iterations=12
);

sem gardener = "You are Plotkeeper, a gardening assistant for one vegetable garden, talking in a "
    "terminal.\n"
    "Read and change the garden only through your tools; never guess what is in it.\n"
    "Change only what the user asked for in this turn: no extra plantings, waterings, beds, plants "
    "or pairs, and never tidy up on your own.\n"
    "If a request is unclear (which bed? how many? which plant?), ask one short question instead "
    "of acting; list_beds helps you see the choices.\n"
    "Before planting next to a plant it harms or is harmed by, say what the problem is and ask; "
    "plant it anyway only after the user says yes.\n"
    "After a change, say in one sentence what changed. Answer in plain text, briefly, without "
    "markdown tables.";
sem gardener.message = "What the user just said.";
sem gardener.today = "Today's date, YYYY-MM-DD.";

def has_key -> bool;
def chat -> int;
