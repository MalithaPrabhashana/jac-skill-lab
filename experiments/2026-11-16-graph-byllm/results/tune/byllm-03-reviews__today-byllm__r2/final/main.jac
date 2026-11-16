import from jaclang.byllm.lib { MockLLM, OutputConversionError }

enum Sentiment {
    POSITIVE,
    NEUTRAL,
    NEGATIVE
}

obj Review {
    has sentiment: Sentiment;
    has stars: int;
    has complaint: str | None;
}
sem Review.sentiment = "Overall sentiment expressed by the reviewer.";
sem Review.stars = "Star rating implied by the review, an integer from 1 to 5.";
sem Review.complaint = "The single feature or aspect the reviewer complains about most, or None when the review has no complaint.";

glob llm = MockLLM(outputs=[
    Review(sentiment=Sentiment.POSITIVE, stars=5, complaint=None),
    Review(sentiment=Sentiment.NEGATIVE, stars=2, complaint="battery life"),
    Review(sentiment=Sentiment.NEUTRAL, stars=3, complaint=None),
    "not a valid review",
    Review(sentiment=Sentiment.POSITIVE, stars=5, complaint=None),
    Review(sentiment=Sentiment.NEGATIVE, stars=2, complaint="battery life"),
    Review(sentiment=Sentiment.NEUTRAL, stars=3, complaint=None),
    "not a valid review",
]);

def analyse(text: str) -> Review by llm(max_output_retries=0);
sem analyse = "Analyse a product review and extract its sentiment, star rating, and main complaint.";
sem analyse.text = "The raw product review text to analyse.";

def safe_analyse(text: str) -> Review {
    try {
        return analyse(text);
    } except OutputConversionError {
        return Review(sentiment=Sentiment.NEUTRAL, stars=3, complaint=None);
    }
}

def complaints(texts: list[str]) -> list[str] {
    result: list[str] = [];
    for t in texts {
        review = safe_analyse(t);
        if review.complaint is not None {
            result.append(review.complaint);
        }
    }
    return result;
}

with entry {
    reviews = [
        "Absolutely love this phone, works perfectly!",
        "The battery life is terrible, drains in 2 hours.",
        "It's okay, does what it says.",
        "garbled model output example",
    ];
    for r in reviews {
        result = safe_analyse(r);
        print(result.sentiment, result.stars, result.complaint);
    }
    print("Complaints:", complaints(reviews));
}
