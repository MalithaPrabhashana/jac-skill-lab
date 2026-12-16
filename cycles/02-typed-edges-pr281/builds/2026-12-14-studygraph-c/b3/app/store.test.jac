test "concept keys merge plurals, case and articles" {
    assert concept_key("Ribosomes") == concept_key("ribosome");
    assert concept_key("The Nucleus") == concept_key("nucleus");
    assert concept_key("Mitochondria") == "mitochondria";
    assert concept_key("Golgi-Apparatus") == concept_key("golgi apparatus");
    assert concept_key("Glass") == "glass";
}

test "mastery bands" {
    assert band(0.1) == "weak";
    assert band(0.5) == "learning";
    assert band(0.8) == "strong";
}
