import from jaclang.byllm.lib { MockLLM, OutputConversionError }

enum Sentiment { POSITIVE, NEUTRAL, NEGATIVE }

obj Review {
    has sentiment: Sentiment;
    has stars: int;
    has complaint: str | None;
}

glob llm = MockLLM(outputs=[
    Review(sentiment=Sentiment.POSITIVE, stars=5, complaint=None),
    Review(sentiment=Sentiment.NEGATIVE, stars=1, complaint="battery life"),
    Review(sentiment=Sentiment.NEUTRAL, stars=3, complaint="shipping speed"),
    Review(sentiment=Sentiment.POSITIVE, stars=5, complaint=None),
    Review(sentiment=Sentiment.NEGATIVE, stars=1, complaint="battery life"),
    Review(sentiment=Sentiment.NEUTRAL, stars=3, complaint="shipping speed")
]);

def analyse(text: str) -> Review by llm();
sem analyse = "Analyse a product review and extract its sentiment, a 1-5 star rating, and the feature complained about most, if any.";
sem analyse.text = "The review text.";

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
        "Great product, works perfectly!",
        "Terrible battery life, dies in an hour.",
        "It's okay, shipping took too long."
    ];
    for r in reviews {
        print(safe_analyse(r));
    }
    print(complaints(reviews));
}
