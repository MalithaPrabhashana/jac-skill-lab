import os;
import from datetime { date }

def fresh(name: str) {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name + ".json");
    if os.path.exists(path) {
        os.remove(path);
    }
    load_garden(path);
}

test "what needs water, by each plant's days" {
    fresh("t1");
    add_bed("A", 10);
    plant_in("basil", "A", 1, on="2026-12-10");
    plant_in("onion", "A", 1, on="2026-12-10");
    assert [plant_of(p).name for p in needs_water(date(2026, 12, 11))] == [];
    assert [plant_of(p).name for p in needs_water(date(2026, 12, 12))] == ["basil"];
    assert [plant_of(p).name for p in needs_water(date(2026, 12, 14))] == ["basil", "onion"];
    record_watering("A", "basil", on="2026-12-14");
    assert [plant_of(p).name for p in needs_water(date(2026, 12, 14))] == ["onion"];
    assert "1 day overdue" in water_text(date(2026, 12, 15));
}

test "what is ready to harvest" {
    fresh("t2");
    add_bed("A", 10);
    plant_in("radish", "A", 1, on="2026-11-01");
    plant_in("garlic", "A", 1, on="2026-11-01");
    assert [plant_of(p).name for p in ready_to_harvest(date(2026, 11, 25))] == [];
    assert [plant_of(p).name for p in ready_to_harvest(date(2026, 11, 26))] == ["radish"];
    assert "Nothing is ready" in harvest_text(date(2026, 11, 2));
}

test "what fits a bed leaves out harm and puts help first" {
    fresh("t3");
    add_bed("A", 10);
    plant_in("tomato", "A", 1);
    fits = what_fits("A");
    names = [c.plant for c in fits];
    assert "potato" not in names and "fennel" not in names;
    assert "pea" in names;
    top = {c.plant: c.good for c in fits};
    assert top["basil"] == ["helps tomato"];
    assert top["carrot"] == ["helped by tomato"];
    assert len(fits[0].good) > 0;
    assert "room for 9 more" in fits_text("A");
}

test "removing a plant follows help as far as it goes, each planting once" {
    fresh("t4");
    add_bed("A", 10);
    add_bed("B", 10);
    plant_in("basil", "A", 1);
    plant_in("tomato", "A", 1);
    plant_in("carrot", "A", 1);
    plant_in("onion", "A", 1);
    plant_in("lettuce", "A", 1);
    plant_in("radish", "A", 1);
    plant_in("pea", "A", 1, force=True);
    plant_in("tomato", "B", 1);
    plant_in("carrot", "B", 1);
    found = affected_by("basil");
    assert [(plant_of(p).name, bed_of(p).name) for p in found] == [
        ("tomato", "A"),
        ("carrot", "A"),
        ("onion", "A"),
        ("lettuce", "A"),
        ("radish", "A"),
    ];
    assert len({p.id for p in found}) == len(found);
}

test "removal in one bed reaches only that bed" {
    fresh("t5");
    add_bed("A", 10);
    add_bed("B", 10);
    plant_in("tomato", "A", 1);
    plant_in("carrot", "A", 1);
    plant_in("tomato", "B", 1);
    plant_in("pea", "B", 1);
    assert [bed_of(p).name for p in affected_by("tomato", "B")] == [];
    assert [plant_of(p).name for p in affected_by("tomato", "A")] == ["carrot"];
    assert "affects no other planting" in affected_text("tomato", "B");
    assert "There is no basil planted" in affected_text("basil");
}

test "help that loops back is listed once" {
    fresh("t6");
    add_bed("A", 10);
    plant_in("corn", "A", 1);
    plant_in("bean", "A", 1);
    plant_in("squash", "A", 1);
    plant_in("corn", "A", 1);
    found = affected_by("bean");
    names = sorted([plant_of(p).name for p in found]);
    assert names == ["corn", "corn", "squash"], f"{names}";
}
