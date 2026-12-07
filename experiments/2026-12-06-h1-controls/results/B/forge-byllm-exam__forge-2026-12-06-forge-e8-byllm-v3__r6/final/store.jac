import from jaclang.byllm.lib { Model }

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }
sem Tone.POSITIVE = "A positive or satisfied feeling.";
sem Tone.NEGATIVE = "A negative, frustrated, or unhappy feeling.";
sem Tone.NEUTRAL = "Factual, neither positive nor negative.";

obj Brief {
    has title: str;
    has points: list[str];
    has tone: Tone;
}
sem Brief.title = "A short subject line, 5 words or fewer, capturing the main topic.";
sem Brief.points = "Three key points from the feedback, each specific and concise.";

node Feedback {
    has title: str;
    has points: list[str];
    has tone: str;
}

glob llm = Model(model_name="gpt-4o-mini");

def analyze(text: str) -> Brief by llm(temperature=0.2);
sem analyze = "Analyze customer feedback and extract a title, three key points, and overall tone.";
sem analyze.text = "The customer feedback text to analyze.";

def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    result: Brief = analyze(text.strip());
    return root ++> Feedback(
        title=result.title,
        points=result.points,
        tone=result.tone.name.lower()
    );
}

def:protect list_feedback -> list[Feedback] {
    return [root -->][?:Feedback];
}
