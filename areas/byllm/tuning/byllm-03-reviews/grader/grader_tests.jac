import main;
import from jaclang.byllm.lib { MockLLM, MockError }
import from main { Review, Sentiment, analyse, safe_analyse, complaints }

def mock(outs: list[any]) -> MockLLM {
    m = MockLLM(outputs=outs);
    main.llm = m;
    return m;
}

test "analyse returns the model's review" {
    mock([Review(sentiment=Sentiment.NEGATIVE, stars=2, complaint="battery")]);
    r = analyse("x");
    assert r.sentiment == Sentiment.NEGATIVE and r.stars == 2 and r.complaint == "battery";
}

test "no complaint is None" {
    mock([Review(sentiment=Sentiment.POSITIVE, stars=5, complaint=None)]);
    assert analyse("love it").complaint is None;
}

test "unconvertible answer falls back to neutral" {
    mock(["this is not a review"] * 10);
    r = safe_analyse("x");
    assert r.sentiment == Sentiment.NEUTRAL and r.stars == 3 and r.complaint is None;
}

test "other errors are not swallowed" {
    mock([]);
    failed = False;
    try {
        safe_analyse("x");
    } except Exception as e {
        failed = True;
    }
    assert failed;
}

test "complaints skips reviews without one" {
    mock([
        Review(sentiment=Sentiment.NEGATIVE, stars=1, complaint="screen"),
        Review(sentiment=Sentiment.POSITIVE, stars=5, complaint=None),
        Review(sentiment=Sentiment.NEGATIVE, stars=2, complaint="price")
    ]);
    assert complaints(["a", "b", "c"]) == ["screen", "price"];
}
