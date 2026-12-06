import from jaclang.byllm.lib { Model }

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

glob llm = Model(model_name="gpt-4o-mini");

def analyze_feedback(text: str) -> FeedbackAnalysis by llm();
sem analyze_feedback = "Analyze customer feedback to extract a short subject line, main points, and sentiment.";
sem analyze_feedback.text = "The customer feedback text to analyze.";
sem FeedbackAnalysis.subject = "A short 5-10 word subject line summarizing the feedback.";
sem FeedbackAnalysis.points = "A list of 2-4 main points raised in the feedback, each 10-15 words.";
sem FeedbackAnalysis.sentiment = "The overall sentiment: POSITIVE if satisfied, NEGATIVE if upset, or NEUTRAL.";

def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    analysis: FeedbackAnalysis | None = None;
    analysis = analyze_feedback(text.strip());
    if analysis is None { return None; }
    return root ++> Feedback(
        text=text.strip(),
        subject=analysis.subject,
        points=analysis.points,
        sentiment=analysis.sentiment
    );
}

def:protect list_feedback -> list[Feedback] {
    feedbacks: list[Feedback] = [root -->][?:Feedback];
    return feedbacks;
}

def:protect remove_feedback(feedback_id: str) -> bool {
    for f in [root -->][?:Feedback] {
        if jid(f) == feedback_id {
            del f;
            return True;
        }
    }
    return False;
}
