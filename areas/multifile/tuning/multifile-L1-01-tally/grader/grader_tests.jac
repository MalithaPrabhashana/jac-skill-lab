import from counters.tally { add_words, count_of, total, distinct, top, reset, SAMPLE }
import counters.tally;

test "add_words returns the number of words added" {
    reset();
    assert add_words("one two  three") == 3;
    assert total() == 3;
}

test "punctuation and case are normalised" {
    reset();
    add_words("Hello, hello! HELLO? world.");
    assert count_of("hello") == 3;
    assert count_of("HeLLo") == 3;
    assert count_of("world") == 1;
}

test "words that are only punctuation are skipped" {
    reset();
    assert add_words("a ... ! b") == 2;
    assert distinct() == 2;
}

test "unknown word counts zero" {
    reset();
    add_words("x y");
    assert count_of("z") == 0;
}

test "totals accumulate across calls" {
    reset();
    add_words("a b");
    add_words("a c");
    assert total() == 4;
    assert distinct() == 3;
}

test "top orders by count then alphabetically" {
    reset();
    add_words("pear apple pear fig apple kiwi pear");
    assert top(3) == ["pear", "apple", "fig"];
}

test "top with n larger than known words" {
    reset();
    add_words("b a");
    assert top(5) == ["a", "b"];
}

test "reset forgets everything" {
    reset();
    add_words("a b c");
    reset();
    assert total() == 0;
    assert distinct() == 0;
    assert top(3) == [];
}

test "state is shared by every importer" {
    reset();
    add_words("shared state");
    assert counters.tally.total() == 2;
    assert counters.tally.count_of("state") == 1;
}

test "SAMPLE spans several lines" {
    assert SAMPLE.count("\n") >= 2;
}
