import from jaclang.byllm.lib { MockLLM }

enum Sentiment { POSITIVE, NEUTRAL, NEGATIVE }
sem Sentiment.POSITIVE = "The review expresses an overall positive opinion of the product.";
sem Sentiment.NEUTRAL = "The review is neutral, mixed, or does not express a clear opinion either way.";
sem Sentiment.NEGATIVE = "The review expresses an overall negative opinion of the product.";

# Three separate mock models, one per function, so each gets its own
# ordered queue of canned answers. Swap any of these for a real
# `Model(model_name="...")` and the rest of the code is unchanged.
glob sentiment_llm = MockLLM(outputs=[
    Sentiment.POSITIVE,
    Sentiment.NEGATIVE,
    "this is not a valid sentiment label at all",
]);
glob rating_llm = MockLLM(outputs=[5, 2, 3]);
glob complaint_llm = MockLLM(outputs=["battery life", None, "packaging"]);

def score_sentiment(review: str) -> Sentiment by sentiment_llm(max_output_retries=0);
sem score_sentiment = "Classify the overall sentiment a customer expresses in a product review.";
sem score_sentiment.review = "The full text of the product review to classify.";

def star_rating(review: str) -> int by rating_llm();
sem star_rating = "Rate the product review on a 1 to 5 star scale, where 1 means very negative and 5 means very positive.";
sem star_rating.review = "The full text of the product review to rate.";

def top_complaint(review: str) -> str | None by complaint_llm();
sem top_complaint = "Identify the single specific product feature the review complains about the most. Respond with None if the review contains no complaint.";
sem top_complaint.review = "The full text of the product review to analyze.";

def safe_score_sentiment(review: str) -> Sentiment {
    try {
        return score_sentiment(review);
    } except Exception as err {
        print(f"    [!] could not convert model answer ({err}); falling back to NEUTRAL");
        return Sentiment.NEUTRAL;
    }
}

with entry {
    reviews = [
        "This blender is fantastic! It crushes ice effortlessly and the motor "
        "is surprisingly quiet. Highly recommend it to anyone who makes "
        "smoothies daily.",
        "The battery life on this phone is terrible - it barely lasts half a "
        "day even with light use. Everything else about the phone is fine.",
        "It's an okay toaster, does the job, nothing remarkable either way.",
    ];

    for review in reviews {
        print(f"Review: {review}");
        sentiment = safe_score_sentiment(review);
        print(f"  Sentiment: {sentiment}");
        stars = star_rating(review);
        print(f"  Stars: {stars}/5");
        complaint = top_complaint(review);
        if complaint is None {
            print("  Top complaint: none");
        } else {
            print(f"  Top complaint: {complaint}");
        }
        print("");
    }
}
