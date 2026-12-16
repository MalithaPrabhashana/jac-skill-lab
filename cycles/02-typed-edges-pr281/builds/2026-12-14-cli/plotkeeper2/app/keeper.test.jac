import os;

def fresh_keeper -> Keeper {
    k = open_keeper("", date(2026, 6, 1));
    k.add_bed("bed 1", 10);
    k.add_bed("bed 2", 3);
    return k;
}

test "plant answers with the planting, and notes a confirmed clash" {
    k = fresh_keeper();
    assert k.plant("tomatoes", "1", 3, "2026-05-01", False)
        == "Planted #1 3 tomatoes in bed 1, planted 2026-05-01.";
    said = k.plant("potato", "bed 1", 1, "", True);
    assert said.startswith("Planted #2 1 potato in bed 1, planted 2026-06-01.");
    assert "tomato" in said;
}

test "plant refuses a harmful neighbour until confirmed" {
    k = fresh_keeper();
    k.plant("tomato", "bed 1", 1, "", False);
    try {
        k.plant("potato", "bed 1", 1, "", False);
        assert False, "planted next to a plant it harms";
    } except Refused {}
    assert k.list_plantings("") == "#1 1 tomato in bed 1, planted 2026-06-01";
}

test "the lists read the garden" {
    k = fresh_keeper();
    k.plant("carrot", "bed 2", 2, "", False);
    assert k.list_beds()
        == "bed 1: 0 of 10 places used\n"
            "bed 2: 2 of 3 places used\n"
            "  #1 2 carrots in bed 2, planted 2026-06-01";
    assert k.list_plantings("bed 1") == "Nothing is planted.";
    assert "basil helps tomato" in k.list_pairs("basil").split("\n");
    assert "potato harms tomato" in k.list_pairs("").split("\n");
    assert "kale" not in k.list_plants();
    k.add_plant("Kale", 3, 55);
    assert "kale: water every 3 days, harvest after 55 days" in k.list_plants().split("\n");
}

test "watering by number, by bed and everything due, each once" {
    k = fresh_keeper();
    k.plant("tomato", "bed 1", 1, "2026-05-20", False);
    k.plant("basil", "bed 1", 1, "2026-05-31", False);
    k.plant("carrot", "bed 2", 1, "2026-05-01", False);
    assert k.needs_water().split("\n")[0] == "Needs water today (2026-06-01):";
    said = k.record_watering([1, 1], "bed 1", True);
    assert said.count("#1 ") == 1 and said.count("#2 ") == 1 and said.count("#3 ") == 1;
    assert k.needs_water() == "Nothing needs water today (2026-06-01).";
}

test "what fits a bed, and a full bed" {
    k = fresh_keeper();
    k.plant("tomato", "bed 2", 1, "", False);
    said = k.what_fits("bed 2");
    assert said.startswith("bed 2 has room for 2 more plants. Already there: tomato.");
    assert "basil (helps tomato)" in said;
    assert "potato (harms tomato)" in said;
    k.plant("basil", "bed 2", 2, "", False);
    assert k.what_fits("bed 2").startswith("bed 2 is full");
}

test "affected by a plant's name or a planting's number" {
    k = fresh_keeper();
    k.plant("basil", "bed 1", 1, "", False);
    k.plant("tomato", "bed 1", 2, "", False);
    k.plant("carrot", "bed 1", 2, "", False);
    k.plant("onion", "bed 1", 1, "", False);
    k.plant("basil", "bed 2", 1, "", False);
    said = k.affected("basil", "");
    assert said.split("\n")[0] == "Removing basil affects 3 plantings:";
    assert "  #4 1 onion in bed 1, planted 2026-06-01 (helped by carrot)" in said.split("\n");
    assert k.affected("#5", "").startswith(
        "Removing planting #5 (basil in bed 2) affects no other planting"
    );
    assert k.affected("squash", "").startswith("No squash is planted");
}

test "a Keeper with a path saves after each change" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "garden.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    k = open_keeper(path, date(2026, 6, 1));
    k.add_bed("bed 1", 4);
    k.plant("basil", "bed 1", 1, "", False);
    again = open_keeper(path, date(2026, 6, 2));
    assert again.list_plantings("") == "#1 1 basil in bed 1, planted 2026-06-01";
}
