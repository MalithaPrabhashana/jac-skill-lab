test "the passage with the rarer words comes first" {
    library = NoteSearch(
        passages=[
            Passage(note_number=1, note_title="A", text="Plants use light. Cells use light."),
            Passage(note_number=2, note_title="B", text="RuBisCO fixes carbon in plants."),
            Passage(note_number=3, note_title="C", text="Glycolysis happens in the cytosol."),
        ],
    );
    assert [p.note_number for p in library.ranked("How does RuBisCO work in plants?", 5)] == [2, 1];
    assert library.ranked("the what", 5) == [];
}
