"""The garden assistant: a chat whose model reads and changes the garden only through the tools given here."""

import from jaclang.comptime { reads }
import from stdjac { ByError, ByEvent, ByEventKind, Message }

glob turn: int = 0;

glob warned: dict[str, int] = {};

obj BedView {
    has name: str,
        room: int,
        free: int,
        plantings: list[str] = [];
}

obj PlantView {
    has name: str,
        water_every_days: int,
        days_to_harvest: int;
}

@reads
def look_at_garden -> list[BedView];

@reads
def list_plants -> list[PlantView];

def companions(plant: str) -> Companions;

@reads
def what_needs_water(day: str = "") -> list[str];

@reads
def what_is_ready(day: str = "") -> list[str];

def what_fits(bed: str) -> BedFit;

def what_is_affected(plant: str, bed: str = "") -> list[str];

def add_bed(name: str, room: int) -> str;

def remove_bed(name: str) -> str;

def add_plant(name: str, water_every_days: int, days_to_harvest: int) -> str;

def add_relation(plant: str, kind: str, other: str) -> str;

def plant(plant: str, bed: str, count: int, day: str = "", anyway: bool = False) -> str;

def unplant(plant: str, bed: str, count: int = 0) -> str;

def record_watering(bed: str, plant: str = "", day: str = "") -> str;

def next_turn;

def talk(message: str, today: str, history: list[Message]) -> Iterator[ByEvent] by llm(
    tools=[
        look_at_garden,
        list_plants,
        companions,
        what_needs_water,
        what_is_ready,
        what_fits,
        what_is_affected,
        add_bed,
        remove_bed,
        add_plant,
        add_relation,
        plant,
        unplant,
        record_watering,
    ],
    conversation=history,
    max_react_iterations=10,
);

def chat(show_actions: bool = False) -> int;

sem talk = "You are Plotkeeper, a friendly assistant for one vegetable garden. You know the garden "
    "only through\n"
    "your tools: look before you answer, and never guess what is planted, where, or when.\n\n"
    "Rules:\n"
    "- Change the garden only when the gardener asks for that change, and change only what they "
    "asked for. Questions,\n"
    "  suggestions and plans change nothing. Do not tidy up, water, add or remove anything on your "
    "own.\n"
    "- If a request is unclear, ask before changing anything: which bed, which plant, how many. "
    "When the gardener does\n"
    "  not name a bed and the garden has more than one, ask which bed. Do not pick one for them.\n"
    "- Before planting, if `plant` is refused because a plant harms a neighbour (or a neighbour "
    "harms it), tell the\n"
    "  gardener which plants clash and ask whether to plant it anyway. Call `plant` again with "
    "anyway=true only after\n"
    "  they say yes in a later message.\n"
    "- If a tool fails because a name is unknown, say so and offer the names that exist.\n"
    "- Help only counts between plants in the same bed. Asked what can go next to a plant, say "
    "what it helps, what helps it and what to keep away (companions), and, where it is planted, "
    "what still fits that bed (what_fits).\n"
    "- Answer briefly, in plain words, as a gardener would. After a change, say what you changed.";
sem talk.message = "What the gardener just said.";
sem talk.today = "Today's date, YYYY-MM-DD.";

sem BedView = "A bed: its room, how many more plants fit, and what is planted in it.";
sem PlantView = "A kind of plant the garden knows.";

sem look_at_garden = "Every bed, its room and free room, and its plantings (count, plant, date "
    "planted, last watered).";
sem list_plants = "Every plant the garden knows, with its days between watering and days to "
    "harvest.";
sem companions = "Which plants a plant helps, which help it, and which to keep away from it when "
    "they share a bed.";
sem companions.plant = "The plant's name.";
sem what_needs_water = "The plantings that need water on a day: those whose days between watering "
    "have passed since last watered.";
sem what_needs_water.day = "YYYY-MM-DD; empty for today.";
sem what_is_ready = "The plantings ready to harvest on a day.";
sem what_is_ready.day = "YYYY-MM-DD; empty for today.";
sem what_fits = "What can go in a bed given what is already there: its free room, the plants that "
    "fit (with what they help or are helped by there, best first), and the plants kept out, with "
    "why.";
sem what_fits.bed = "The bed's name.";
sem what_is_affected = "If a plant were removed: every planting it helps in the beds it shares, "
    "every planting those help, and so on, each once. Changes nothing.";
sem what_is_affected.plant = "The plant that would be removed.";
sem what_is_affected.bed = "Only the plant in this bed would be removed; empty for every bed.";
sem add_bed = "Add a bed. Only when the gardener asks for a new bed.";
sem add_bed.name = "The bed's name, such as 'bed 3'.";
sem add_bed.room = "How many plants fit in it.";
sem remove_bed = "Remove a bed and everything planted in it. Only when the gardener asks for "
    "exactly that.";
sem remove_bed.name = "The bed's name.";
sem add_plant = "Teach the garden a new kind of plant.";
sem add_plant.water_every_days = "Days between waterings.";
sem add_plant.days_to_harvest = "Days from planting to harvest.";
sem add_relation = "Record that one plant helps or harms another when they share a bed.";
sem add_relation.kind = "'helps' or 'harms'.";
sem plant = "Plant some of a plant in a bed. Refused when there is no room, or when it would share "
    "the bed with a plant it harms or that harms it, unless anyway is true.";
sem plant.plant = "The plant's name, such as 'tomato'.";
sem plant.bed = "The bed's name, as the garden has it.";
sem plant.count = "How many to plant.";
sem plant.day = "The day planted, YYYY-MM-DD; empty for today.";
sem plant.anyway = "True only after the gardener has been told of the harmful neighbour and agreed "
    "to plant anyway.";
sem unplant = "Take some or all of a plant out of a bed, the most recently planted first.";
sem unplant.count = "How many to take out; 0 for all of it.";
sem record_watering = "Record that a bed, or one plant in it, was watered.";
sem record_watering.plant = "Only this plant in the bed; empty for the whole bed.";
sem record_watering.day = "YYYY-MM-DD; empty for today.";
