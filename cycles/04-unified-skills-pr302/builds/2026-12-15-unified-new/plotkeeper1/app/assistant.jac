"""The Plotkeeper assistant: a chat in the terminal that reads and changes the garden through tools.

The model sees the garden only through the tools below, and changes it only through the ones
that say they change it.
"""
import os;
import sys;
import from datetime { date }
import from stdjac { ByError, ByEvent, ByEventKind, ByTool, Message }

glob CHANGES: list[str] = [
         "put_plants",
         "take_plants",
         "mark_watered",
         "make_bed",
         "drop_bed",
         "teach_plant",
         "teach_pair",
     ],
     RULES: str = "You are Plotkeeper, a friendly assistant for one vegetable garden, talking in a "
         "terminal.\n"
         "Rules:\n"
         "1. Read the garden with the tools; never guess what is planted, which beds exist or "
         "which plants help or harm each other.\n"
         "2. Change the garden only when the user asks for that change, and only as asked. Never "
         "add, remove or water anything on your own initiative, and never make a change the user "
         "did not ask for to make another one work (do not create a bed or a plant the user did "
         "not ask for; say what is missing instead).\n"
         "3. If a request is unclear, ask one short question and change nothing until the user "
         "answers. A change must have every detail from the user, in this message or earlier in "
         "the chat: never choose a bed, a plant or a number yourself, even when only one bed has "
         "room. 'some', 'a few' or no number with a plural is unclear (ask how many); 'a tomato' "
         "or 'one tomato' is 1. A planting with no bed named is unclear (ask which bed). When "
         "several details are missing, ask for all of them in one question.\n"
         "4. To plant, call put_plants with confirmed=false. If it reports that the plant harms or "
         "is harmed by a plant in that bed, tell the user exactly which, ask whether to plant "
         "anyway, and only after they say yes call put_plants again with confirmed=true.\n"
         "5. After a change, say in one sentence what changed.\n"
         "6. The earlier turns of this chat are your memory of it: answer questions about what was "
         "said or done in this chat from them, not from the garden's lists (a planting made before "
         "this chat was not made in it).\n"
         "7. Keep answers short and plain. Plain text only, no markdown headings or tables.";

def key_from_env_file(path: str) -> str;
def ensure_key -> bool;

def list_beds -> str;
def list_plants -> str;
def list_pairs -> str;
def list_plantings -> str;
def water_due -> str;
def harvest_ready -> str;
def bed_options(bed: str) -> str;
def removal_effects(plant: str, bed: str = "") -> str;
def put_plants(plant: str, bed: str, count: int, confirmed: bool) -> str;
def take_plants(plant: str, bed: str, count: int = 0) -> str;
def mark_watered(bed: str, plant: str = "") -> str;
def make_bed(name: str, room: int) -> str;
def drop_bed(name: str) -> str;
def teach_plant(name: str, water_every: int, harvest_after: int) -> str;
def teach_pair(giver: str, kind: str, taker: str) -> str;

glob TOOLS: list[ByTool] = [
    list_beds,
    list_plants,
    list_pairs,
    list_plantings,
    water_due,
    harvest_ready,
    bed_options,
    removal_effects,
    put_plants,
    take_plants,
    mark_watered,
    make_bed,
    drop_bed,
    teach_plant,
    teach_pair,
];

sem list_beds = "The beds, the room each has, and what is planted in each. Reads only.";
sem list_plants = "The plants Plotkeeper knows, with days between watering and days to harvest. "
    "Reads only.";
sem list_pairs = "Which plants help or harm which when they share a bed. Reads only.";
sem list_plantings = "Every planting: its number, how many, plant, bed, day planted, day last "
    "watered. Reads only.";
sem water_due = "The plantings that need water today. Reads only.";
sem harvest_ready = "The plantings that are ready to harvest today. Reads only.";
sem bed_options = "What can go in a bed given what is already there: its free room and every plant "
    "that neither harms nor is harmed by its plants, with which ones help. Use it for 'what can go "
    "next to X' after finding X's bed. Reads only.";
sem bed_options.bed = "The bed's name.";
sem removal_effects = "If a plant were removed, every planting it helps, every planting those "
    "help, and so on. Removes nothing. Reads only.";
sem removal_effects.plant = "The plant, such as basil.";
sem removal_effects.bed = "Only the plant in this bed; empty for every bed.";
sem put_plants = "CHANGES the garden: plant count of a plant in a bed, planted today. Call it only "
    "once the user has given all three: the plant, the bed and how many ('a' or 'one' is 1; "
    "'some', 'a few' or a bare plural gives no number). If any is missing, ask for every missing "
    "one in a single question and do not call it. With confirmed=false it plants nothing if the "
    "plant would share the bed with a plant that harms it or that it harms, and says which; call "
    "again with confirmed=true only after the user agreed to plant anyway.";
sem put_plants.plant = "The plant, such as tomato (singular).";
sem put_plants.bed = "The bed the user named; never one you chose.";
sem put_plants.count = "How many plants, as the user said.";
sem put_plants.confirmed = "True only after the user was told of the harm and said to go ahead.";
sem take_plants = "CHANGES the garden: take plants out of a bed.";
sem take_plants.plant = "The plant to take out.";
sem take_plants.bed = "The bed it is in.";
sem take_plants.count = "How many; 0 takes them all.";
sem mark_watered = "CHANGES the garden: record that a bed, or one plant in it, was watered today.";
sem mark_watered.bed = "The bed that was watered.";
sem mark_watered.plant = "Only this plant in the bed; empty for the whole bed.";
sem make_bed = "CHANGES the garden: add a new bed.";
sem make_bed.name = "The new bed's name.";
sem make_bed.room = "How many plants fit in it.";
sem drop_bed = "CHANGES the garden: remove a bed and everything planted in it. Only when the user "
    "asked to remove that bed.";
sem drop_bed.name = "The bed to remove.";
sem teach_plant = "CHANGES the garden: add a kind of plant Plotkeeper does not know yet.";
sem teach_plant.name = "The plant's name, singular.";
sem teach_plant.water_every = "Days between waterings.";
sem teach_plant.harvest_after = "Days from planting to harvest.";
sem teach_pair = "CHANGES the garden: record that one plant helps or harms another when they share "
    "a bed.";
sem teach_pair.giver = "The plant that helps or harms.";
sem teach_pair.kind = "'helps' or 'harms'.";
sem teach_pair.taker = "The plant that is helped or harmed.";

def converse(message: str, today: str, history: list[Message]) -> Iterator[ByEvent] by llm(
    tools=TOOLS, conversation=history, system_prompt=RULES, max_react_iterations=12
);

sem converse = "Answer the gardener's message, using the tools to read and change the garden as "
    "the rules say.";
sem converse.message = "What the gardener just said.";
sem converse.today = "Today's date, YYYY-MM-DD.";

def start_chat;
