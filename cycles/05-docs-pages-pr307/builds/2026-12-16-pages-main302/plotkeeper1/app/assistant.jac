"""The assistant: a conversation in plain words that reads and changes the garden through its tools."""

import os;
import sys;
import from datetime { date }
import from jaclang.comptime { reads }
import from stdjac { ByError, ByEvent, ByEventKind, ByTool, Message }

glob GARDEN: Garden = Garden(),
     GARDEN_PATH: str = "",
     TODAY: str = "";

def open_garden(path: str, today: str);

def keep;

@reads
def show_garden -> list[BedView];

sem show_garden = "Every bed: its name, its room, how much is used, and each planting in it "
    "(plant, count, date planted, date last watered).";

@reads
def known_plants -> list[PlantView];

sem known_plants = "Every kind of plant the garden knows, with its days between watering and days "
    "to harvest.";

@reads
def companion_pairs -> list[PairView];

sem companion_pairs = "Every known pair: which plant helps or harms which when they share a bed.";

@reads
def watering_due -> list[WaterDue];

sem watering_due = "The plantings that need water today, and how late each is.";

@reads
def harvest_due -> list[HarvestDue];

sem harvest_due = "The plantings that are ready to harvest today.";

def bed_options(bed: str) -> BedFit;

sem bed_options = "What could go in a bed given what is already there: its room left, good "
    "companions, plants with no effect, and plants that would clash.";
sem bed_options.bed = "The bed's name, as show_garden gives it.";

def removal_impact(plant_name: str, bed: str = "") -> list[PlantingView];

sem removal_impact = "If a plant were removed, every planting that loses help: those it helps in "
    "its bed, those they help, and so on.";
sem removal_impact.plant_name = "The plant that would be removed.";
sem removal_impact.bed = "Only the plant in this bed; empty for every bed it is in.";

def put_plants(bed: str, plant_name: str, count: int, confirmed: bool = False) -> str;

sem put_plants = "Plant a number of one plant in a bed, today. Only when the user asked for it.";
sem put_plants.bed = "The bed's name, as show_garden gives it.";
sem put_plants.plant_name = "The plant, as known_plants names it.";
sem put_plants.count = "How many.";
sem put_plants.confirmed = "True only when the user has said yes to planting next to a plant it "
    "harms or that harms it, after being told.";

def take_out(bed: str, plant_name: str, count: int = 0) -> str;

sem take_out = "Take plants out of a bed, oldest first. Only when the user asked for it.";
sem take_out.count = "How many; 0 for all of that plant in the bed.";

def record_watering(bed: str, plant_name: str = "all") -> str;

sem record_watering = "Record that a plant in a bed, or the whole bed, was watered today. Only "
    "when the user says they watered it.";
sem record_watering.plant_name = "The plant, or 'all' for everything in the bed.";

def new_bed(name: str, room: int) -> str;

sem new_bed = "Add a bed. Only when the user asked for it.";
sem new_bed.room = "How many plants fit in it.";

def drop_bed(name: str) -> str;

sem drop_bed = "Remove a bed and everything in it. Only when the user asked for exactly this.";

def new_plant(name: str, water_days: int, harvest_days: int) -> str;

sem new_plant = "Add a kind of plant the garden can grow. Only when the user asked for it, with "
    "the numbers they gave.";

def new_pair(first: str, relation: str, second: str) -> str;

sem new_pair = "Record that one plant helps or harms another when they share a bed. Only when the "
    "user asked for it.";
sem new_pair.relation = "'helps' or 'harms'.";

glob TOOLS: list[ByTool] = [
    show_garden,
    known_plants,
    companion_pairs,
    watering_due,
    harvest_due,
    bed_options,
    removal_impact,
    put_plants,
    take_out,
    record_watering,
    new_bed,
    drop_bed,
    new_plant,
    new_pair,
];

def converse(message: str, today: str, history: list[Message]) -> Iterator[ByEvent] by llm(
    tools=TOOLS, conversation=history
);

sem converse = "You are Plotkeeper, a gardening assistant for the user's vegetable garden.\n"
    "Read the garden with the tools before answering; never guess what is planted.\n"
    "Change the garden only with the tools, and only what the user asked for in this conversation: "
    "never add, remove, plant or water anything on your own initiative.\n"
    "If a request is unclear (which bed, which plant, how many), ask a short question instead of "
    "guessing; when there is only one bed that fits, use it.\n"
    "When put_plants answers NOT PLANTED, tell the user which plants clash and ask whether to go "
    "ahead; call put_plants with confirmed=true only after they say yes.\n"
    "When a tool fails, tell the user why in plain words.\n"
    "Answer briefly, in plain text without markdown tables.";
sem converse.message = "What the user just said.";
sem converse.today = "Today's date, YYYY-MM-DD.";

def chat(path: str) -> int;
