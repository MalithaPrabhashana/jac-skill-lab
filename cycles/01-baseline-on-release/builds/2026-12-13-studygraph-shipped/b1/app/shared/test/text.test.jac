test "text is split between paragraphs and nothing is lost" {
    text = "\n\n".join([f"{n} " + "word " * 30 for n in range(20)]);
    parts = split_text(text, 500);
    assert all([0 < len(p) <= 500 for p in parts]);
    assert " ".join(" ".join(parts).split()) == " ".join(text.split());
}

test "a paragraph longer than a part is cut" {
    assert [len(p) for p in split_text("x" * 1200, 500)] == [500, 500, 200];
    assert split_text("  \n\n ", 500) == [];
}
