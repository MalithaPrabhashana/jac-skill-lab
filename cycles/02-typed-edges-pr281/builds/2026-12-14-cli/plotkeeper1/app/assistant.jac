"""The garden assistant: the actions it may take on the garden, the model that answers, and the chat in the terminal."""

import os;
import sys;
import from datetime { date }
import from stdjac { ByError, ByEvent, ByEventKind, Message }

glob GARDEN: Garden | None = None;

glob TODAY: date | None = None;

glob CHANGES: list[str] = [
    "plant_in_bed",
    "remove_from_bed",
    "record_watering",
    "add_bed",
    "remove_bed",
    "add_plant",
    "add_companion_pair",
];

def use_garden(g: Garden, on: date | None = None);

def garden -> Garden;

def today -> date;

def garden_overview -> str;

def list_plants -> str;

def companions(plant: str) -> str;

def needs_water_today -> str;

def ready_to_harvest_today -> str;

def what_can_go_in(bed: str) -> str;

def affected_if_removed(plant: str, bed: str) -> str;

def check_planting(bed: str, plant: str, count: int) -> str;

def plant_in_bed(bed: str, plant: str, count: int, user_confirmed_harm: bool) -> str;

def remove_from_bed(bed: str, plant: str, count: int) -> str;

def record_watering(bed: str, plant: str) -> str;

def add_bed(name: str, room: int) -> str;

def remove_bed(name: str) -> str;

def add_plant(name: str, water_every: int, harvest_after: int) -> str;

def add_companion_pair(plant: str, kind: str, other: str) -> str;

glob RULES: str = "You are Plotkeeper, an assistant that keeps track of the user's vegetable "
    "garden. You can only see and change the garden through your tools: read it with them before "
    "you answer, and never guess what is planted where. Change only what the user asked for in "
    "this conversation: never plant, remove, water, add or relate anything on your own, and never "
    "'tidy up' the garden. If a request is unclear, ask one short question instead of guessing: "
    "which bed when the user did not name one and the garden has more than one, which plant, or "
    "how many. Do not ask when the request is clear. Before planting, if a plant would share a bed "
    "with a plant that harms it or that it harms, tell the user exactly what harms what and ask "
    "whether to go ahead; call plant_in_bed with user_confirmed_harm true only after the user has "
    "said yes to that warning in this conversation. After a change, say in one sentence what you "
    "changed. Answer briefly, in plain text without tables or markdown headings.";

def reply(message: str, today_is: str, history: list[Message]) -> Iterator[ByEvent] by llm(
    tools=[
        garden_overview,
        list_plants,
        companions,
        needs_water_today,
        ready_to_harvest_today,
        what_can_go_in,
        affected_if_removed,
        check_planting,
        plant_in_bed,
        remove_from_bed,
        record_watering,
        add_bed,
        remove_bed,
        add_plant,
        add_companion_pair,
    ],
    conversation=history,
    system_prompt=RULES,
    max_react_iterations=12,
);

sem reply = "Answer the user about their garden, using the tools to read it and to change it only "
    "as they ask.";

sem reply.message = "What the user just said.";

sem reply.today_is = "Today's date, YYYY-MM-DD.";

sem garden_overview = "Every bed: its name, its room, how much is free, and each planting in it "
    "with how many, when planted and when last watered. Use it to find bed names and what is "
    "where.";

sem list_plants = "Every plant the garden knows, with its days between watering and its days from "
    "planting to harvest.";

sem companions = "Which plants help or harm the given plant when they share a bed, and which it "
    "helps or harms. Give an empty plant for every known pair.";

sem companions.plant = "A plant's name, or empty for every pair.";

sem needs_water_today = "The plantings that need water today, with when each was last watered.";

sem ready_to_harvest_today = "The plantings that are ready to harvest today.";

sem what_can_go_in = "What can go in a bed given what is already there: plants that help or are "
    "helped by its plants, plants with no pair there, and plants to keep out; and how much room is "
    "left.";

sem what_can_go_in.bed = "The bed's name, as the user or the garden names it, e.g. 'Bed 2' or '2'.";

sem affected_if_removed = "If a plant were removed, every planting it helps, every planting those "
    "help, and so on, each once. Answers questions like 'if I remove the basil, what is "
    "affected?'. Changes nothing.";

sem affected_if_removed.plant = "The plant that would be removed.";

sem affected_if_removed.bed = "Only remove it from this bed; empty for every bed.";

sem check_planting = "Whether a bed has room for some of a plant, and whether that plant would "
    "harm or be harmed by anything already in the bed. Changes nothing.";

sem plant_in_bed = "Plant some of a plant in a bed, today. It refuses, changing nothing, when the "
    "bed lacks room, or when the plant harms or is harmed by something in the bed and "
    "user_confirmed_harm is false.";

sem plant_in_bed.count = "How many plants.";

sem plant_in_bed.user_confirmed_harm = "True only if you already warned the user of the harm in "
    "this bed and they said to go ahead; otherwise false.";

sem remove_from_bed = "Take some of a plant out of a bed, the most recently planted first.";

sem remove_from_bed.count = "How many to take out; 0 for all of that plant in the bed.";

sem record_watering = "Record that a bed was watered today: every planting in it, or only those of "
    "one plant.";

sem record_watering.plant = "Only this plant; empty for the whole bed.";

sem add_bed = "Add a new bed with a name and room for a number of plants.";

sem add_bed.room = "How many plants the bed has room for.";

sem remove_bed = "Remove a bed and every planting in it.";

sem add_plant = "Teach the garden a new kind of plant.";

sem add_plant.water_every = "Days between watering.";

sem add_plant.harvest_after = "Days from planting to harvest.";

sem add_companion_pair = "Record that one plant helps or harms another when they share a bed.";

sem add_companion_pair.kind = "'helps' or 'harms'.";

def chat(
    g: Garden,
    answer: Callable[[str, str, list[Message]], Iterator[ByEvent]],
    lines: Iterator[str],
    out: any,
) -> int;

def prompts -> Iterator[str];

def run_chat(folder: str = "") -> int;
