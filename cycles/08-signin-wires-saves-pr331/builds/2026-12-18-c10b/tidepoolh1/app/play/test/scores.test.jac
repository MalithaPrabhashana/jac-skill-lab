test "scores are read from their lines, highest first" {
    best = parse_scores("ANA|120|2026-12-17\nBOB|80|2026-12-16");
    assert len(best) == 2;
    assert best[0].name == "ANA";
    assert best[0].score == 120;
    assert best[1].date == "2026-12-16";
}

test "a line that is not a score is skipped" {
    best = parse_scores("junk\nX|abc|2026-01-01\nCAT|5|2026-01-01");
    assert len(best) == 1;
    assert best[0].name == "CAT";
}

test "only the best five are kept" {
    text = "A|10|d\nB|70|d\nC|30|d\nD|90|d\nE|50|d\nF|20|d\nG|60|d";
    best = parse_scores(text);
    assert len(best) == 5;
    assert best[0].score == 90;
    assert best[4].score == 30;
}

test "scores written as text read back the same" {
    best = parse_scores("ANA|120|2026-12-17\nBOB|80|2026-12-16");
    again = parse_scores(format_scores(best));
    assert len(again) == 2;
    assert again[1].name == "BOB";
    assert again[1].score == 80;
    assert again[0].date == "2026-12-17";
}

test "a score makes the table only when it beats the lowest" {
    assert not makes_table([], 0);
    assert makes_table([], 1);
    full = parse_scores("A|100|d\nB|90|d\nC|80|d\nD|70|d\nE|60|d");
    assert not makes_table(full, 60);
    assert makes_table(full, 61);
}

test "a new score is placed among the others, and ties keep the older one first" {
    best = parse_scores("A|100|d\nB|50|d");
    best = add_score(best, Score(name="NEW", score=75, date="d"));
    assert best[0].name == "A";
    assert best[1].name == "NEW";
    assert best[2].name == "B";
    best = add_score(best, Score(name="TIE", score=75, date="d"));
    assert best[2].name == "TIE";
}
