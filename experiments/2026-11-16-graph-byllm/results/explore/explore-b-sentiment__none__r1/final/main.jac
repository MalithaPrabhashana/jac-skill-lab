"""Review analyser demo built with byLLM, backed by MockLLM for an offline run."""

import from jaclang.byllm.lib { MockLLM }
import from jaclang.byllm.exceptions { OutputConversionError }

enum Sentiment {
    POSITIVE = "POSITIVE",
    NEUTRAL = "NEUTRAL",
    NEGATIVE = "NEGATIVE"
}

# Canned replies, consumed in call order. Swap MockLLM for a real
# `Model(model_name="gpt-4o-mini")` (or similar) to run against a live LLM --
# none of the functions below need to change.
glob llm = MockLLM(outputs=[
    "POSITIVE", 5, None,
    "NEGATIVE", 2, "the charger",
    "NEUTRAL", 3, None,
    "not-a-real-sentiment"
]);

"""Classify the overall sentiment expressed in a product review."""
def score_sentiment(review: str) -> Sentiment by llm(max_output_retries=0);

"""Rate how many stars, from 1 to 5, a product review deserves."""
def rate_stars(review: str) -> int by llm();

"""Extract the single product feature the review complains about most, or None if the review has no complaint."""
def extract_complaint(review: str) -> str | None by llm();

def classify_sentiment(review: str) -> Sentiment {
    try {
        return score_sentiment(review);
    } except OutputConversionError {
        return Sentiment.NEUTRAL;
    }
}

with entry {
    reviews = [
        "Absolutely love this blender, it crushes ice effortlessly every morning!",
        "The charger stopped working after two days and support never replied.",
        "It's fine, does the job, nothing special but no complaints either."
    ];

    print("=== Review Analyser Demo ===\n");
    for review in reviews {
        sentiment = classify_sentiment(review);
        stars = rate_stars(review);
        complaint = extract_complaint(review);
        print(f"Review: {review}");
        print(f"  Sentiment: {sentiment.value}");
        print(f"  Stars: {stars}/5");
        print(f"  Top complaint: {complaint if complaint else 'none'}");
        print("");
    }

    print("--- Fallback handling demo (model answer can't be converted) ---");
    garbled_review = "asdkj qwpoe zzxc nonsense input";
    fallback_sentiment = classify_sentiment(garbled_review);
    print(f"Review: {garbled_review}");
    print(f"  Unparseable model answer -> fell back to: {fallback_sentiment.value}");
}
