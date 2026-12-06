import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj Brief {
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
}

sem Brief.subject = "A short, specific subject line, one sentence, under 10 words.";
sem Brief.points = "Three to five main points the customer raised, each a specific detail, not generic.";
sem Brief.sentiment = "The overall tone: POSITIVE if satisfied, NEGATIVE if frustrated, NEUTRAL if factual.";

node Feedback {
    has text: str;
    has subject: str;
    has points: list[str];
    has sentiment: str;
    has created_at: int;
    has formatted_date: str;
}

glob llm = Model(model_name="gpt-4o-mini");

def analyze(text: str) -> Brief by llm(temperature=0.3);
sem analyze = "Analyze customer feedback and extract subject, key points, and sentiment.";
sem analyze.text = "The customer feedback text to analyze.";

def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    result: Brief = analyze(text.strip());
    import datetime;
    dt = datetime.datetime.now();
    created: int = int(dt.timestamp());
    formatted: str = dt.strftime("%Y-%m-%d %H:%M:%S");
    return root ++> Feedback(
        text=text.strip(),
        subject=result.subject,
        points=result.points,
        sentiment=result.sentiment.name.lower(),
        created_at=created,
        formatted_date=formatted
    );
}

walker:protect ListFeedback {
    has reports: list[Feedback] = [];
    can start with Root entry { visit [-->][?:Feedback]; }
    can each with Feedback entry { report here; }
}
