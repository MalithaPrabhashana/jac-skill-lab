import from jaclang.byllm.lib { MockLLM }
import from jaclang.byllm.exceptions { OutputConversionError }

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

glob llm = MockLLM(outputs=[
    Review(sentiment=Sentiment.POSITIVE, stars=5, complaint=None),
    Review(sentiment=Sentiment.NEGATIVE, stars=2, complaint="battery life"),
    Review(sentiment=Sentiment.NEGATIVE, stars=1, complaint="shipping delay"),
]);

def analyse(text: str) -> Review by llm();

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
        "Loved this product, works great!",
        "The battery life is terrible, drains too fast.",
        "Arrived a week late, very frustrating.",
    ];
    print(complaints(reviews));
}
