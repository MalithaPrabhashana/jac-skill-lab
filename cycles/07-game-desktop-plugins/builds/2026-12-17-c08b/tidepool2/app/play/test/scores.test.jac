import os;

def board_of(points: list[int]) -> HighScores {
    b = HighScores();
    for p in points {
        b.add(ScoreEntry(name="AAA", score=p, day="2026-01-01"));
    }
    return b;
}

test "an empty board takes any score above zero" {
    b = HighScores();
    assert b.qualifies(1);
    assert not b.qualifies(0);
}

test "scores are kept best first, five at most" {
    b = board_of([30, 10, 50, 20, 40, 5, 60]);
    assert [e.score for e in b.entries] == [60, 50, 40, 30, 20];
}

test "a full board takes only a score above its lowest" {
    b = board_of([50, 40, 30, 20, 10]);
    assert not b.qualifies(10);
    assert b.qualifies(11);
    assert b.add(ScoreEntry(name="BBB", score=5, day="2026-01-01")) == -1;
    assert len(b.entries) == KEEP;
}

test "add says the row a new score took, below equal scores" {
    b = board_of([50, 30]);
    assert b.add(ScoreEntry(name="NEW", score=40, day="2026-01-02")) == 1;
    assert b.add(ScoreEntry(name="TIE", score=50, day="2026-01-02")) == 1;
    assert [e.name for e in b.entries] == ["AAA", "TIE", "NEW", "AAA"];
}

test "the board is saved and read back with names and dates" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "scores.json");
    b = load_scores(path);
    assert b.entries == [];
    b.add(ScoreEntry(name="EEL", score=120, day="2026-12-17"));
    b.add(ScoreEntry(name="COD", score=300, day="2026-12-18"));
    assert b.save();
    again = load_scores(path);
    assert [(e.name, e.score, e.day) for e in again.entries] == [
        ("COD", 300, "2026-12-18"),
        ("EEL", 120, "2026-12-17"),
    ];
}

test "a board with no path is not saved" {
    assert not board_of([10]).save();
}

test "a damaged file reads as an empty board" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "bad.json");
    with open(path, "w") as out {
        out.write("{not json");
    }
    assert load_scores(path).entries == [];
}

test "rows that are not scores are left out when read" {
    text = '[{"name": "abc", "score": 9, "date": "d"}, {"name": "TOOLONG", "score": 8}, {"name": '
        '"XY", "score": 7}, {"name": "ZZZ", "score": -1}, 3]';
    rows = scores_from_text(text);
    assert [(e.name, e.score) for e in rows] == [("ABC", 9), ("TOO", 8)];
}

test "a name keeps three capital letters and nothing else" {
    assert clean_name("ab") == "AB";
    assert clean_name("a1b-c d") == "ABC";
    assert clean_name("fishy") == "FIS";
}

test "today is a date, moved by the offset the page gives" {
    text = today();
    assert len(text) == 10 and text[4] == "-" and text[7] == "-";
    os.environ["TIDEPOOL_UTC_OFFSET"] = "1440";
    ahead = today();
    os.environ["TIDEPOOL_UTC_OFFSET"] = "-1440";
    behind = today();
    assert behind < ahead;
}
