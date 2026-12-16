"""The assistant: a conversation in the terminal with a model that reads and changes the garden through its tools."""

import os;
import sys;
import from stdjac { ByError, ByEvent, ByEventKind, ByTool, Message }

glob RULES: str = "You are Plotkeeper, the assistant for the user's vegetable garden. Use the "
    "tools to read the garden before you answer: never guess what is planted, which beds there "
    "are, or which plants help or harm each other. Change the garden only when the user asks for "
    "that change, and make only the change asked for: never plant, remove, water or add anything "
    "of your own accord, and never tidy up or correct something the user did not mention. "
    "Suggesting a change is fine; making it needs the user's request. If a request is unclear "
    "(which bed, which plant, which planting, or a name that matches nothing), ask one short "
    "question instead of guessing. When the user names no count, plant one. Plant only with "
    "plant_in_bed. If it answers that it did not plant because of a harmful neighbour, tell the "
    "user which plants harm each other and ask whether to go ahead; call it again with "
    "confirmed=true only after the user says yes in their next message. Answer in short plain "
    "sentences or a short list, with no markdown headings or tables.";

def garden_overview -> str;

def plants_known -> str;

def pairs_of(plant: str) -> str;

def plantings_list(bed: str) -> str;

def needs_water_today -> str;

def ready_today -> str;

def what_fits(bed: str) -> str;

def affected_if_removed(name: str, bed: str) -> str;

def plant_in_bed(bed: str, plant: str, count: int, confirmed: bool) -> str;

def new_bed(name: str, room: int) -> str;

def new_plant(name: str, water_days: int, harvest_days: int) -> str;

def new_pair(first: str, relation: str, second: str) -> str;

def remove_planting(number: int) -> str;

def remove_whole_bed(name: str) -> str;

def record_watering(numbers: list[int], bed: str) -> str;

sem garden_overview = "Every bed: its room, how much is free, and what is planted in it with each "
    "planting's number.";
sem plants_known = "Every plant the garden knows, with its days between watering and its days from "
    "planting to harvest.";
sem pairs_of = "Which plants help or harm which when they share a bed. 'A helps B' means A is good "
    "for B.";
sem pairs_of.plant = "Only the pairs this plant is in; empty for every pair.";
sem plantings_list = "Every planting with its number, bed, count, day planted and day last watered.";
sem plantings_list.bed = "Only this bed's plantings; empty for every bed.";
sem needs_water_today = "The plantings that need water today.";
sem ready_today = "The plantings that are ready to harvest today.";
sem what_fits = "What can go in a bed given what is already there: room left, good companions, "
    "plants that are fine, plants to keep out.";
sem what_fits.bed = "The bed's name.";
sem affected_if_removed = "If a plant (or one planting) is removed, every planting it helps in the "
    "same bed, every planting those help, and so on.";
sem affected_if_removed.name = "A plant's name, or a planting's number such as '3'.";
sem affected_if_removed.bed = "Only the plant's plantings in this bed; empty for every bed.";
sem plant_in_bed = "Plant a number of one plant in a bed, planted today. Changes the garden: only "
    "when the user asked to plant this.";
sem plant_in_bed.bed = "The bed's name.";
sem plant_in_bed.plant = "The plant's name.";
sem plant_in_bed.count = "How many.";
sem plant_in_bed.confirmed = "False, unless the user has said yes to planting it next to a plant "
    "it harms.";
sem new_bed = "Add a bed. Changes the garden: only when the user asked for a new bed.";
sem new_bed.room = "How many plants it has room for.";
sem new_plant = "Add a kind of plant to the garden's list. Changes the garden: only when the user "
    "asked.";
sem new_plant.water_days = "Days between waterings.";
sem new_plant.harvest_days = "Days from planting to harvest.";
sem new_pair = "Record that one plant helps or harms another when they share a bed. Changes the "
    "garden: only when the user asked.";
sem new_pair.relation = "'helps' or 'harms'.";
sem remove_planting = "Remove one planting by its number. Changes the garden: only when the user "
    "asked to remove it.";
sem remove_whole_bed = "Remove a bed and everything planted in it. Changes the garden: only when "
    "the user asked to remove that bed.";
sem record_watering = "Record that plantings were watered today. Changes the garden: only when the "
    "user said they watered them.";
sem record_watering.numbers = "The plantings' numbers; may be empty when a bed is given.";
sem record_watering.bed = "Every planting in this bed; empty for none.";

glob TOOLS: list[ByTool] = [
    garden_overview,
    plants_known,
    pairs_of,
    plantings_list,
    needs_water_today,
    ready_today,
    what_fits,
    affected_if_removed,
    plant_in_bed,
    new_bed,
    new_plant,
    new_pair,
    remove_planting,
    remove_whole_bed,
    record_watering,
];

def converse(message: str, today_is: str, history: list[Message]) -> Iterator[ByEvent] by llm(
    tools=TOOLS, conversation=history, system_prompt=RULES
);

sem converse = "Talk with the user about their garden, reading and changing it with the tools as "
    "the rules say.";
sem converse.message = "What the user just said.";
sem converse.today_is = "Today's date.";

def chat_loop -> int;
