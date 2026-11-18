import from counters.tally { add_words, count_of, total, distinct, top, reset }

test "basic tally" {
    reset();
    n = add_words("Hello, hello! World. world world");
    assert n == 5;
    assert count_of("hello") == 2;
    assert count_of("World") == 3;
    assert total() == 5;
    assert distinct() == 2;
    assert top(1) == ["world"];
}

test "punctuation only words are skipped" {
    reset();
    n = add_words("... !!! a");
    assert n == 1;
    assert total() == 1;
}

test "top tie breaks alphabetically" {
    reset();
    add_words("b a c b a c");
    assert top(3) == ["a", "b", "c"];
    assert top(10) == ["a", "b", "c"];
}
