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
    Review(sentiment=Sentiment.NEUTRAL, stars=3, complaint=None),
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
        if review.complaint {
            result.append(review.complaint);
        }
    }
    return result;
}

with entry {
    reviews = [
        "Amazing product, works great!",
        "The battery life is terrible and dies fast.",
        "It's okay, nothing special.",
    ];
    for r in complaints(reviews) {
        print(r);
    }
}
