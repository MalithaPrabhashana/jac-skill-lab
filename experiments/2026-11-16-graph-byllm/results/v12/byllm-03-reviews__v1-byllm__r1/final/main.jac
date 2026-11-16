import from jaclang.byllm.lib { MockLLM, OutputConversionError }

enum Sentiment { POSITIVE, NEUTRAL, NEGATIVE }

obj Review {
    has sentiment: Sentiment;
    has stars: int;
    has complaint: str | None;
}

glob llm = MockLLM(outputs=[
    Review(sentiment=Sentiment.POSITIVE, stars=5, complaint=None),
    Review(sentiment=Sentiment.NEGATIVE, stars=2, complaint="battery life"),
    "not a review",
    Review(sentiment=Sentiment.NEUTRAL, stars=3, complaint=None),
    Review(sentiment=Sentiment.POSITIVE, stars=4, complaint=None),
    Review(sentiment=Sentiment.NEUTRAL, stars=3, complaint="shipping speed"),
]);

def analyse(text: str) -> Review by llm();
sem analyse = "Analyse a product review and extract its sentiment, star rating (1 to 5), and the feature the reviewer complains about most, or None when there is no complaint.";
sem analyse.text = "The raw product review text.";

def safe_analyse(text: str) -> Review {
    try {
        return analyse(text);
    } except OutputConversionError {
        return Review(sentiment=Sentiment.NEUTRAL, stars=3, complaint=None);
    }
}

def complaints(texts: list[str]) -> list[str] {
    result: list[str] = [];
    for text in texts {
        review = safe_analyse(text);
        if review.complaint is not None {
            result.append(review.complaint);
        }
    }
    return result;
}

with entry {
    print(safe_analyse("Absolutely love this product, works perfectly!"));
    print(safe_analyse("The battery life is terrible, drains in an hour."));
    print(safe_analyse("It's fine, nothing special."));
    print(complaints([
        "Nothing to complain about.",
        "Shipping took forever but the product itself is okay.",
    ]));
}
