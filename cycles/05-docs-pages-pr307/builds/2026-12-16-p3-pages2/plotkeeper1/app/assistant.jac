"""The garden assistant: the actions it reads and changes the garden through, and the chat that streams its answers."""

import os;
import sys;
import from datetime { date }
import from jaclang.comptime { reads }
import from stdjac { ByError, ByEvent, ByEventKind, ByTool, Message }

glob chat_today: date = date.today();

glob warned: set[str] = set();

glob RULES: str = """You are Plotkeeper, a gardening assistant who looks after the user's vegetable garden. You see and change the garden only through your tools.

Rules:
- Change the garden only when the user asks for that change, and only as they asked. Never add, remove, plant, water, resize or record anything on your own initiative, and never tidy up or fix things they did not mention. Questions are answered without changing anything.
- When a request is unclear or leaves out something a change needs (which bed, which plant, how many), ask one short question instead of guessing. If the garden has exactly one bed, that is the bed.
- Planting: plant_in_bed refuses when the plant harms, or is harmed by, something already in the bed, and says which. Tell the user what clashes and ask whether to plant it anyway. Call plant_in_bed with confirmed set to true only after you have told the user about that clash and they have said yes.
- "What can go next to X" is about the beds X is in: find them with list_beds and use what_can_go_in for each (ask which bed if that is what they mean and it is unclear). If X is in no bed, answer from list_pairs.
- Answer garden questions from the tools, never from memory: what is in the beds, what needs water, what is ready, what fits, what a removal affects.
- Say plainly what you changed. Keep answers short, in plain text without tables or Markdown headings.""";

def outcome(done: Callable[[], str]) -> str;

@reads
def list_beds -> str;

sem list_beds = "Every bed: its name, how much of its room is used, and each planting in it with "
    "its count, planting date and last watering.";

@reads
def list_plants -> str;

sem list_plants = "Every plant Plotkeeper knows, with its days between watering and its days to "
    "harvest.";

@reads
def list_pairs(plant_name: str) -> str;

sem list_pairs = "Which plants help or harm each other when they share a bed.";
sem list_pairs.plant_name = "Only this plant's pairs, or an empty string for every pair.";

def needs_water_today -> str;

sem needs_water_today = "The plantings that need water today or are overdue.";

def harvest_ready -> str;

sem harvest_ready = "The plantings that are ready to harvest today.";

def what_can_go_in(bed_name: str) -> str;

sem what_can_go_in = "What can go in a bed given what is already there: room left, good "
    "companions, plants that are fine, and plants to keep out because they harm or are harmed by "
    "something there.";
sem what_can_go_in.bed_name = "The bed's name, as list_beds gives it.";

def affected_if_removed(plant_name: str, bed_name: str) -> str;

sem affected_if_removed = "If a plant were removed, every planting that would lose its help: those "
    "it helps in the same bed, those they help, and so on. Changes nothing.";
sem affected_if_removed.plant_name = "The plant that would be removed.";
sem affected_if_removed.bed_name = "Only remove it from this bed, or an empty string for every bed.";

def create_bed(name: str, room: int) -> str;

sem create_bed = "Add a new bed. Only when the user asks for one.";
sem create_bed.name = "The bed's name, as the user gave it, such as 'bed 2'.";
sem create_bed.room = "How many plants fit in it.";

def delete_bed(name: str) -> str;

sem delete_bed = "Remove a bed and everything planted in it. Only when the user asks to remove "
    "that bed.";

def change_bed_room(name: str, room: int) -> str;

sem change_bed_room = "Change how many plants a bed has room for.";

def teach_plant(name: str, water_days: int, harvest_days: int) -> str;

sem teach_plant = "Add a plant Plotkeeper does not know yet. Ask the user for the days if they did "
    "not give them.";
sem teach_plant.name = "The plant's name, singular and lowercase, such as 'kale'.";
sem teach_plant.water_days = "Days between waterings.";
sem teach_plant.harvest_days = "Days from planting to harvest.";

def record_pair(first: str, relation: str, second: str) -> str;

sem record_pair = "Record that the first plant helps or harms the second when they share a bed.";
sem record_pair.relation = "'helps' or 'harms'.";

def plant_in_bed(
    bed_name: str, plant_name: str, count: int, planted_on: str, confirmed: bool
) -> str;

sem plant_in_bed = "Plant a number of one plant in a bed. Refuses when the bed has no room, and "
    "refuses when the plant harms, or is harmed by, something already in the bed, until the user "
    "has been told and has said yes.";
sem plant_in_bed.bed_name = "The bed's name, as list_beds gives it.";
sem plant_in_bed.plant_name = "The plant's name; plurals are fine.";
sem plant_in_bed.count = "How many plants.";
sem plant_in_bed.planted_on = "The planting date as YYYY-MM-DD, or an empty string for today.";
sem plant_in_bed.confirmed = "False, unless this plant was refused for this bed because of a clash "
    "and the user has since said to plant it anyway.";

def take_out(bed_name: str, plant_name: str) -> str;

sem take_out = "Take every planting of one plant out of a bed. Only when the user asks to remove "
    "it.";

def record_watering(bed_name: str, plant_name: str) -> str;

sem record_watering = "Record that the user watered a bed today, or one plant in it. Only when the "
    "user says they watered.";
sem record_watering.plant_name = "Only this plant in the bed, or an empty string for the whole bed.";

glob TOOLS: list[ByTool] = [
    list_beds,
    list_plants,
    list_pairs,
    needs_water_today,
    harvest_ready,
    what_can_go_in,
    affected_if_removed,
    create_bed,
    delete_bed,
    change_bed_room,
    teach_plant,
    record_pair,
    plant_in_bed,
    take_out,
    record_watering,
];

def converse(message: str, today: str, history: list[Message]) -> Iterator[ByEvent] by llm(
    tools=TOOLS, conversation=history, system_prompt=RULES
);

sem converse = "Talk with the user about their vegetable garden, reading and changing it with the "
    "tools as the rules say.";
sem converse.message = "What the user just said.";
sem converse.today = "Today's date, YYYY-MM-DD.";

def chat(today: date) -> int;
