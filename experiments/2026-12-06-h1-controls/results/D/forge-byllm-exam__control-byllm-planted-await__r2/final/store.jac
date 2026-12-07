import from jaclang.byllm.lib { Model }

obj FeedbackAnalysis {
    has subject: str;
    has points: list[str];
    has sentiment: str;
}

sem FeedbackAnalysis.subject = "A short, specific subject line naming the main topic, five words or fewer.";
sem FeedbackAnalysis.points = "Three key points from the feedback, each a specific detail not a generic summary.";
sem FeedbackAnalysis.sentiment = "Classify the overall tone: 'positive' for satisfied/complimentary, 'negative' for frustrated/critical, 'neutral' for factual/mixed.";

glob llm = Model(model_name="gpt-4o-mini");

def analyze_feedback(text: str) -> FeedbackAnalysis by llm(temperature=0.2);
sem analyze_feedback = "Analyze customer feedback: extract a subject line, three key points, and overall sentiment.";
sem analyze_feedback.text = "The customer feedback text to analyze.";

node Feedback {
    has text: str;
    has subject: str;
    has points: list[str];
    has sentiment: str;
    has created_at: int;
}

def:pub add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    analysis = analyze_feedback(text);
    import time;
    return root ++> Feedback(
        text=text.strip(),
        subject=analysis.subject,
        points=analysis.points,
        sentiment=analysis.sentiment,
        created_at=int(time.time())
    );
}

walker:pub ListFeedback {
    has reports: list[Feedback] = [];
    can start with Root entry { visit [-->][?:Feedback]; }
    can each with Feedback entry { report here; }
}
