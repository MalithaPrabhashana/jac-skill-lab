import os;
import shutil;

test "help is shown for the program and for each command" {
    assert run(["--help"]) == 0;
    for command in [
        "beds",
        "show",
        "add-bed",
        "remove-bed",
        "plants",
        "add-plant",
        "pairs",
        "add-pair",
        "plant",
        "unplant",
        "watered",
        "water",
        "harvest",
        "fits",
        "affected",
        "chat",
    ] {
        assert run([command, "--help"]) == 0, command;
    }
}

test "a wrong command line exits 2" {
    assert run([]) == 2;
    assert run(["dig"]) == 2;
    assert run(["add-bed", "bed 1"]) == 2;
    assert run(["add-bed", "bed 1", "lots"]) == 2;
    assert run(["plant", "bed 1", "tomato", "0"]) == 2;
    assert run(["add-pair", "basil", "loves", "tomato"]) == 2;
    assert run(["water", "--today", "someday"]) == 2;
}

test "the commands change the garden, which is kept in the current folder" {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "keep");
    shutil.rmtree(folder, ignore_errors=True);
    os.makedirs(folder);
    os.chdir(folder);
    assert run(["beds"]) == 0;
    assert not os.path.exists(GARDEN_FILE);
    assert run(["add-bed", "bed 1", "6"]) == 0;
    assert run(["add-bed", "bed 2", "4"]) == 0;
    assert run(["plant", "bed 2", "tomatoes", "3", "--today", "2026-06-01"]) == 0;
    assert run(["add-plant", "kale", "--water", "3", "--harvest", "55"]) == 0;
    assert run(["add-pair", "kale", "helps", "tomato"]) == 0;
    assert run(["watered", "bed 2", "--today", "2026-06-02"]) == 0;
    assert os.path.exists(os.path.join(folder, GARDEN_FILE));
    load_garden(GARDEN_FILE);
    bed = find_bed("bed 2");
    assert used(bed) == 3;
    assert len(all_beds()) == 2;
    assert find_plant("kale").water_every == 3;
    assert run(["unplant", "bed 2", "tomato", "1"]) == 0;
    assert run(["remove-bed", "bed 1"]) == 0;
    load_garden(GARDEN_FILE);
    assert used(find_bed("bed 2")) == 2;
    assert [b.name for b in all_beds()] == ["bed 2"];
    assert run(["water", "--today", "2026-06-05"]) == 0;
    assert run(["harvest", "--today", "2026-09-05"]) == 0;
    assert run(["fits", "bed 2"]) == 0;
    assert run(["affected", "tomato"]) == 0;
    assert run(["pairs", "kale"]) == 0;
}

test "a wrong name exits 1, and nothing changes" {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "names");
    shutil.rmtree(folder, ignore_errors=True);
    os.makedirs(folder);
    os.chdir(folder);
    assert run(["add-bed", "bed 1", "6"]) == 0;
    assert run(["show", "bed 7"]) == 1;
    assert run(["plant", "bed 7", "tomato"]) == 1;
    assert run(["plant", "bed 1", "triffid"]) == 1;
    assert run(["add-bed", "bed 1", "2"]) == 1;
    assert run(["unplant", "bed 1", "tomato"]) == 1;
    assert run(["fits", "bed 9"]) == 1;
    assert run(["affected", "triffid"]) == 1;
    load_garden(GARDEN_FILE);
    assert used(find_bed("bed 1")) == 0;
}

test "planting next to a plant that harms it needs --yes" {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "harm");
    shutil.rmtree(folder, ignore_errors=True);
    os.makedirs(folder);
    os.chdir(folder);
    assert run(["add-bed", "bed 1", "3"]) == 0;
    assert run(["plant", "bed 1", "tomato"]) == 0;
    assert run(["plant", "bed 1", "fennel"]) == 3;
    load_garden(GARDEN_FILE);
    assert used(find_bed("bed 1")) == 1;
    assert run(["plant", "bed 1", "fennel", "--yes"]) == 0;
    assert run(["plant", "bed 1", "basil", "2"]) == 3;
    load_garden(GARDEN_FILE);
    assert used(find_bed("bed 1")) == 2;
}

test "chat without a key says so and exits 3" {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "nokey");
    shutil.rmtree(folder, ignore_errors=True);
    os.makedirs(folder);
    os.chdir(folder);
    os.environ.pop("OPENAI_API_KEY", None);
    os.environ.pop("JAC_LLM_KEY", None);
    assert run(["chat"]) == 3;
}
