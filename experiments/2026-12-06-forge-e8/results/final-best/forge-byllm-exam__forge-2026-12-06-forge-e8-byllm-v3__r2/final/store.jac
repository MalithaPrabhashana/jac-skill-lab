import from jaclang.byllm.lib { Model }

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }
sem Tone.POSITIVE = "A good or satisfied feeling, even if the text is subtle.";
sem Tone.NEGATIVE = "A bad or frustrated feeling, even if the text uses no negative words.";
sem Tone.NEUTRAL = "Purely factual, with no clear positive or negative feeling.";

obj Brief {
    has subject: str;
    has bullets: list[str];
    has tone: Tone;
}
sem Brief.subject = "A short, specific subject line, 5-10 words.";
sem Brief.bullets = "Three key points from the feedback, each specific and actionable.";

glob llm = Model(model_name="gpt-4o-mini");

def analyze(text: str) -> Brief by llm(temperature=0.2);
sem analyze = "Analyze customer feedback and extract subject, key points, and sentiment.";
sem analyze.text = "The customer feedback text.";

node Feedback {
    has subject: str;
    has bullets: list[str];
    has tone: str;
}

def:protect add_feedback(text: str) -> Feedback {
    result: Brief = analyze(text.strip());
    return root ++> Feedback(
        subject=result.subject,
        bullets=result.bullets,
        tone=result.tone.name.lower()
    );
}

walker:protect ListFeedback {
    has reports: list[Feedback] = [];
    can start with Root entry { visit [-->][?:Feedback]; }
    can each with Feedback entry { report here; }
}
