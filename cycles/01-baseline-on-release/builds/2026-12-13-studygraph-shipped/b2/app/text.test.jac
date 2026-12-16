test "names that mean the same match" {
    assert same_name("Cell Membranes", "the cell membrane");
    assert same_name("ATP (adenosine triphosphate)", "Adenosine Triphosphate");
    assert same_name("Krebs cycle", "Krebs Cycle");
    assert not same_name("Transport (active)", "Transport (passive)");
    assert not same_name("Mitosis", "Meiosis");
    assert not same_name("C", "C++");
}

test "pieces keep every word and stay under the size" {
    text = "\n".join([f"line {i} " + "word " * 20 for i in range(60)]) + "\n" + "x" * 2500;
    made = pieces(text, 1000);
    assert all([len(p) <= 1000 for p in made]);
    assert "".join("".join(made).split()) == "".join(text.split());
    assert pieces("  \n ", 100) == [];
}

test "the passage that answers comes first" {
    passages = [
        "Glycolysis splits glucose in the cytoplasm.",
        "Osmosis is the diffusion of water across a membrane.",
        "The bell rings at noon.",
    ];
    assert rank("what is osmosis?", passages)[0] == 1;
    assert rank("where does glycolysis happen", passages) == [0];
    assert rank("who was Napoleon", passages) == [];
}

test "citations are read once each, in order" {
    assert cited("Water moves [2]. So it swells [1, 2][3].") == [2, 1, 3];
    assert cited("An array a[i] and [note]") == [];
}
