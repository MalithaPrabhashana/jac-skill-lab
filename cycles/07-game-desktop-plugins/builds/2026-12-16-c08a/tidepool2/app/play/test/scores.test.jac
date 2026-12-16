test "an empty table takes any score above zero" {
    table = Scores();
    assert table.qualifies(10);
    assert not table.qualifies(0);
}

test "the table keeps the best five, highest first" {
    table = Scores();
    for (name, points) in [("AAA", 50), ("BBB", 90), ("CCC", 10), ("DDD", 70), ("EEE", 30)] {
        table.add(Entry(name=name, score=points, day="2026-12-01"));
    }
    assert [e.score for e in table.entries] == [90, 70, 50, 30, 10];
    assert not table.qualifies(10), "a tie with the lowest does not get in";
    assert table.qualifies(11);
    rank = table.add(Entry(name="NEW", score=60, day="2026-12-16"));
    assert rank == 2;
    assert [e.name for e in table.entries] == ["BBB", "DDD", "NEW", "AAA", "EEE"];
    assert table.add(Entry(name="LOW", score=5, day="2026-12-16")) == -1;
    assert len(table.entries) == TABLE_SIZE;
}

test "a score equal to one in the table goes below it" {
    table = Scores();
    table.add(Entry(name="OLD", score=40, day="2026-12-01"));
    assert table.add(Entry(name="NEW", score=40, day="2026-12-16")) == 1;
    assert table.entries[0].name == "OLD";
}

test "the table survives a trip through text" {
    table = Scores();
    table.add(Entry(name="SEA", score=1200, day="2026-12-16"));
    table.add(Entry(name="EEL", score=300, day="2026-11-02"));
    back = scores_from_text(table.to_text());
    assert back == table;
}

test "text that is not a table reads as an empty one" {
    for text in [
        "",
        "not json",
        "{}",
        "[1, 2]",
        "[{\"name\": \"A\"}]",
        "[{\"name\": 1, \"score\": 2, \"day\": \"x\"}]",
    ] {
        assert len(scores_from_text(text).entries) == 0, text;
    }
}

test "a table read from text is sorted and trimmed" {
    rows = [{"name": f"p{i}", "score": i * 10, "day": "2026-12-16"} for i in range(1, 8)];
    table = scores_from_text(json.dumps(rows));
    assert [e.score for e in table.entries] == [70, 60, 50, 40, 30];
    assert table.entries[0].name == "P7";
}

test "the table is kept in a file between runs" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "scores.json");
    assert len(load_scores(path).entries) == 0, "no file yet";
    table = Scores();
    table.add(Entry(name="FIN", score=880, day="2026-12-16"));
    assert save_scores(table, path);
    again = load_scores(path);
    assert again == table;
    assert again.entries[0].day == "2026-12-16";
}

test "a file that cannot be written says so" {
    assert not save_scores(
        Scores(), os.path.join(os.environ["NEOJAC_TEST_DIR"], "no", "such", "dir.json")
    );
}

test "the scores file is in the home directory" {
    path = scores_path();
    if os.environ.get("HOME", "") != "" {
        assert path == os.path.join(os.environ["HOME"], ".tidepool-scores.json");
    } else {
        assert path == SCORES_FILE;
    }
}
