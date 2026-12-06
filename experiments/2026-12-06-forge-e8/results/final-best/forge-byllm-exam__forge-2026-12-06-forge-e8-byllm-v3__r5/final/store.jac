import from jaclang.byllm.lib { Model }

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }

obj FeedbackAnalysis {
    has subject: str;
    has points: list[str];
    has tone: Tone;
}

sem FeedbackAnalysis.subject = "A concise subject line (5-10 words) capturing the main topic.";
sem FeedbackAnalysis.points = "3-5 key points, each a specific detail the customer mentioned.";
sem FeedbackAnalysis.tone = "The overall tone: positive if satisfied, negative if frustrated, neutral if factual.";

node Feedback {
    has text: str;
    has subject: str;
    has points: list[str];
    has tone: str;
}

glob llm = Model(model_name="gpt-4o-mini");

def analyze_feedback(text: str) -> FeedbackAnalysis by llm();
sem analyze_feedback = "Extract subject line, key points, and tone from customer feedback.";
sem analyze_feedback.text = "Customer feedback message.";

def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    analysis: FeedbackAnalysis = analyze_feedback(text.strip());
    return root ++> Feedback(
        text=text.strip(),
        subject=analysis.subject,
        points=analysis.points,
        tone=analysis.tone.name.lower()
    );
}

def:protect list_feedback() -> list[Feedback] {
    return [root -->][?:Feedback];
}
