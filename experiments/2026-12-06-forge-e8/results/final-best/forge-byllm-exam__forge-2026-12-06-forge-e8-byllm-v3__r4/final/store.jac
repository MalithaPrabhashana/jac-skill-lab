import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }
sem Sentiment.POSITIVE = "Customer is happy, satisfied, or praising the service or product.";
sem Sentiment.NEGATIVE = "Customer is frustrated, unhappy, complaining, or expressing problems or concerns.";
sem Sentiment.NEUTRAL = "Customer is matter-of-fact, asking questions, or providing neutral information without emotional tone.";

obj AnalyzedFeedback {
    has subject: str;
    has bullets: list[str];
    has sentiment: Sentiment;
}
sem AnalyzedFeedback.subject = "A concise one-line subject line capturing the main topic, 5-10 words.";
sem AnalyzedFeedback.bullets = "Three to five bullet points of the key issues or points raised by the customer.";
sem AnalyzedFeedback.sentiment = "The overall sentiment of the feedback: positive, negative, or neutral.";

glob llm = Model(model_name="gpt-4o-mini");

def analyze_feedback(text: str) -> AnalyzedFeedback by llm(temperature=0.2);
sem analyze_feedback = "Analyze customer feedback and extract a subject line, key points, and overall sentiment.";
sem analyze_feedback.text = "The customer feedback text to analyze (email or text message).";

node Feedback {
    has text: str;
    has subject: str;
    has bullets: list[str];
    has sentiment: str;
}

def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    analyzed: AnalyzedFeedback = analyze_feedback(text.strip());
    return root ++> Feedback(
        text=text.strip(),
        subject=analyzed.subject,
        bullets=analyzed.bullets,
        sentiment=analyzed.sentiment.name.lower()
    );
}

def:protect list_feedback -> list[Feedback] {
    return [root -->][?:Feedback];
}
