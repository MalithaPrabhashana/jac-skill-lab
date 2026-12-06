import from jaclang.byllm.lib { Model }

obj Analysis {
    has subject: str;
    has main_points: list[str];
    has sentiment: str;
}

node Feedback {
    has text: str;
    has analysis: Analysis;
}

def:protect analyze_feedback(text: str) -> Analysis by Model(model_name="gpt-4o-mini");
sem analyze_feedback = "Analyze customer feedback and extract subject line, main points, and sentiment. Return sentiment as POSITIVE, NEGATIVE, or NEUTRAL.";
sem analyze_feedback.text = "The customer feedback text to analyze.";
sem Analysis.sentiment = "One of: POSITIVE, NEGATIVE, or NEUTRAL";

async def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    analysis: Analysis | None = None;
    analysis = analyze_feedback(text.strip());
    if analysis is None { return None; }
    return root ++> Feedback(text=text.strip(), analysis=analysis);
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
