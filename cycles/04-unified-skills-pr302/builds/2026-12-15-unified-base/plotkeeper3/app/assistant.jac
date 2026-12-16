"""The garden assistant: a chat in the terminal whose model reads and changes the garden through tools.

The tools are the plain commands' own functions. Planting next to a harmful neighbour is refused by
the `plant_in_bed` tool itself until it is called with `go_ahead`, which the rules let the model
set only after the user has said yes to the warning.
"""
import os;
import sys;
import from datetime { date }
import from jaclang.comptime { reads }
import from stdjac { ByError, ByEvent, ByEventKind, ByTool, Message }

glob GARDEN_AT: str = "";

glob TODAY: date = date.today();

glob QUIT_WORDS: list[str] = ["quit", "exit", "bye", "q", ":q"];

def saved(text: str) -> str;

@reads
def look_at_garden -> str;

sem look_at_garden = "Every bed: its name, its size, the room left, and each planting in it "
    "(plant, how many, planted on, last watered).";

@reads
def list_plants -> str;

sem list_plants = "Every plant the garden knows, with its days between watering and days to "
    "harvest.";

@reads
def list_pairs(plant: str) -> str;

sem list_pairs = "Which plants help or harm the plants they share a bed with.";
sem list_pairs.plant = "Only the pairs this plant is in; empty for every pair.";

@reads
def needing_water -> str;

sem needing_water = "The plantings that need water today.";

@reads
def ready_for_harvest -> str;

sem ready_for_harvest = "The plantings that are ready to harvest today.";

@reads
def what_can_go_in(bed: str) -> str;

sem what_can_go_in = "What can be planted in a bed given what is already there: its room left, the "
    "plants that can go in (helpers first) and those to keep out, with why.";
sem what_can_go_in.bed = "The bed's name as the user said it.";

def if_removed(plant: str, bed: str) -> str;

sem if_removed = "Which plantings would be affected if a plant were removed: every planting it "
    "helps in its bed, every planting those help, and so on. Changes nothing.";
sem if_removed.plant = "The plant that would be removed.";
sem if_removed.bed = "Only its plantings in this bed; empty for every bed.";

def plant_in_bed(bed: str, plant: str, count: int, go_ahead: bool) -> str;

sem plant_in_bed = "Plant a number of one plant in a bed, today. Without go_ahead it plants "
    "nothing when the plant harms or is harmed by a plant already in the bed, and says so.";
sem plant_in_bed.bed = "The bed's name as the user said it.";
sem plant_in_bed.plant = "The plant's name as the user said it.";
sem plant_in_bed.count = "How many to plant, 1 or more.";
sem plant_in_bed.go_ahead = "True only after the user, told of the harm in this conversation, said "
    "to plant it anyway.";

def take_out(bed: str, plant: str, count: int) -> str;

sem take_out = "Take plants out of a bed, the latest planted first.";
sem take_out.bed = "The bed's name.";
sem take_out.plant = "The plant's name.";
sem take_out.count = "How many to take out; 0 for all of that plant in the bed.";

def create_bed(name: str, size: int) -> str;

sem create_bed = "Add a new bed.";
sem create_bed.name = "The bed's name, such as 'bed 4'.";
sem create_bed.size = "How many plants it has room for.";

def change_bed_size(bed: str, size: int) -> str;

sem change_bed_size = "Change how many plants a bed has room for.";
sem change_bed_size.size = "The new number of plants it has room for.";

def delete_bed(bed: str) -> str;

sem delete_bed = "Remove a bed and everything planted in it.";

def create_plant(name: str, water_every: int, harvest_after: int) -> str;

sem create_plant = "Add a kind of plant the garden does not know yet.";
sem create_plant.water_every = "Days between watering.";
sem create_plant.harvest_after = "Days from planting to harvest.";

def record_pair(plant: str, relation: str, other: str) -> str;

sem record_pair = "Record that one plant helps or harms another when they share a bed.";
sem record_pair.relation = "'helps' or 'harms'.";

def record_watering(bed: str, plant: str) -> str;

sem record_watering = "Record that a bed, or one plant in it, was watered today.";
sem record_watering.plant = "Only this plant; empty for every planting in the bed.";

glob TOOLS: list[ByTool] = [
    look_at_garden,
    list_plants,
    list_pairs,
    needing_water,
    ready_for_harvest,
    what_can_go_in,
    if_removed,
    plant_in_bed,
    take_out,
    create_bed,
    change_bed_size,
    delete_bed,
    create_plant,
    record_pair,
    record_watering,
];

def rules(today: date) -> str;

def converse(message: str, history: list[Message], instructions: str) -> Iterator[ByEvent] by llm(
    tools=TOOLS, conversation=history, system_prompt=instructions, max_react_iterations=12
);

sem converse = "Answer what the gardener just said, reading and changing the garden with the tools "
    "as the rules allow.";
sem converse.message = "What the gardener just said.";

def tool_note(name: str, args: any) -> str;

def has_key -> bool;

def open_garden(path: str, today: date);

def chat(path: str, today: date) -> int;
