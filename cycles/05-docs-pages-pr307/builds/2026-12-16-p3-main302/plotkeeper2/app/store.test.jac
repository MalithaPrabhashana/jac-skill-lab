test "a garden written to its file is read back the same" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "roundtrip.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    load_garden(path);
    add_bed("bed 1", 6);
    plant_in("bed 1", "tomato", 2, "2026-05-01");
    plant_in("bed 1", "basil", 1, "2026-05-02");
    mark_watered("bed 1", "tomato", "2026-05-03");
    add_plant("kale", 3, 55);
    add_pair("kale", "helps", "tomato");
    before = garden_to_dict();
    save_garden(path);
    clear_garden();
    assert all_beds() == [];
    load_garden(path);
    assert garden_to_dict() == before;
    assert helps(find_plant("kale"), find_plant("tomato"));
    assert used(find_bed("bed 1")) == 3;
}

test "no file yet is a new garden with the built-in plants" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "absent.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    load_garden(path);
    assert all_beds() == [];
    assert len(all_plants()) >= 10;
    assert not os.path.exists(path);
}

test "the file is plotkeeper.json in the current folder unless PLOTKEEPER_FILE names one" {
    os.environ["PLOTKEEPER_FILE"] = "";
    assert garden_file() == os.path.join(os.getcwd(), "plotkeeper.json");
    os.environ["PLOTKEEPER_FILE"] = "/elsewhere/g.json";
    assert garden_file() == "/elsewhere/g.json";
}
