import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }
sem Sentiment.POSITIVE = "Satisfied or happy, even if not enthusiastically.";
sem Sentiment.NEGATIVE = "Frustrated, unhappy, or complaining.";
sem Sentiment.NEUTRAL = "Factual, neither clearly positive nor negative.";

obj Analysis {
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
}
sem Analysis.subject = "A short subject line naming the topic in five words or fewer.";
sem Analysis.points = "Two to four key points the customer raised, each a specific detail.";

glob llm = Model(model_name="gpt-4o-mini");

def analyze(text: str) -> Analysis by llm(temperature=0.3);
sem analyze = "Read customer feedback and extract subject, key points, and sentiment.";
sem analyze.text = "The customer's feedback message.";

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
    import time;
    ts: int = int(time.time());
    return root ++> Feedback(
        text=text.strip(),
        subject=result.subject,
        points=result.points,
        sentiment=result.sentiment.name.lower(),
        created_at=ts
    );
}

walker:protect ListFeedback {
    has reports: list[Feedback] = [];
    can start with Root entry { visit [-->][?:Feedback]; }
    can each with Feedback entry { report here; }
}
