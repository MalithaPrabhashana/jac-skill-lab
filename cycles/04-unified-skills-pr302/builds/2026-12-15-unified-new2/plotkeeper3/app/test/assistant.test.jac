import os;

test "the assistant's planting tool refuses a harmful neighbour unless told anyway" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "tools.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    open_garden(path);
    assert "bed 1" in add_new_bed("bed 1", 5);
    assert "planted 2 tomato" in plant_in_bed("tomatoes", "1", 2);
    try {
        plant_in_bed("potato", "bed 1", 1);
        assert False, "no error";
    } except HarmfulNeighbour as e {
        assert "potato harms tomato" in str(e);
    }
    assert "2 of 5" in list_beds();
    assert "3 of 5" in plant_in_bed("potato", "bed 1", 1, True);
}

test "the assistant's read tools answer from the garden" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "reads.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    open_garden(path);
    add_new_bed("b", 6);
    plant_in_bed("basil", "b", 1);
    plant_in_bed("tomato", "b", 2);
    assert "tomato" in companions_of("basil");
    assert "Removing the basil affects 1 planting" in affected_if_removed("basil");
    assert "Keep out" in what_fits("b");
    assert "Nothing needs water" in water_today();
    assert "basil" in list_plantings("b");
    assert "removed 2 tomato" in remove_from_bed("tomato", "b");
    assert "recorded watering of 1" in record_watering_done("b");
}

test "the tools that change the garden are the ones the chat reports" {
    assert "plant_in_bed" in CHANGES;
    assert "list_beds" not in CHANGES;
}
