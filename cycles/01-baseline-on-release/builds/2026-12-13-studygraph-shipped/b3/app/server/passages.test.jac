test "one idea written two ways shares a key" {
    assert keys("The Light Reactions") & keys("light reaction");
    assert keys("Adenosine triphosphate (ATP)") & keys("ATP");
    assert keys("Calvin-cycle") & keys("Calvin cycle");
}

test "different ideas share no key" {
    assert not (keys("Derivative (calculus)") & keys("Integral (calculus)"));
    assert not (keys("C") & keys("C++"));
    assert not (keys("Mitosis") & keys("Meiosis"));
    assert keys("Vitamin A") == {"vitamin a"};
}

test "pieces keep every word and stay within their size" {
    text = "One two three. " * 40 + "\n\n" + "Four five.\n\nSix.";
    made = pieces(text, 100);
    assert max([len(p) for p in made]) <= 100;
    assert " ".join(made).split() == text.split();
    assert pieces("   ", 100) == [];
}

test "the passage about the question is chosen first" {
    given = [
        Passage(note=1, text="Mitochondria make ATP by respiration."),
        Passage(note=2, text="Chlorophyll absorbs red and blue light."),
        Passage(note=2, text="Ribosomes build proteins."),
    ];
    assert [p.text for p in best(given, "What does chlorophyll absorb?", 45)] == [given[1].text];
    assert len(best(given, "anything", 4000)) == 3;
}
