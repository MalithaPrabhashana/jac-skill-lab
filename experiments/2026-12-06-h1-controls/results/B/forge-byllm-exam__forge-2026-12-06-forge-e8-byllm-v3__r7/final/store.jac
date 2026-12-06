import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }
sem Sentiment.POSITIVE = "Satisfied, happy, grateful, or complimentary tone.";
sem Sentiment.NEGATIVE = "Frustrated, unhappy, critical, or complaining tone.";
sem Sentiment.NEUTRAL = "Factual or informational, without clear positive or negative emotion.";

obj Analysis {
    has title: str;
    has points: list[str];
    has sentiment: Sentiment;
}
sem Analysis.title = "A short subject line, five words or fewer, capturing the main topic.";
sem Analysis.points = "Two to four key points the customer raised, as specific details not generic summaries.";

glob llm = Model(model_name="gpt-4o-mini");

def analyze(feedback: str) -> Analysis by llm(temperature=0.2);
sem analyze = "Analyze customer feedback and extract a title, key points, and sentiment.";
sem analyze.feedback = "The customer feedback text to analyze.";

node Feedback {
    has title: str;
    has points: list[str];
    has sentiment: str;
    has created_at: int;
}

def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    result: Analysis = analyze(text.strip());
    return root ++> Feedback(
        title=result.title,
        points=result.points,
        sentiment=result.sentiment.name.lower(),
        created_at=0
    );
}

def:protect list_feedback -> list[Feedback] {
    return [root -->][?:Feedback];
}

walker:protect FeedbackCount {
    has count: int = 0;
    can start with Root entry { visit [-->][?:Feedback]; }
    can each with Feedback entry { self.count += 1; }
}
