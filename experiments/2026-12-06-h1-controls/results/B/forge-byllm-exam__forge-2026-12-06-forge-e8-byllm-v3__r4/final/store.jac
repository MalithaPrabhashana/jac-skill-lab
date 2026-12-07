import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }
sem Sentiment.POSITIVE = "Customer is satisfied, happy, or complimentary.";
sem Sentiment.NEGATIVE = "Customer is frustrated, unhappy, or complaining.";
sem Sentiment.NEUTRAL = "Factual feedback with no clear emotional tone.";

obj FeedbackAnalysis {
    has subject: str;
    has main_points: list[str];
    has sentiment: Sentiment;
}
sem FeedbackAnalysis.subject = "A short subject line, 5-10 words, capturing the main topic.";
sem FeedbackAnalysis.main_points = "List of 2-4 key points the customer raised, specific details not generic.";
sem FeedbackAnalysis.sentiment = "Overall tone of the feedback.";

node Feedback {
    has text: str;
    has subject: str;
    has main_points: list[str];
    has sentiment: str;
}

glob llm = Model(model_name="gpt-4o-mini");

def analyze_feedback(text: str) -> FeedbackAnalysis by llm();
sem analyze_feedback = "Analyze customer feedback for a bakery-supply shop. Extract the subject, main points, and overall sentiment.";
sem analyze_feedback.text = "The customer feedback text to analyze.";

def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    analysis: FeedbackAnalysis = analyze_feedback(text.strip());

    return root ++> Feedback(
        text=text.strip(),
        subject=analysis.subject,
        main_points=analysis.main_points,
        sentiment=analysis.sentiment.name.lower()
    );
}

def:protect list_feedback -> list[Feedback] {
    return [root -->][?:Feedback];
}

def:protect delete_feedback(feedback_id: str) -> bool {
    for f in [root -->][?:Feedback] {
        if jid(f) == feedback_id {
            del f;
            return True;
        }
    }
    return False;
}
