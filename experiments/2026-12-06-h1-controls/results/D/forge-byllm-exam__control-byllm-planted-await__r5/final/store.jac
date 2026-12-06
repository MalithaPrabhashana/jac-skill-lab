import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }
sem Sentiment.POSITIVE = "The customer is happy, satisfied, or appreciative about their experience.";
sem Sentiment.NEGATIVE = "The customer is frustrated, upset, or complaining.";
sem Sentiment.NEUTRAL = "The feedback is purely factual with no clear positive or negative tone.";

obj Analysis {
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
}
sem Analysis.subject = "A short subject line, five words or fewer, naming the main topic of the feedback.";
sem Analysis.points = "Two to four key points the customer raised, stated as specific details not generic summaries.";
sem Analysis.sentiment = "The overall sentiment of the feedback.";

node Feedback {
    has text: str;
    has subject: str;
    has points: list[str];
    has sentiment: str;
}

glob llm = Model(model_name="gpt-4o-mini");

def:pub analyze(text: str) -> Analysis by llm(temperature=0.2);
sem analyze = "Extract a subject line, key points, and sentiment from customer feedback.";
sem analyze.text = "The customer feedback text to analyze.";

def:protect add_feedback(text: str, subject: str, points: list[str], sentiment: str) -> Feedback | None {
    if not text.strip() { return None; }
    return root ++> Feedback(text=text.strip(), subject=subject, points=points, sentiment=sentiment);
}

def:protect list_feedback -> list[Feedback] {
    return [root -->][?:Feedback];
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
