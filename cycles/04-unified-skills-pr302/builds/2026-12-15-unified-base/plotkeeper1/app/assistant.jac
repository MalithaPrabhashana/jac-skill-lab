"""The assistant: a chat that reads and changes the garden through tools, printing its answers as they are written."""

import os;
import sys;
import from jaclang.comptime { reads }
import from stdjac { ByError, ByEvent, ByEventKind, Message }

glob kept_in: str = "plotkeeper.json";

glob warned: set[str] = set();

glob may_confirm: set[str] = set();

glob RULES: str = "You are Plotkeeper, a friendly gardening assistant that keeps the user's "
    "vegetable garden, talking in a terminal. Know the garden only through your tools: look up "
    "beds, plantings, plants and pairs before you answer, and never guess them. Change the garden "
    "only when the user asks for that change, and make only the change they asked for: never add, "
    "remove, plant, water or record anything on your own initiative, and a question never changes "
    "anything. If a request is unclear (which bed, which plant, how many, or a name that matches "
    "nothing or several things), ask one short question instead of guessing, and change nothing "
    "until it is answered. Words such as 'everything' or 'all the beds' are clear: they mean every "
    "bed. Planting adds to what a bed holds; if the bed already has that plant, do not decide for "
    "the user that it is done: ask whether they want that many more. Never decide from memory "
    "whether two plants clash: before planting, call check_planting (or plant_in_bed with "
    "confirmed_harm false, which plants only when nothing clashes). When either answers with a "
    "warning, nothing was planted: tell the user which plant harms which and ask whether to plant "
    "anyway. Call plant_in_bed with confirmed_harm true only after the user has said yes to that "
    "warning; if they say no, change nothing. After a change, say in a sentence what changed. "
    "Answer in plain text, briefly, without markdown tables or headings.";

def key_for(bed: str, plant: str) -> str;

def start_turn;

def kept(said: str) -> str;

@reads
def list_beds -> str;

sem list_beds = "List every bed with how full it is, and every planting: how many of which plant "
    "in which bed, planted and last watered when.";

@reads
def bed_details(bed: str) -> str;

sem bed_details = "Show what is planted in one bed.";
sem bed_details.bed = "The bed's name as the user said it, such as 'bed 2' or '2'.";

@reads
def list_plants -> str;

sem list_plants = "List every plant the garden knows, with its days between watering and its days "
    "from planting to harvest.";

@reads
def list_pairs(plant: str) -> str;

sem list_pairs = "List which plants help or harm which when they share a bed.";
sem list_pairs.plant = "Only the pairs this plant is in; empty for every pair.";

@reads
def needs_water_today -> str;

sem needs_water_today = "What needs water today.";

@reads
def ready_today -> str;

sem ready_today = "What is ready to harvest today.";

def what_fits(bed: str) -> str;

sem what_fits = "What can go in a bed given what is already there: the room left, the plants that "
    "can go in (helpers first) and the ones to keep out.";
sem what_fits.bed = "The bed's name.";

def next_to(plant: str) -> str;

sem next_to = "Which plants grow well, badly, or with no known effect next to a plant, wherever it "
    "is.";
sem next_to.plant = "The plant's name.";

def removal_effects(plant: str, bed: str) -> str;

sem removal_effects = "If a plant were removed, which plantings would be affected: every planting "
    "it helps, every planting those help, and so on, within the beds they share. Changes nothing.";
sem removal_effects.plant = "The plant that would be removed.";
sem removal_effects.bed = "Only the plant in this bed; empty for every bed it is in.";

def check_planting(bed: str, plant: str, count: int) -> str;

sem check_planting = "Check, without changing anything, whether a number of one plant can go in a "
    "bed: whether there is room, and whether it harms or is harmed by something already there.";
sem check_planting.bed = "The bed's name.";
sem check_planting.plant = "The plant's name.";
sem check_planting.count = "How many would be planted.";

def plant_in_bed(bed: str, plant: str, count: int, confirmed_harm: bool) -> str;

sem plant_in_bed = "Plant a number of one plant in a bed, today. Only when the user asked for it.";
sem plant_in_bed.bed = "The bed's name.";
sem plant_in_bed.plant = "The plant's name.";
sem plant_in_bed.count = "How many to plant.";
sem plant_in_bed.confirmed_harm = "False, unless the user has said yes to a warning that this "
    "plant harms or is harmed by something in this bed.";

def take_out(bed: str, plant: str, count: int) -> str;

sem take_out = "Take a plant out of a bed. Only when the user asked for it.";
sem take_out.bed = "The bed's name.";
sem take_out.plant = "The plant's name.";
sem take_out.count = "How many to take out; 0 for all of that plant in the bed.";

def record_watering(bed: str, plant: str) -> str;

sem record_watering = "Record that a bed, or one plant in it, was watered today. Only when the "
    "user says they watered it.";
sem record_watering.bed = "The bed's name.";
sem record_watering.plant = "Only this plant; empty for everything in the bed.";

def new_bed(name: str, room: int) -> str;

sem new_bed = "Add a bed. Only when the user asked for it.";
sem new_bed.name = "The bed's name.";
sem new_bed.room = "How many plants it has room for.";

def delete_bed(bed: str) -> str;

sem delete_bed = "Remove a bed and every planting in it. Only when the user asked for it.";
sem delete_bed.bed = "The bed's name.";

def new_plant(name: str, water_every: int, harvest_after: int) -> str;

sem new_plant = "Add a plant the garden can grow. Only when the user asked for it and gave, or "
    "agreed to, its numbers.";
sem new_plant.name = "The plant's name, singular.";
sem new_plant.water_every = "Days between watering.";
sem new_plant.harvest_after = "Days from planting to harvest.";

def new_pair(first: str, how: str, second: str) -> str;

sem new_pair = "Record that one plant helps, or harms, another when they share a bed. Only when "
    "the user asked for it.";
sem new_pair.first = "The plant that helps or harms.";
sem new_pair.how = "Either 'helps' or 'harms'.";
sem new_pair.second = "The plant it helps or harms.";

def converse(message: str, today: str, history: list[Message]) -> Iterator[ByEvent] by llm(
    tools=[
        list_beds,
        bed_details,
        list_plants,
        list_pairs,
        needs_water_today,
        ready_today,
        what_fits,
        next_to,
        removal_effects,
        check_planting,
        plant_in_bed,
        take_out,
        record_watering,
        new_bed,
        delete_bed,
        new_plant,
        new_pair,
    ],
    conversation=history,
    system_prompt=RULES,
);

sem converse = "Answer the user's message about their garden, using the tools to read it and, only "
    "when asked, to change it.";
sem converse.message = "What the user said.";
sem converse.today = "Today's date, YYYY-MM-DD.";

def chat(path: str) -> int;

def test_garden(name: str) -> str;

test "the tools read the garden without changing it" {
    path = test_garden("reads.json");
    assert "bed 1: 9 of 10 planted" in list_beds();
    assert "3 tomato, planted 2026-12-01" in bed_details("2");
    assert "fennel: water every 3 days" in list_plants();
    assert "basil helps tomato" in list_pairs("basil");
    assert "Needs water" in needs_water_today() or "Nothing needs water" in needs_water_today();
    assert "Ready to harvest" in ready_today();
    assert "fennel (fennel harms tomato)" in what_fits("bed 2");
    assert "good: pepper, tomato" in next_to("basil");
    assert removal_effects("squash", "")
        == "Removing squash affects:\n  4 corn in bed 1\n  3 beans in bed 1";
    assert "room for 3 more" in check_planting("bed 2", "pepper", 1);
    assert not os.path.exists(path);
}

test "a change the user asks for is made and kept" {
    path = test_garden("changes.json");
    assert plant_in_bed("bed 2", "peppers", 2, False).startswith("Planted. 2 pepper in bed 2");
    assert os.path.exists(path);
    record_watering("bed 2", "");
    new_bed("bed 3", 5);
    new_plant("kale", 3, 55);
    new_pair("kale", "helps", "beans");
    take_out("bed 1", "corn", 1);
    load(path);
    assert "2 pepper" in bed_details("bed 2");
    assert "bed 3: 0 of 5 planted" in list_beds();
    assert "kale helps beans" in list_pairs("kale");
    assert "3 corn" in bed_details("bed 1");
    delete_bed("bed 3");
    load(path);
    assert "bed 3" not in list_beds();
}

test "planting next to a harmful plant waits for the user's yes" {
    test_garden("harm.json");
    start_turn();
    said = plant_in_bed("bed 2", "fennel", 1, False);
    assert said.startswith("NOTHING WAS PLANTED") and "fennel harms tomato" in said;
    assert plant_in_bed("bed 2", "fennel", 1, True).startswith("NOTHING WAS PLANTED");
    assert "fennel" not in bed_details("bed 2");
    start_turn();
    assert plant_in_bed("bed 2", "fennel", 1, True).startswith("Planted. 1 fennel in bed 2");
}

test "a yes is only taken for a clash warned of in the turn before" {
    test_garden("yes.json");
    start_turn();
    assert plant_in_bed("bed 2", "potato", 1, True).startswith("NOTHING WAS PLANTED");
    start_turn();
    start_turn();
    assert plant_in_bed("bed 2", "potato", 1, True).startswith("NOTHING WAS PLANTED");
    assert "potato" not in bed_details("bed 2");
}

test "a check that warns lets the next turn's yes plant" {
    test_garden("check.json");
    start_turn();
    assert "Warning: potato harms tomato" in check_planting("bed 2", "potato", 1);
    start_turn();
    assert plant_in_bed("bed 2", "potatoes", 1, True).startswith("Planted. 1 potato");
}

test "a wrong name fails the tool, and changes nothing" {
    path = test_garden("wrong.json");
    for bad in [
        lambda { plant_in_bed("bed 9", "tomato", 1, False); },
        lambda { plant_in_bed("bed 2", "kale", 1, False); },
        lambda { bed_details("bed 9"); },
        lambda { removal_effects("kale", ""); },
    ] {
        try {
            bad();
            assert False, "no error";
        } except NotFound {}
    }
    assert not os.path.exists(path);
}

test "chat needs an API key and stops at once without one" {
    test_garden("chat.json");
    os.environ.pop("OPENAI_API_KEY", None);
    os.environ.pop("JAC_LLM_KEY", None);
    assert chat(kept_in) == 1;
}
