import from jaclang.byllm.lib { Model }

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }
sem Tone.POSITIVE = "Happy, satisfied, or complimentary feeling.";
sem Tone.NEGATIVE = "Frustrated, disappointed, or critical feeling.";
sem Tone.NEUTRAL = "Factual, neither clearly positive nor negative.";

obj Brief {
    has subject: str;
    has bullets: list[str];
    has tone: Tone;
}
sem Brief.subject = "A short title summarizing the feedback in five words or fewer.";
sem Brief.bullets = "Three key points from the feedback, each specific and concise.";
sem Brief.tone = "Overall sentiment: positive, negative, or neutral.";

glob llm = Model(model_name="gpt-4o-mini");

def analyze_feedback(text: str) -> Brief by llm(temperature=0.2);
sem analyze_feedback = "Extract subject, key points, and sentiment from customer feedback.";
sem analyze_feedback.text = "The customer feedback text.";

node Feedback {
    has subject: str;
    has bullets: list[str];
    has tone: str;
    has original: str;
    has created_at: int;
}

def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    result: Brief = analyze_feedback(text.strip());
    return root ++> Feedback(
        subject=result.subject,
        bullets=result.bullets,
        tone=result.tone.name.lower(),
        original=text.strip(),
        created_at=0
    );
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
