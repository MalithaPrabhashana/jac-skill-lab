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
}

sem FeedbackAnalysis.subject = "Short subject line (under 10 words).";
sem FeedbackAnalysis.points = "List of 2-5 main points raised.";
sem FeedbackAnalysis.sentiment = "Overall tone: POSITIVE, NEGATIVE, or NEUTRAL.";

def analyze_feedback(text: str) -> FeedbackAnalysis by llm();
sem analyze_feedback = "Analyze customer feedback: extract a subject line, main points, and sentiment.";
sem analyze_feedback.text = "The customer feedback text.";

glob llm = Model(model_name="gpt-4o-mini");

def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    analysis: FeedbackAnalysis | None = None;
    analysis = analyze_feedback(text);
    if analysis is None { return None; }
    return root ++> Feedback(
        text=text,
        subject=analysis.subject,
        points=analysis.points,
        sentiment=analysis.sentiment
    );
}

def:protect list_feedback -> list[Feedback] {
    return [root -->][?:Feedback];
}

walker:protect GetFeedbackCount {
    has count: int = 0;
    can start with Root entry { visit [-->][?:Feedback]; }
    can each with Feedback entry { self.count += 1; }
}
