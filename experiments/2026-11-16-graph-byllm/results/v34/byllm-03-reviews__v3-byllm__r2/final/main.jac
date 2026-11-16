import from jaclang.byllm.lib { MockLLM, OutputConversionError }

glob llm = MockLLM(outputs=[]);

enum Sentiment { POSITIVE, NEUTRAL, NEGATIVE }

obj Review {
    has sentiment: Sentiment;
    has stars: int;
    has complaint: str | None;
}

def analyse(text: str) -> Review by llm();
sem analyse = "Analyse a product review and extract its sentiment, a 1-5 star rating, and the single feature the reviewer complains about most, or None if there is no complaint.";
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

with entry:__main__ {
    llm.outputs = [
        Review(sentiment=Sentiment.NEGATIVE, stars=2, complaint="battery life"),
        Review(sentiment=Sentiment.POSITIVE, stars=5, complaint=None),
        Review(sentiment=Sentiment.NEGATIVE, stars=2, complaint="battery life"),
        Review(sentiment=Sentiment.POSITIVE, stars=5, complaint=None),
    ];

    reviews = [
        "The battery dies after two hours, very disappointing.",
        "Works perfectly, I love it!",
    ];

    for text in reviews {
        print(safe_analyse(text));
    }

    print(complaints(reviews));
}
