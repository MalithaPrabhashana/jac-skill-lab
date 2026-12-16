test "only the notes an answer cites are its sources" {
    all = [Cite(number=n, note_id=str(n), title=f"Note {n}") for n in [1, 2, 3]];
    assert [c.number for c in cites_in("Water moves [1]. So do ions [3][9].", all)] == [1, 3];
    assert cites_in("The notes don't cover that.", all) == [];
    assert single_cites("Both do [1, 3], as before [2].") == "Both do [1][3], as before [2].";
}
