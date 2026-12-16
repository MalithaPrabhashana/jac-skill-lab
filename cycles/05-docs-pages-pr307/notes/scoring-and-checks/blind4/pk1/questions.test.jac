test "what needs water is due today or overdue" {
    seed_builtins();
    add_bed("bed 1", 10);
    plant_in("tomato", "bed 1", 1, "2026-06-01", False);
    plant_in("onion", "bed 1", 1, "2026-06-01", False);
    plant_in("carrot", "bed 1", 1, "2026-06-02", False);
    set_today("2026-06-03");
    assert [plant_of(there).name for there in needs_water()] == ["tomato"];
    set_today("2026-06-05");
    assert [plant_of(there).name for there in needs_water()] == ["tomato", "onion", "carrot"];
    water("bed 1", "", "2026-06-05");
    assert needs_water() == [];
}

test "what is ready to harvest" {
    seed_builtins();
    add_bed("bed 1", 10);
    plant_in("radish", "bed 1", 4, "2026-05-01", False);
    plant_in("tomato", "bed 1", 1, "2026-05-01", False);
    set_today("2026-05-25");
    assert ready_to_harvest() == [];
    set_today("2026-05-26");
    assert [plant_of(there).name for there in ready_to_harvest()] == ["radish"];
}

test "what fits a bed sorts plants by their neighbours" {
    seed_builtins();
    add_bed("bed 1", 5);
    plant_in("tomato", "bed 1", 2, "", False);
    advice = what_fits("1");
    assert advice.bed == "bed 1" and advice.room_left == 3;
    assert "basil (helps tomato)" in advice.good;
    assert "carrot (helped by tomato)" in advice.good;
    assert "lettuce" in advice.fine;
    assert "fennel (fennel harms tomato)" in advice.bad;
    assert "potato (potato harms tomato; tomato harms potato)" in advice.bad;
    names = [s.split(" ")[0] for s in advice.good + advice.fine + advice.bad];
    assert len(names) == len(plants()) and len(set(names)) == len(names);
}

test "removing a plant affects what it helps, and on, each once" {
    seed_builtins();
    add_bed("bed 1", 20);
    plant_in("marigold", "bed 1", 1, "", False);
    plant_in("tomato", "bed 1", 2, "", False);
    plant_in("carrot", "bed 1", 3, "", False);
    plant_in("onion", "bed 1", 2, "", False);
    plant_in("lettuce", "bed 1", 1, "", False);
    hit = [plant_of(there).name for there in removing("marigold", "")];
    assert hit == ["tomato", "carrot", "onion"];
    assert [plant_of(there).name for there in removing("onion", "")] == ["carrot"];
    assert removing("lettuce", "") == [];
}

test "help reaches only plantings that share a bed" {
    seed_builtins();
    add_bed("bed 1", 10);
    add_bed("bed 2", 10);
    plant_in("basil", "bed 1", 1, "", False);
    plant_in("tomato", "bed 1", 1, "", False);
    plant_in("tomato", "bed 2", 1, "", False);
    hit = removing("basil", "");
    assert len(hit) == 1 and bed_of(hit[0]).name == "bed 1";
    plant_in("basil", "bed 2", 1, "", False);
    assert len(removing("basil", "bed 2")) == 1;
    assert len(removing("basil", "")) == 2;
}

test "every planting of a removed plant is a start, never a result" {
    seed_builtins();
    add_bed("bed 1", 10);
    plant_in("bean", "bed 1", 1, "", False);
    plant_in("corn", "bed 1", 1, "", False);
    plant_in("bean", "bed 1", 1, "", False);
    hit = removing("bean", "");
    assert [plant_of(there).name for there in hit] == ["corn"];
}

test "asking about a plant a bed lacks is a wrong name" {
    seed_builtins();
    add_bed("bed 1", 10);
    try {
        removing("basil", "bed 1");
        assert False, "no error for basil the bed does not hold";
    } except WrongName {}
    assert removing("basil", "") == [];
}
