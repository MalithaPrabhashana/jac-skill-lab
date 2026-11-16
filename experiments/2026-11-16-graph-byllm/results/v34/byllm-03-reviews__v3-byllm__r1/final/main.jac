import from jaclang.byllm.lib { MockLLM, OutputConversionError }

glob llm = MockLLM(outputs=[]);

enum Sentiment { POSITIVE, NEUTRAL, NEGATIVE }

obj Review {
    has sentiment: Sentiment;
    has stars: int;
    has complaint: str | None;
}
sem Review.stars = "A rating from 1 to 5.";
sem Review.complaint = "The feature the reviewer complains about most, or None when there is no complaint.";

def analyse(text: str) -> Review by llm();
sem analyse = "Analyse a product review and summarise its sentiment, star rating and main complaint.";
sem analyse.text = "The raw review text.";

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
        Review(sentiment=Sentiment.POSITIVE, stars=5, complaint=None),
        Review(sentiment=Sentiment.NEGATIVE, stars=2, complaint="battery life"),
        Review(sentiment=Sentiment.NEUTRAL, stars=3, complaint="packaging"),
        Review(sentiment=Sentiment.POSITIVE, stars=5, complaint=None),
        Review(sentiment=Sentiment.NEGATIVE, stars=2, complaint="battery life"),
        Review(sentiment=Sentiment.NEUTRAL, stars=3, complaint="packaging")
    ];

    reviews = [
        "This phone is fantastic, I love everything about it!",
        "The battery life is terrible, dies within a few hours.",
        "It's okay, but the packaging was damaged on arrival."
    ];

    for text in reviews {
        r = safe_analyse(text);
        print(r.sentiment, r.stars, r.complaint);
    }

    print(complaints(reviews));
}
