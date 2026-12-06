import from jaclang.byllm.lib { Model }

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }

obj Brief {
    has subject: str;
    has bullets: list[str];
    has tone: Tone;
}

sem Brief.subject = "A short subject line, 5-8 words, naming the actual topic.";
sem Brief.bullets = "Three key points from the feedback, each one specific detail, not generic.";
sem Tone.POSITIVE = "Happy, satisfied, grateful, or complimentary tone.";
sem Tone.NEGATIVE = "Frustrated, unhappy, critical, or complaining tone.";
sem Tone.NEUTRAL = "Factual or matter-of-fact, with no clear positive or negative feeling.";

glob llm = Model(model_name="gpt-4o-mini");

def analyze_feedback(text: str) -> Brief by llm(temperature=0.2);
sem analyze_feedback = "Analyze customer feedback to produce a subject line, bullet points, and tone.";
sem analyze_feedback.text = "The customer feedback text to analyze.";

node Feedback {
    has subject: str;
    has bullets: list[str];
    has tone: str;
    has original_text: str;
}

def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    result: Brief = analyze_feedback(text.strip());
    return root ++> Feedback(
        subject=result.subject,
        bullets=result.bullets,
        tone=result.tone.name.lower(),
        original_text=text.strip()
    );
}

def:protect list_feedback -> list[Feedback] {
    return [root -->][?:Feedback];
}
