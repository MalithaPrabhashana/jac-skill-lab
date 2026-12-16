def double(n: int) -> int {
    return n * 2;
}

test "doubling" {
    assert double(2) == 4;
    assert double(-1) == -2, "negatives double too";
}
