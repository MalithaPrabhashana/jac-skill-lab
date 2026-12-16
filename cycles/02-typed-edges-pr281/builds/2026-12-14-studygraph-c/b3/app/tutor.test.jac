test "question terms drop stop words and plurals" {
    assert terms_of("What are the ribosomes for?") == ["ribosome"];
    assert score_text("Ribosomes build proteins.", terms_of("ribosomes")) > 0.0;
    assert score_text("Unrelated text.", terms_of("ribosomes")) == 0.0;
}
