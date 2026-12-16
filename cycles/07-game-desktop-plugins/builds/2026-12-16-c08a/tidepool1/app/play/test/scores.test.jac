test "the table keeps the best five, highest first" {
    t = Scores();
    for (i, s) in enumerate([50, 300, 10, 200, 120, 90]) {
        t.add(f"P{chr(65 + i)}", s, "2026-12-16");
    }
    assert [e.score for e in t.entries] == [300, 200, 120, 90, 50];
    assert not t.qualifies(40);
    assert not t.qualifies(50);
    assert t.qualifies(51);
    assert t.add("LOW", 20, "2026-12-16") == -1;
    assert t.add("TOP", 999, "2026-12-16") == 0;
    assert len(t.entries) == 5 and t.entries[-1].score == 90;
}

test "a zero score never qualifies" {
    assert not Scores().qualifies(0);
    assert Scores().qualifies(1);
}

test "a tie ranks below the score already there" {
    t = Scores();
    t.add("OLD", 100, "2026-01-01");
    assert t.add("NEW", 100, "2026-12-16") == 1;
}

test "names are three capital letters" {
    assert clean_name("bob") == "BOB";
    assert clean_name("a-1") == "A__";
    assert clean_name("lengthy") == "LEN";
}

test "the table survives the file it is saved in" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "deep", "scores.txt");
    t = Scores();
    t.add("ANN", 500, "2026-12-01");
    t.add("BOB", 700, "2026-12-02");
    assert t.save(path);
    back = Scores.load(path);
    assert back.entries == t.entries;
}

test "a missing or broken file gives what it can" {
    assert Scores.load("/no/such/dir/scores.txt").entries == [];
    t = Scores.from_text("ANN|12|2026-01-01\ngarbage\nBOB|x|2026\nCAT|30|2026-02-02\n");
    assert [e.name for e in t.entries] == ["CAT", "ANN"];
}
