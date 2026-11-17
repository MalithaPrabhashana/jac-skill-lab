import from counters.tally { add_words, count_of, total, distinct, top, reset }

test "basic tally" {
    reset();
    n = add_words("Hello, world! Hello  world.");
    assert n == 4;
    assert count_of("hello") == 2;
    assert count_of("WORLD") == 2;
    assert total() == 4;
    assert distinct() == 2;
    assert top(1) == ["hello"];
    reset();
    assert total() == 0;
    assert distinct() == 0;
}
