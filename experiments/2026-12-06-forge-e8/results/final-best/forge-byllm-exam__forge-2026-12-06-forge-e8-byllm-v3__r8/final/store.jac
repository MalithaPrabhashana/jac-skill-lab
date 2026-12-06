import from jaclang.byllm.lib { Model }

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }

obj AnalyzedFeedback {
    has subject: str;
    has key_points: list[str];
    has tone: Tone;
}

sem AnalyzedFeedback.subject = "A short subject line naming the topic in five words or fewer.";
sem AnalyzedFeedback.key_points = "Three to five key points the customer raised, specific details not generic summaries.";
sem AnalyzedFeedback.tone = "The overall emotional tone: POSITIVE if satisfied/appreciative, NEGATIVE if frustrated/complaining, NEUTRAL if factual with no clear emotion.";
sem Tone.POSITIVE = "Satisfied, appreciative, happy, or recommending.";
sem Tone.NEGATIVE = "Frustrated, complaining, or expressing a problem, even if polite.";
sem Tone.NEUTRAL = "Purely factual or informational with no clear positive or negative feeling.";

glob llm = Model(model_name="gpt-4o-mini");

def analyze_feedback(text: str) -> AnalyzedFeedback by llm();
sem analyze_feedback = "Analyze customer feedback and extract the subject, key points, and overall tone.";
sem analyze_feedback.text = "The customer feedback text to analyze.";

node Feedback {
    has text: str;
    has subject: str;
    has key_points: list[str];
    has tone: str;
}

def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    result: AnalyzedFeedback = analyze_feedback(text.strip());
    return root ++> Feedback(
        text=text.strip(),
        subject=result.subject,
        key_points=result.key_points,
        tone=result.tone.name.lower()
    );
}

def:protect list_feedback -> list[Feedback] {
    return [root -->][?:Feedback];
}

def:protect get_feedback(feedback_id: str) -> Feedback | None {
    for f in [root -->][?:Feedback] {
        if jid(f) == feedback_id {
            return f;
        }
    }
    return None;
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
