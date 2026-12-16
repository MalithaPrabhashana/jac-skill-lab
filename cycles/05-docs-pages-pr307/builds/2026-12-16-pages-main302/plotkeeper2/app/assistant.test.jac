def fresh_garden -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "assistant.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    open_garden(path);
    add_bed("bed 1", 6);
    chat_today = date(2026, 5, 1);
    turn = 1;
    warned_at.clear();
    return path;
}

def kept(path: str) -> str {
    with open(path) as f {
        return f.read();
    }
}

test "the tools read the garden" {
    fresh_garden();
    plant_in("tomato", "bed 1", 2, "2026-04-20");
    assert "2 tomato" in show_garden();
    assert "basil helps tomato" in show_pairs("tomato");
    assert "tomato" in needs_water_today();
    assert ready_today() == "Nothing is ready to harvest.";
    assert "basil: helps the tomato" in what_can_go_in("bed 1");
    assert removal_effects("tomato", "") == "Removing tomato affects no other planting.";
    assert "marigold" in show_plants();
}

test "a wrong name comes back to the model as text, not an error" {
    fresh_garden();
    assert show_pairs("kale").startswith("Not done: no plant named 'kale'");
    assert what_can_go_in("bed 9").startswith("Not done: no bed named 'bed 9'");
    assert put_plants("tomato", "bed 9", 1, "", False).startswith("Not done:");
    assert take_out("tomato", "bed 1", 0) == "Not done: bed 1 has no tomato";
}

test "a change is made and kept in the garden's file" {
    path = fresh_garden();
    got = put_plants("tomatoes", "bed 1", 3, "", False);
    assert got == "Planted 3 tomato in bed 1 on 2026-05-01. bed 1 has room for 3 more.";
    assert '"plant": "tomato"' in kept(path);
    assert record_watering("bed 1", "", "2026-05-03").startswith("Recorded 1 planting");
    assert '"watered": "2026-05-03"' in kept(path);
    assert take_out("tomato", "bed 1", 1) == "Took out 1 tomato from bed 1.";
    assert create_bed("bed 2", 4) == "Added bed 2, with room for 4.";
    assert create_plant("kale", 3, 55).startswith("Added kale");
    assert create_pair("kale", "helps", "onion") == "Noted: kale helps onion.";
    assert remove_empty_bed("bed 2") == "Removed bed 2.";
    assert '"first": "kale"' in kept(path) and "bed 2" not in kept(path);
}

test "no room is said before any warning" {
    fresh_garden();
    plant_in("onion", "bed 1", 6, "2026-04-01");
    assert put_plants("bean", "bed 1", 1, "", True)
        == "Not planted: bed 1 has room for 0 more, not 1.";
    assert warned_at == {};
}

test "planting next to a harmful plant waits for the user's yes in a later turn" {
    fresh_garden();
    plant_in("onion", "bed 1", 1, "2026-04-01");
    first = put_plants("bean", "bed 1", 1, "", False);
    assert first.startswith("This needs the user's yes first, and nothing is planted yet");
    assert "the onion in bed 1 harms bean" in first;
    assert put_plants("bean", "bed 1", 1, "", True).startswith("This needs the user's yes first");
    assert len(plantings_in(find_bed("bed 1"))) == 1;
    turn = 2;
    assert put_plants("bean", "bed 1", 1, "", True).startswith("Planted 1 bean in bed 1");
    assert len(plantings_in(find_bed("bed 1"))) == 2;
    assert warned_at == {};
}

test "a yes in the next turn still counts after an unconfirmed call in it" {
    fresh_garden();
    plant_in("onion", "bed 1", 1, "2026-04-01");
    put_plants("bean", "bed 1", 1, "", False);
    turn = 2;
    assert put_plants("bean", "bed 1", 1, "", False).startswith("This needs");
    assert put_plants("bean", "bed 1", 1, "", True).startswith("Planted 1 bean");
}

test "an old warning does not stand for a yes" {
    fresh_garden();
    plant_in("onion", "bed 1", 1, "2026-04-01");
    put_plants("bean", "bed 1", 1, "", False);
    turn = 3;
    assert put_plants("bean", "bed 1", 1, "", True).startswith("This needs");
    turn = 4;
    assert put_plants("bean", "bed 1", 1, "", True).startswith("Planted 1 bean");
}

test "a warning for one plant is no yes for another" {
    fresh_garden();
    plant_in("onion", "bed 1", 1, "2026-04-01");
    put_plants("bean", "bed 1", 1, "", False);
    turn = 2;
    assert put_plants("pea", "bed 1", 1, "", True).startswith("This needs");
    assert len(plantings_in(find_bed("bed 1"))) == 1;
}

test "a planting with no harm needs no confirmation" {
    fresh_garden();
    plant_in("onion", "bed 1", 1, "2026-04-01");
    assert put_plants("carrot", "bed 1", 2, "2026-04-15", False)
        == "Planted 2 carrot in bed 1 on 2026-04-15. bed 1 has room for 3 more.";
}

test "chat without a key says so and ends with status 1" {
    os.environ.pop("OPENAI_API_KEY", None);
    os.environ.pop("JAC_LLM_KEY", None);
    assert chat(date(2026, 5, 1)) == 1;
}
