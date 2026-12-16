test "concept names that differ only in case, articles or plurals share a key" {
    assert concept_key("The Calvin Cycle") == concept_key("calvin cycle");
    assert concept_key("Mitochondria") == "mitochondria";
    assert concept_key("Ribosomes") == concept_key("ribosome");
    assert concept_key("Light-dependent reactions") == concept_key("light dependent reaction");
    assert concept_key("Photosynthesis") == "photosynthesis";
    assert concept_key("Analysis") == "analysis";
    assert concept_key("Enzyme Kinetics?") == concept_key("enzyme kinetic");
}

test "a first good answer sets mastery and schedules a review tomorrow" {
    k = Concept(name="ATP", key="atp", definition="energy currency");
    review(k, 1.0);
    assert k.reviews == 1;
    assert k.mastery == 1.0;
    assert k.streak == 1;
    assert k.due == days_from_today(1);
    assert not is_due(k);
}

test "good answers in a row space reviews further apart" {
    k = Concept(name="ATP", key="atp", definition="energy currency");
    review(k, 0.9);
    review(k, 0.9);
    assert k.due == days_from_today(3);
    review(k, 0.9);
    assert k.interval >= 4.0;
    assert k.due > days_from_today(3);
}

test "a poor answer resets the streak, lowers mastery and brings the review back to tomorrow" {
    k = Concept(name="ATP", key="atp", definition="energy currency");
    review(k, 1.0);
    review(k, 1.0);
    review(k, 0.2);
    assert k.streak == 0;
    assert k.mastery < 1.0;
    assert k.mastery > 0.2;
    assert k.due == days_from_today(1);
}

test "a concept never reviewed is due" {
    assert is_due(Concept(name="x", key="x", definition=""));
}
