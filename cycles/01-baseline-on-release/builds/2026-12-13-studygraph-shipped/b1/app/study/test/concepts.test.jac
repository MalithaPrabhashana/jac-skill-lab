test "names of one idea share a key" {
    assert concept_key("Calvin Cycles") == concept_key("calvin cycle");
    assert concept_key("Adenosine triphosphate (ATP)") == concept_key("adenosine triphosphate");
    assert concept_key("Light-dependent reactions") == concept_key("light dependent reaction");
    assert concept_key("Photolysis") == "photolysis";
    assert concept_key("Photosystem I") != concept_key("Photosystem II");
    assert concept_key("  ") == "";
}
