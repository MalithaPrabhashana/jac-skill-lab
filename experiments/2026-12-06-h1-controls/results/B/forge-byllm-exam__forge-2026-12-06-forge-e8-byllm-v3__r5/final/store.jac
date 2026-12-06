import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj Analysis {
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
}

sem Analysis.subject = "A short, specific subject line under 10 words summarizing the main topic.";
sem Analysis.points = "Three to five main points the customer raised, each concise and specific.";
sem Analysis.sentiment = "The overall tone of the message.";
sem Sentiment.POSITIVE = "Complimentary, happy, or satisfied.";
sem Sentiment.NEGATIVE = "Frustrated, unhappy, or complaining.";
sem Sentiment.NEUTRAL = "Factual or informational, neither clearly positive nor negative.";

glob llm = Model(model_name="gpt-4o-mini");

def analyze(feedback_text: str) -> Analysis by llm(temperature=0.3);
sem analyze = "Analyze customer feedback and extract subject, key points, and sentiment.";
sem analyze.feedback_text = "The customer's email or text message.";

node Feedback {
    has text: str;
    has subject: str;
    has points: list[str];
    has sentiment: str;
    has created_at: int;
}

def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    result: Analysis = analyze(text.strip());
    return root ++> Feedback(
        text=text.strip(),
        subject=result.subject,
        points=result.points,
        sentiment=result.sentiment.name.lower(),
        created_at=0
    );
}

walker:protect ListFeedback {
    has reports: list[Feedback] = [];
    can start with Root entry { visit [-->][?:Feedback]; }
    can each with Feedback entry { report here; }
}

def:protect list_feedback -> list[Feedback] {
    return [root -->][?:Feedback];
}
