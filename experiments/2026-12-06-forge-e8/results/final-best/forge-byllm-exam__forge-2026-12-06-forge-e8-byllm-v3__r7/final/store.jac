import from jaclang.byllm.lib { Model }

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }
sem Tone.POSITIVE = "A good or satisfied feeling, even if the text is not enthusiastic.";
sem Tone.NEGATIVE = "A bad or frustrated feeling, even if the text is calm in tone.";
sem Tone.NEUTRAL = "Purely factual, with no clear positive or negative feeling.";

obj Analysis {
    has subject: str;
    has points: list[str];
    has tone: Tone;
}
sem Analysis.subject = "A concise subject line, under 10 words, naming the main topic.";
sem Analysis.points = "Two to four key points raised in the feedback, each specific and brief.";

glob llm = Model(model_name="gpt-4o-mini");

def analyze_feedback(text: str) -> Analysis by llm(temperature=0.2);
sem analyze_feedback = "Read customer feedback and produce a subject line, key points, and overall tone.";
sem analyze_feedback.text = "The customer feedback text to analyze.";

node Feedback {
    has subject: str;
    has points: list[str];
    has tone: str;
    has original: str;
    has created: float;
}

def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    analysis: Analysis = analyze_feedback(text.strip());
    return root ++> Feedback(
        subject=analysis.subject,
        points=analysis.points,
        tone=analysis.tone.name.lower(),
        original=text.strip(),
        created=0.0
    );
}

walker:protect ListFeedback {
    has reports: list[Feedback] = [];
    can start with Root entry { visit [-->][?:Feedback]; }
    can each with Feedback entry { report here; }
}
