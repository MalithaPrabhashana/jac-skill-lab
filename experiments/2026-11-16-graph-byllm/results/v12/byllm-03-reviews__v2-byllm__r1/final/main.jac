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

sem Review.sentiment = "Overall sentiment expressed by the review.";
sem Review.stars = "Star rating implied by the review, from 1 to 5.";
sem Review.complaint = "The single feature the reviewer complains about most, or None if there is no complaint.";

glob llm = MockLLM(outputs=[
    Review(sentiment=Sentiment.NEGATIVE, stars=2, complaint="battery life"),
    Review(sentiment=Sentiment.POSITIVE, stars=5, complaint=None),
    Review(sentiment=Sentiment.NEGATIVE, stars=2, complaint="battery life"),
    Review(sentiment=Sentiment.POSITIVE, stars=5, complaint=None),
]);

def analyse(text: str) -> Review by llm();
sem analyse = "Analyse a product review and extract its sentiment, star rating, and main complaint.";
sem analyse.text = "The raw text of the product review.";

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
    reviews = [
        "The battery life is terrible, dies in 2 hours. Otherwise fine.",
        "Absolutely love this product, works perfectly every time!",
    ];
    for r in reviews {
        review = safe_analyse(r);
        print(review);
    }
    print(complaints(reviews));
}
