import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }
sem Sentiment.POSITIVE = "Expresses satisfaction, gratitude, or approval.";
sem Sentiment.NEGATIVE = "Expresses complaint, dissatisfaction, or frustration.";
sem Sentiment.NEUTRAL = "Factual or balanced, without clear positive or negative feeling.";

obj Analysis {
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
}
sem Analysis.subject = "One-line subject summarizing the feedback, 8 words or fewer.";
sem Analysis.points = "2-4 key points from the feedback, each one sentence max.";
sem Analysis.sentiment = "Overall sentiment of the message.";

node Feedback {
    has text: str;
    has subject: str;
    has points: list[str];
    has sentiment: str;
}

glob llm = Model(model_name="gpt-4o-mini");

def analyze(text: str) -> Analysis by llm(temperature=0.3);
sem analyze = "Analyze customer feedback: extract a subject line, main points, and overall sentiment.";
sem analyze.text = "The customer feedback text to analyze.";

def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    result: Analysis = analyze(text.strip());
    return root ++> Feedback(
        text=text.strip(),
        subject=result.subject,
        points=result.points,
        sentiment=result.sentiment.name.lower()
    );
}

walker:protect ListFeedback {
    has reports: list[Feedback] = [];
    can start with Root entry { visit [-->][?:Feedback]; }
    can each with Feedback entry { report here; }
}

def:protect list_feedbacks -> list[Feedback] {
    return [root -->][?:Feedback];
}
