import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }
sem Sentiment.POSITIVE = "The message expresses satisfaction, praise, or positive emotions.";
sem Sentiment.NEGATIVE = "The message expresses complaints, frustration, or negative emotions.";
sem Sentiment.NEUTRAL = "The message is factual or neutral, without clear positive or negative sentiment.";

obj FeedbackAnalysis {
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
}
sem FeedbackAnalysis.subject = "A short subject line (5-10 words) summarizing the feedback.";
sem FeedbackAnalysis.points = "A list of 2-4 main points the customer raised, each concise.";
sem FeedbackAnalysis.sentiment = "The overall sentiment: POSITIVE, NEGATIVE, or NEUTRAL.";

node Feedback {
    has text: str;
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
}

glob llm = Model(model_name="gpt-4o-mini");

def:pub analyze_feedback(text: str) -> FeedbackAnalysis by llm(temperature=0.2);
sem analyze_feedback = "Analyze customer feedback to extract subject, key points, and sentiment.";
sem analyze_feedback.text = "The original customer feedback text.";

def:protect add_feedback(
    text: str,
    subject: str,
    points: list[str],
    sentiment: Sentiment
) -> Feedback | None {
    if not text.strip() { return None; }
    return root ++> Feedback(
        text=text.strip(),
        subject=subject,
        points=points,
        sentiment=sentiment
    );
}

def:protect list_feedback -> list[Feedback] {
    return [root -->][?:Feedback];
}
