import from store { Brief, Tone, Entry }

test "brief has fields" {
    b: Brief = Brief(
        title="Summary",
        bullets=["Point A", "Point B"],
        tone=Tone.POSITIVE
    );
    assert b.title == "Summary";
    assert len(b.bullets) == 2;
    assert b.tone == Tone.POSITIVE;
}

test "entry stores data" {
    e: Entry = Entry(
        title="Test",
        bullets=["B1", "B2"],
        tone="positive",
        created_at=0
    );
    assert e.title == "Test";
    assert e.tone == "positive";
    assert len(e.bullets) == 2;
}
