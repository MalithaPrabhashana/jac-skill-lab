import os;

test "what needs water and what is ready depend on the day" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "due.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    open_garden(path);
    add_bed("b", 10);
    plant_in("radish", "b", 4, "2026-03-01");
    plant_in("garlic", "b", 2, "2026-03-01");
    assert needs_water(date(2026, 3, 2)) == [];
    assert [plant_of(pl).name for pl in needs_water(date(2026, 3, 3))] == ["radish"];
    assert len(needs_water(date(2026, 3, 6))) == 2;
    assert ready_to_harvest(date(2026, 3, 28)) == [];
    assert [plant_of(pl).name for pl in ready_to_harvest(date(2026, 3, 29))] == ["radish"];
}

test "what fits a bed puts companions first and keeps harmful plants out" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "fits.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    open_garden(path);
    add_bed("b", 10);
    plant_in("tomato", "b", 1);
    good = good_fits(find_bed("b"));
    names = [f.plant.name for f in good];
    assert "potato" not in names;
    assert "cabbage" not in names;
    assert set(names[:3]) == {"basil", "garlic", "marigold"};
    assert "helps tomato" in good[0].reasons;
    bad = [f.plant.name for f in bad_fits(find_bed("b"))];
    assert bad == ["cabbage", "potato"];
}

test "removing a plant affects what it helps, and what those help, once each" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "chain.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    open_garden(path);
    add_bed("c", 20);
    add_bed("d", 20);
    for p in ["onion", "lettuce", "radish", "cucumber", "carrot", "tomato"] {
        plant_in(p, "c", 1, "", True);
    }
    plant_in("lettuce", "c", 1, "2026-01-01");
    plant_in("lettuce", "d", 1);
    walk = affected_by(find_plant("onion"));
    names = [plant_of(pl).name for pl in walk.found];
    assert sorted(names) == ["carrot", "cucumber", "lettuce", "lettuce", "radish"];
    assert len(set([jid(pl) for pl in walk.found])) == len(walk.found);
    assert all([bed_of(pl).name == "c" for pl in walk.found]);
    back = affected_by(find_plant("carrot"));
    assert "carrot" not in [plant_of(pl).name for pl in back.found];
    assert "onion" in [plant_of(pl).name for pl in back.found];
    assert affected_by(find_plant("tomato")).found == [];
    assert affected_by(find_plant("onion"), find_bed("d")).found == [];
    assert affected_by(find_plant("pea")).starts == [];
}
