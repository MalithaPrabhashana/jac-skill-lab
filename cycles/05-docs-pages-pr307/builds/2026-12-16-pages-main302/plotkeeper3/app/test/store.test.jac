import os;

def fresh_file(name: str) -> str {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    os.makedirs(folder, exist_ok=True);
    path = os.path.join(folder, "plotkeeper.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    return path;
}

test "no file yet means the built-in garden" {
    load(fresh_file("store-empty"));
    assert len(plants()) >= 10 and beds() == [];
}

test "what is saved loads back the same" {
    path = fresh_file("store-round");
    seed();
    add_bed("bed 1", 6);
    add_plant("kale", 3, 55);
    add_pair("kale", "harms", "tomato");
    put("tomato", "bed 1", 2, "2026-05-01", False);
    record_watering("bed 1", "", "2026-05-03");
    save(path);
    before = sorted([(p.name, len(helps(p)), len([p ->:Harms:->])) for p in plants()]);
    clear();
    assert plants() == [];
    load(path);
    after = sorted([(p.name, len(helps(p)), len([p ->:Harms:->])) for p in plants()]);
    assert after == before;
    rows = plantings_in(find_bed("bed 1"));
    assert [(kind_of(r).name, r.count, r.planted, r.watered) for r in rows] == [
        ("tomato", 2, "2026-05-01", "2026-05-03"),
    ];
    assert find_plant("kale").water_every == 3;
}
