test "the pool keeps things inside its edges" {
    assert keep(-5.0, 0.0, WIDTH) == 0.0;
    assert keep(WIDTH + 5.0, 0.0, WIDTH) == WIDTH;
    assert keep(12.0, 0.0, WIDTH) == 12.0;
}
