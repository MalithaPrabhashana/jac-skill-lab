import from main { safe_analyse, complaints, Review, Sentiment, llm }

with entry {
    llm.outputs = ["not a review", "still not", "nope", "nope2"];
    r = safe_analyse("some text");
    print(r);
}
