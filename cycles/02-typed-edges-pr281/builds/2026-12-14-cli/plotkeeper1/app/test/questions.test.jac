def sample -> Garden {
    g = Garden(path="unused.json");
    for (name, water, harvest) in [
        ("marigold", 3, 50),
        ("tomato", 2, 75),
        ("carrot", 3, 70),
        ("onion", 4, 100),
        ("cabbage", 2, 80),
        ("basil", 2, 60),
        ("fennel", 4, 90),
        ("lettuce", 2, 45),
    ] {
        g.add_plant(name, water, harvest);
    }
    for (a, b) in [
        ("marigold", "tomato"),
        ("tomato", "carrot"),
        ("carrot", "onion"),
        ("onion", "carrot"),
        ("onion", "cabbage"),
        ("basil", "tomato"),
    ] {
        g.relate(a, "helps", b);
    }
    g.relate("fennel", "harms", "tomato");
    g.add_bed("Bed 1", 20);
    g.add_bed("Bed 2", 6);
    return g;
}

test "what needs water is what was watered too long ago" {
    g = sample();
    g.put("Bed 1", "tomato", 2, date(2026, 6, 1));
    g.put("Bed 1", "onion", 2, date(2026, 6, 1));
    g.put("Bed 2", "basil", 1, date(2026, 6, 2));
    due = needs_water(g, date(2026, 6, 3));
    assert [t.label() for t in due] == ["2 tomato in Bed 1"];
    g.record_watering("Bed 1", "tomato", date(2026, 6, 3));
    assert needs_water(g, date(2026, 6, 3)) == [];
    assert [t.plant().name for t in needs_water(g, date(2026, 6, 5))] == [
        "basil",
        "tomato",
        "onion",
    ];
    assert "Nothing needs water" in water_text(g, date(2026, 6, 3));
}

test "what is ready to harvest is what has grown long enough" {
    g = sample();
    g.put("Bed 1", "lettuce", 2, date(2026, 6, 1));
    g.put("Bed 1", "tomato", 1, date(2026, 6, 1));
    assert ready_to_harvest(g, date(2026, 7, 15)) == [];
    assert [t.plant().name for t in ready_to_harvest(g, date(2026, 7, 16))] == ["lettuce"];
    assert len(ready_to_harvest(g, date(2026, 8, 15))) == 2;
}

test "what fits a bed sorts plants by what is there" {
    g = sample();
    g.put("Bed 2", "tomato", 2, date(2026, 6, 1));
    fit = what_fits(g, "2");
    assert "basil" in [c.plant.name for c in fit.good];
    assert "carrot" in [c.plant.name for c in fit.good];
    assert [c.plant.name for c in fit.bad] == ["fennel"];
    assert "lettuce" in [c.plant.name for c in fit.fine];
    text = fits_text(g, "bed 2");
    assert "room for 4 more" in text;
    assert "fennel harms the tomato in Bed 2" in text;
}

test "removing a plant affects every planting it helps, and on, each once" {
    g = sample();
    day = date(2026, 6, 1);
    g.put("Bed 1", "marigold", 1, day);
    g.put("Bed 1", "tomato", 2, day);
    g.put("Bed 1", "carrot", 3, day);
    g.put("Bed 1", "onion", 2, day);
    g.put("Bed 1", "cabbage", 1, day);
    g.put("Bed 1", "lettuce", 1, day);
    effects = affected_by_removing(g, "marigold");
    assert [e.planting.plant().name for e in effects] == ["tomato", "carrot", "onion", "cabbage"];
    assert [e.via.plant().name for e in effects] == ["marigold", "tomato", "carrot", "onion"];
}

test "the help chain stays inside a bed" {
    g = sample();
    day = date(2026, 6, 1);
    g.put("Bed 1", "basil", 1, day);
    g.put("Bed 1", "tomato", 1, day);
    g.put("Bed 2", "carrot", 1, day);
    assert [e.planting.label() for e in affected_by_removing(g, "basil")] == ["1 tomato in Bed 1"];
    g.put("Bed 2", "basil", 1, day);
    g.put("Bed 2", "tomato", 1, day);
    labels = [e.planting.label() for e in affected_by_removing(g, "basil", "Bed 2")];
    assert labels == ["1 tomato in Bed 2", "1 carrot in Bed 2"];
    assert len(affected_by_removing(g, "basil")) == 3;
}

test "a plant that is not planted, or helps nothing, affects nothing" {
    g = sample();
    assert "affects nothing" in affected_text(g, "marigold");
    g.put("Bed 1", "lettuce", 1, date(2026, 6, 1));
    assert affected_by_removing(g, "lettuce") == [];
    try {
        affected_text(g, "tomato", "Bed 9");
        assert False, "no error";
    } except Exception as e {
        assert type(e).__name__ == "WrongName";
    }
}
