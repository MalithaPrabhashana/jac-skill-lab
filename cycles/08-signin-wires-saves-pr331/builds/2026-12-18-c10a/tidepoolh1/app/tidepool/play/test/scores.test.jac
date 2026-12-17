test "a score earns a place while the board has room" {
    board = HighScores();
    assert board.qualifies(10);
    assert not board.qualifies(0);
}

test "a full board takes only a score that beats its fifth" {
    board = HighScores();
    for i in range(BOARD_SIZE) {
        board.add("AAA", 100 + i, "2026-12-18");
    }
    assert not board.qualifies(100);
    assert board.qualifies(101);
}

test "the board keeps the best five, highest first" {
    board = HighScores();
    for points in [30, 90, 10, 70, 50, 120] {
        board.add("ZZZ", points, "2026-12-18");
    }
    assert len(board.entries) == BOARD_SIZE;
    assert board.entries[0].points == 120;
    assert board.entries[-1].points == 30;
    assert board.dirty;
}

test "the board is written and read back the same" {
    board = HighScores();
    board.add("ADA", 120, "2026-12-17");
    board.add("BOB", 80, "2026-12-16");
    back = decode(board.encode());
    assert len(back.entries) == 2;
    assert back.entries[0].name == "ADA" and back.entries[0].points == 120;
    assert back.entries[1].day == "2026-12-16";
}

test "lines that are not scores are left out" {
    back = decode("ADA 120 2026-12-17\njunk here\nBOB x 2026-12-16\nCAT 5 2026-12-15");
    assert len(back.entries) == 2;
    assert back.entries[1].name == "CAT";
}
