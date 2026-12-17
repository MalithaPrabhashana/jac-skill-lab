test "the table keeps the best five, highest first" {
    table: list[Score] = [];
    for points in [30, 90, 10, 70, 50, 20, 80] {
        table = insert(table, Score(name="AAA", points=points, when="2026-12-18"));
    }
    assert len(table) == TABLE_SIZE;
    assert [s.points for s in table] == [90, 80, 70, 50, 30];
}

test "a score qualifies when it beats the table's last place, or the table has room" {
    full: list[Score] = [];
    for points in [100, 90, 80, 70, 60] {
        full.append(Score(name="BBB", points=points, when="2026-12-18"));
    }
    assert not qualifies(full, 60);
    assert qualifies(full, 61);
    assert qualifies([], 5);
    assert not qualifies([], 0);
}

test "a table survives being written as text and read back" {
    table: list[Score] = [
        Score(name="ANN", points=120, when="2026-12-18"),
        Score(name="BO", points=40, when="2026-12-17"),
    ];
    back = decode(encode(table));
    assert len(back) == 2;
    assert back[0].name == "ANN" and back[0].points == 120 and back[0].when == "2026-12-18";
    assert back[1].name == "BO";
}

test "a damaged line of the text is skipped" {
    table = decode("ZED|33|2026-01-02\nnot a score\nAMY|x|2026-01-03\nCAL|9|2026-01-04");
    assert len(table) == 2;
    assert table[0].name == "ZED";
    assert table[1].name == "CAL";
}
