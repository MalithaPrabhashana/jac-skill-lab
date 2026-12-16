test "a good answer raises mastery and pushes the review out" {
    k = Concept(id="k", name="Osmosis", key="osmosis", definition="water diffusion");
    schedule(k, 1.0);
    assert k.mastery == 0.5;
    assert k.interval == 1.0;
    schedule(k, 1.0);
    assert k.mastery == 0.75;
    assert k.interval == 2.5;
    assert k.next_review > now() + 2.0 * DAY;
}

test "a wrong answer makes the concept due again" {
    k = Concept(
        id="k",
        name="Osmosis",
        key="osmosis",
        definition="water diffusion",
        mastery=0.8,
        interval=6.0,
    );
    schedule(k, 0.2);
    assert k.mastery == 0.5;
    assert k.interval == 0.0;
    assert k.next_review <= now() + 1.0;
}
