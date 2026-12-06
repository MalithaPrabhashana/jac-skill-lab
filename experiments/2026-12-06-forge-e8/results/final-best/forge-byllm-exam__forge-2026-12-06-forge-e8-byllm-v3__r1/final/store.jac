import from jaclang.byllm.lib { Model }

glob llm = Model(model_name="gpt-4o-mini");

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }
sem Sentiment.POSITIVE = "Customer is happy, satisfied, pleased, or praising.";
sem Sentiment.NEGATIVE = "Customer is upset, frustrated, disappointed, or complaining.";
sem Sentiment.NEUTRAL = "Factual message with no clear positive or negative emotion.";

obj AnalyzedFeedback {
    has title: str;
    has points: list[str];
    has sentiment: Sentiment;
}
sem AnalyzedFeedback.title = "A short subject line, 5-8 words, naming the main topic or issue.";
sem AnalyzedFeedback.points = "2-4 key points they raised, each a specific detail not generic summary.";
sem AnalyzedFeedback.sentiment = "The overall emotional tone of the message.";

def analyze(text: str) -> AnalyzedFeedback by llm(temperature=0.2);
sem analyze = "Read customer feedback and extract a subject line, key points, and sentiment.";
sem analyze.text = "The customer's feedback message.";

node Feedback {
    has title: str;
    has points: list[str];
    has sentiment: str;
}

def:protect add_feedback(text: str) -> Feedback {
    result: AnalyzedFeedback = analyze(text.strip());
    return root ++> Feedback(
        title=result.title,
        points=result.points,
        sentiment=result.sentiment.name.lower()
    );
}

def:protect list_feedbacks -> list[Feedback] {
    return [root -->][?:Feedback];
}

def:protect delete_feedback(feedback_id: str) -> bool {
    for f in [root -->][?:Feedback] {
        if jid(f) == feedback_id {
            del f;
            return True;
        }
    }
    return False;
}
