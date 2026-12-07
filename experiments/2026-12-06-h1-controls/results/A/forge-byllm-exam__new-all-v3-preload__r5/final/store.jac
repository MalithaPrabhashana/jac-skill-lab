import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj FeedbackAnalysis {
    has subject: str;
    has main_points: list[str];
    has sentiment: Sentiment;
}

node Feedback {
    has text: str;
    has subject: str;
    has main_points: list[str];
    has sentiment: Sentiment;
    has created_at: int;
}

glob llm = Model(model_name="gpt-4o-mini");

def analyze(text: str) -> FeedbackAnalysis by llm();
sem analyze = "Analyze customer feedback. Extract a short subject line, 2-4 main points, and overall sentiment.";
sem analyze.text = "The customer feedback to analyze.";
sem FeedbackAnalysis.subject = "Subject line under 10 words describing the feedback.";
sem FeedbackAnalysis.main_points = "List of 2-4 main points from the feedback, each under 15 words.";
sem FeedbackAnalysis.sentiment = "Overall sentiment: POSITIVE if praising/complimentary, NEGATIVE if complaining/critical, NEUTRAL otherwise.";

async def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    analysis = analyze(text);
    return root ++> Feedback(
        text=text,
        subject=analysis.subject,
        main_points=analysis.main_points,
        sentiment=analysis.sentiment,
        created_at=0
    );
}

walker:protect ListFeedback {
    has reports: list[Feedback] = [];
    can start with Root entry { visit [-->][?:Feedback]; }
    can each with Feedback entry { report here; }
}
