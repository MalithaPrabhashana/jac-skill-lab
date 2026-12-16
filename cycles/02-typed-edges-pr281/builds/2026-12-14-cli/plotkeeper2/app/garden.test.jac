test "the starter garden knows at least ten pairs, helping and harming" {
    g = starter_garden();
    pairs = g.pairs();
    assert len(pairs) >= 10;
    assert len([p for p in pairs if p.relation == Relation.HELPS]) > 0;
    assert len([p for p in pairs if p.relation == Relation.HARMS]) > 0;
    assert len(g.beds()) == 0;
    assert len(g.plantings()) == 0;
}

test "a pair works both ways" {
    g = starter_garden();
    tomato = g.find_plant("tomato");
    basil = g.find_plant("basil");
    potato = g.find_plant("potato");
    assert g.relation(tomato, basil) == Relation.HELPS;
    assert g.relation(basil, tomato) == Relation.HELPS;
    assert g.relation(potato, tomato) == Relation.HARMS;
    assert g.relation(basil, potato) is None;
}

test "user pairs are added once, and a known pair is refused" {
    g = starter_garden();
    g.add_plant("kale", 3, 55);
    g.add_pair("kale", "dill", Relation.HELPS);
    assert g.relation(g.find_plant("dill"), g.find_plant("kale")) == Relation.HELPS;
    for (a, b) in [("dill", "kale"), ("kale", "kale")] {
        try {
            g.add_pair(a, b, Relation.HARMS);
            assert False, "pair accepted";
        } except Refused {}
    }
}

test "beds and plants are found by forgiving names" {
    g = starter_garden();
    g.add_bed("Bed 2", 4);
    assert g.find_bed("bed 2").name == "Bed 2";
    assert g.find_bed("2").name == "Bed 2";
    assert g.find_bed("  BED   2 ").name == "Bed 2";
    assert g.find_plant("Tomatoes").name == "tomato";
    assert g.find_plant("beans").name == "bean";
    assert g.find_plant("radishes").name == "radish";
}

test "a wrong name raises UnknownName" {
    g = starter_garden();
    g.add_bed("bed 1", 4);
    for attempt in ["bed", "plant", "planting"] {
        try {
            if attempt == "bed" {
                g.find_bed("bed 9");
            } elif attempt == "plant" {
                g.find_plant("kale");
            } else {
                g.find_planting(7);
            }
            assert False, f"found a {attempt}";
        } except UnknownName {}
    }
}

test "a bed needs a new name and some room" {
    g = starter_garden();
    g.add_bed("bed 1", 4);
    for (name, size) in [("BED 1", 3), ("bed 2", 0), ("  ", 3)] {
        try {
            g.add_bed(name, size);
            assert False, f"accepted {name}";
        } except Refused {}
    }
    assert len(g.beds()) == 1;
}

test "planting respects the room left in a bed" {
    g = starter_garden();
    bed = g.add_bed("bed 1", 4);
    g.put(g.find_plant("tomato"), bed, 3, date(2026, 5, 1), False);
    assert g.used(bed) == 3;
    try {
        g.put(g.find_plant("basil"), bed, 2, date(2026, 5, 1), False);
        assert False, "overfilled";
    } except Refused {}
    g.put(g.find_plant("basil"), bed, 1, date(2026, 5, 1), False);
    assert g.used(bed) == 4;
}

test "a plant is not put next to one it harms unless confirmed" {
    g = starter_garden();
    bed = g.add_bed("bed 1", 10);
    g.put(g.find_plant("tomato"), bed, 2, date(2026, 5, 1), False);
    potato = g.find_plant("potato");
    assert [p.name for p in g.clashes(potato, bed)] == ["tomato"];
    try {
        g.put(potato, bed, 1, date(2026, 5, 1), False);
        assert False, "planted next to a plant it harms";
    } except Clash as e {
        assert "tomato" in str(e);
    }
    assert len(g.plantings()) == 1;
    g.put(potato, bed, 1, date(2026, 5, 1), True);
    assert len(g.plantings()) == 2;
}

test "plantings are numbered, and taking one out leaves the rest" {
    g = starter_garden();
    bed = g.add_bed("bed 1", 10);
    a = g.put(g.find_plant("carrot"), bed, 2, date(2026, 5, 1), False);
    b = g.put(g.find_plant("onion"), bed, 1, date(2026, 5, 2), False);
    assert (a.id, b.id) == (1, 2);
    gone = g.take_out(1);
    assert gone.count == 2;
    assert [p.id for p in g.plantings()] == [2];
    assert g.used(bed) == 1;
    c = g.put(g.find_plant("lettuce"), bed, 1, date(2026, 5, 3), False);
    assert c.id == 3;
}

test "removing a bed removes its plantings" {
    g = starter_garden();
    one = g.add_bed("bed 1", 10);
    two = g.add_bed("bed 2", 10);
    g.put(g.find_plant("carrot"), one, 2, date(2026, 5, 1), False);
    g.put(g.find_plant("onion"), two, 1, date(2026, 5, 1), False);
    gone = g.remove_bed("bed 1");
    assert len(gone) == 1;
    assert [b.name for b in g.beds()] == ["bed 2"];
    assert [p.kind().name for p in g.plantings()] == ["onion"];
}

test "the garden is saved and loaded whole" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "plotkeeper.json");
    g = starter_garden();
    g.add_plant("kale", 3, 55);
    g.add_pair("kale", "dill", Relation.HELPS);
    bed = g.add_bed("bed 1", 6);
    p = g.put(g.find_plant("kale"), bed, 2, date(2026, 5, 1), False);
    g.water(p, date(2026, 5, 4));
    g.take_out(g.put(g.find_plant("dill"), bed, 1, date(2026, 5, 1), False).id);
    g.save(path);
    back = load_garden(path);
    assert back.to_json() == g.to_json();
    kept = back.find_planting(1);
    assert kept.kind().name == "kale" and kept.bed().name == "bed 1";
    assert kept.watered == date(2026, 5, 4);
    assert back.relation(back.find_plant("dill"), back.find_plant("kale")) == Relation.HELPS;
    assert back.put(back.find_plant("kale"), back.find_bed("bed 1"), 1, date(2026, 5, 5), False).id
        == 3;
}

test "no file is a fresh starter garden, and a broken file is refused" {
    folder = os.environ["NEOJAC_TEST_DIR"];
    fresh = load_garden(os.path.join(folder, "missing.json"));
    assert len(fresh.pairs()) >= 10;
    broken = os.path.join(folder, "broken.json");
    with open(broken, "w") as f {
        f.write("{not json");
    }
    try {
        load_garden(broken);
        assert False, "loaded a broken file";
    } except Refused {}
}

test "a date is read as YYYY-MM-DD" {
    assert parse_day("2026-03-09") == date(2026, 3, 9);
    try {
        parse_day("9 March");
        assert False, "read a bad date";
    } except Refused {}
}
