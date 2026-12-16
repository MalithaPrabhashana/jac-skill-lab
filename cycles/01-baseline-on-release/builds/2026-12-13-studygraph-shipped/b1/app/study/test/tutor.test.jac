test "grouped citations are spread and unknown ones dropped" {
    (text, used) = tidy_citations(" Light is absorbed [1, 2]. Water splits [9]. ", 2);
    assert text == "Light is absorbed [1][2]. Water splits .";
    assert used == [1, 2];
}
