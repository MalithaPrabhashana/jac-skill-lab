test "bold text and citations stand apart from the rest" {
    assert spans("The **Calvin cycle** fixes CO2 [1][12].") == [
        "The ",
        "**Calvin cycle**",
        " fixes CO2 ",
        "[1]",
        "[12]",
        ".",
    ];
    assert spans("") == [];
}

test "unfinished marks are plain text" {
    assert spans("a **b and [x] [ 2 * 3") == ["a **b and [x] [ 2 * 3"];
    assert spans("****") == ["****"];
}
