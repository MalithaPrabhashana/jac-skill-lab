enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj FeedbackAnalysis {
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
}

node Feedback {
    has raw_text: str;
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
    has created_at: int;
}

sem FeedbackAnalysis.subject = "A short subject line, under 10 words.";
sem FeedbackAnalysis.points = "List of 2-4 main points raised in the feedback.";
sem FeedbackAnalysis.sentiment = "Overall tone: POSITIVE for praise/compliments, NEGATIVE for complaints/problems, NEUTRAL for factual observations.";

def analyze_feedback(text: str) -> FeedbackAnalysis by llm(model_name="zai-org/GLM-5.3-Flash");
sem analyze_feedback = "Analyze customer feedback to extract subject, main points, and overall sentiment.";
sem analyze_feedback.text = "The raw customer feedback text to analyze.";

async def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    analysis: FeedbackAnalysis | None = None;
    analysis = await analyze_feedback(text);
    if analysis is None { return None; }
    fb = root ++> Feedback(
        raw_text=text.strip(),
        subject=analysis.subject,
        points=analysis.points,
        sentiment=analysis.sentiment,
        created_at=0
    );
    return fb;
}

walker:protect ListFeedback {
    has reports: list[Feedback] = [];

    can start with Root entry { visit [-->][?:Feedback]; }
    can each with Feedback entry {
        report here;
    }
}
