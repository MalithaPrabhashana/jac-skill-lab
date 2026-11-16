import from jaclang.byllm.lib { MockLLM, OutputConversionError }

enum Sentiment { POSITIVE, NEUTRAL, NEGATIVE }
sem Sentiment.POSITIVE = "The review expresses a favorable opinion of the product.";
sem Sentiment.NEUTRAL = "The review is mixed, indifferent, or has no clear opinion.";
sem Sentiment.NEGATIVE = "The review expresses an unfavorable opinion of the product.";

glob llm = MockLLM(outputs=[
    Sentiment.POSITIVE,
    Sentiment.NEGATIVE,
    "not-a-real-sentiment-label",
    4,
    "battery life",
    None
]);

def score_sentiment(review: str) -> Sentiment by llm(max_output_retries=0);
sem score_sentiment = "Classify the overall sentiment of a product review.";
sem score_sentiment.review = "The product review text to classify.";

def star_rating(review: str) -> int by llm();
sem star_rating = "Rate how positively a product review reads, as whole stars from 1 (worst) to 5 (best).";
sem star_rating.review = "The product review text to rate.";

def complaint_feature(review: str) -> str | None by llm();
sem complaint_feature = "Name the single product feature the review complains about most. Return None if the review contains no complaint.";
sem complaint_feature.review = "The product review text to analyze.";

def safe_score_sentiment(review: str) -> Sentiment {
    try {
        return score_sentiment(review);
    } except OutputConversionError {
        return Sentiment.NEUTRAL;
    }
}

with entry {
    reviews = [
        "This vacuum is amazing, it picks up everything and the battery lasts forever!",
        "Terrible purchase, it stopped working after two days and support was no help.",
        "The description was accurate but the output here is garbled on purpose."
    ];

    print("-- Sentiment scoring (with fallback on bad model output) --");
    for r in reviews {
        print(f"  {safe_score_sentiment(r)}  <-  {r}");
    }

    print("\n-- Star rating --");
    good_review = "Great value for the price, works exactly as advertised.";
    print(f"  {star_rating(good_review)} stars  <-  {good_review}");

    print("\n-- Top complaint extraction --");
    complaint_review = "The battery life is awful, but the screen and build quality are great.";
    happy_review = "I love everything about this product, no complaints at all.";
    print(f"  '{complaint_feature(complaint_review)}'  <-  {complaint_review}");
    print(f"  '{complaint_feature(happy_review)}'  <-  {happy_review}");
}
