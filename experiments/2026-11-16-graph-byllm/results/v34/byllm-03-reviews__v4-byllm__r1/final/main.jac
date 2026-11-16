import from jaclang.byllm.lib { MockLLM, OutputConversionError }

glob llm = MockLLM(outputs=[]);

enum Sentiment { POSITIVE, NEUTRAL, NEGATIVE }

obj Review {
    has sentiment: Sentiment;
    has stars: int;
    has complaint: str | None;
}

sem Review.stars = "Star rating from 1 to 5.";
sem Review.complaint = "The feature the reviewer complains about most, or None when there is no complaint.";

def analyse(text: str) -> Review by llm();
sem analyse = "Analyse a product review and summarise its sentiment, star rating and main complaint.";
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
        Review(sentiment=Sentiment.NEGATIVE, stars=2, complaint="battery life"),
        Review(sentiment=Sentiment.POSITIVE, stars=5, complaint=None),
        Review(sentiment=Sentiment.NEGATIVE, stars=1, complaint="customer support"),
    ];

    single_review = safe_analyse("The battery drains way too fast, very disappointing.");
    print(single_review);

    texts = [
        "The battery drains way too fast, very disappointing.",
        "Works perfectly, I love it!",
        "Customer support never answered my emails.",
    ];
    print(complaints(texts));
}
