enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj FeedbackAnalysis {
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
}

node Feedback {
    has text: str;
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
    has created_at: float;
}

def:pub analyze_feedback(text: str) -> FeedbackAnalysis by llm();

sem analyze_feedback = "Analyze customer feedback and extract a subject line, main points, and sentiment.";
sem analyze_feedback.text = "The customer feedback text to analyze.";

def:protect add_feedback(text: str, subject: str, points: list[str], sentiment: Sentiment) -> Feedback {
    return root ++> Feedback(
        text=text,
        subject=subject,
        points=points,
        sentiment=sentiment,
        created_at=0.0
    );
}

def:protect get_feedback_list -> list[Feedback] {
    return [root -->][?:Feedback];
}
