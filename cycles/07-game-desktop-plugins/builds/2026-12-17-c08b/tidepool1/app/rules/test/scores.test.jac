def board_of(scores: list[int]) -> Board {
    board = Board();
    for (i, s) in enumerate(scores) {
        board.add(Entry(name="ABC", score=s, day=f"2026-01-0{i + 1}"));
    }
    return board;
}

test "the board keeps the best five, highest first" {
    board = board_of([30, 90, 10, 70, 50, 20, 80]);
    assert [e.score for e in board.entries] == [90, 80, 70, 50, 30];
}

test "add says where the new score went, or -1 when it did not make it" {
    board = board_of([50, 40, 30, 20, 10]);
    assert board.add(Entry(name="NEW", score=45, day="2026-02-01")) == 1;
    assert board.entries[1].name == "NEW";
    assert len(board.entries) == 5;
    assert board.add(Entry(name="LOW", score=5, day="2026-02-01")) == -1;
    assert board.add(Entry(name="TIE", score=20, day="2026-02-01")) == -1;
}

test "a tie goes below the score already there" {
    board = board_of([50, 30]);
    assert board.add(Entry(name="TIE", score=30, day="2026-02-01")) == 2;
}

test "a score qualifies when the board has room or it beats the lowest" {
    assert not Board().qualifies(0);
    assert Board().qualifies(1);
    full = board_of([50, 40, 30, 20, 10]);
    assert not full.qualifies(10);
    assert full.qualifies(11);
}

test "the board is written as text and read back the same" {
    board = board_of([300, 200]);
    text = board.encode();
    assert text == "ABC|300|2026-01-01\nABC|200|2026-01-02\n";
    assert decode_board(text) == board;
}

test "lines that are not scores are skipped" {
    board = decode_board(
        "ABC|10|2026-01-01\nnonsense\nTOOLONG|5|x\nAB|5|x\nXYZ|many|x\nxyz|7|2026-03-03\n"
    );
    assert [e.name for e in board.entries] == ["ABC", "XYZ"];
    assert board.entries[1].score == 7;
}

test "the scores are kept in a file between runs" {
    path = join(os.environ["NEOJAC_TEST_DIR"], "scores.txt");
    assert load_board(path).entries == [];
    save_board(board_of([120, 60, 240]), path);
    again = load_board(path);
    assert [e.score for e in again.entries] == [240, 120, 60];
    assert again.entries[0].day == "2026-01-03";
}

test "no path means nothing is read or written" {
    save_board(board_of([10]), "");
    assert load_board("").entries == [];
}

test "the scores file can be named in the environment" {
    os.environ["TIDEPOOL_SCORES"] = "/somewhere/scores.txt";
    assert scores_path() == "/somewhere/scores.txt";
}

test "today is a date, moved by an offset the page gives" {
    os.environ["TIDEPOOL_UTC_OFFSET"] = "0";
    utc = today();
    assert len(utc) == 10 and utc[4] == "-" and utc[7] == "-";
    os.environ["TIDEPOOL_UTC_OFFSET"] = "1440";
    later = today();
    assert later > utc;
}
