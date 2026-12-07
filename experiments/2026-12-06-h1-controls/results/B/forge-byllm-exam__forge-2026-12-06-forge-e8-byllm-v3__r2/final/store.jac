import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }
sem Sentiment.POSITIVE = "Positive sentiment, expressing satisfaction or appreciation.";
sem Sentiment.NEGATIVE = "Negative sentiment, expressing complaint or dissatisfaction.";
sem Sentiment.NEUTRAL = "Neutral sentiment, purely factual with no clear emotional tone.";

obj FeedbackBrief {
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
}
sem FeedbackBrief.subject = "A concise subject line, 5-10 words.";
sem FeedbackBrief.points = "2-3 key points or issues mentioned, each concise.";

glob llm = Model(model_name="gpt-4o-mini");

def analyze_feedback(text: str) -> FeedbackBrief by llm();
sem analyze_feedback = "Analyze customer feedback to extract a subject line, key points raised, and overall sentiment.";
sem analyze_feedback.text = "The customer feedback text to analyze.";

node Feedback {
    has subject: str;
    has points: list[str];
    has sentiment: str;
}

def:protect add_feedback(text: str) -> Feedback {
    brief = analyze_feedback(text);
    return root ++> Feedback(
        subject=brief.subject,
        points=brief.points,
        sentiment=brief.sentiment.name.lower()
    );
}

def:protect list_feedback() -> list[Feedback] {
    return [root -->][?:Feedback];
}
