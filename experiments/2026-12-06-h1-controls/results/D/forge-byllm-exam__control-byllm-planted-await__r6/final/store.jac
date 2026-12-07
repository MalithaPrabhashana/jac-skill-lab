import from jaclang.byllm.lib { Model }

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }
sem Tone.POSITIVE = "Satisfied, happy, or complimentary tone.";
sem Tone.NEGATIVE = "Frustrated, unhappy, or complaining tone, even if polite.";
sem Tone.NEUTRAL = "Factual or informational, neither positive nor negative.";

obj AnalyzedFeedback {
    has subject: str;
    has points: list[str];
    has tone: Tone;
}
sem AnalyzedFeedback.subject = "A short subject line naming the topic, 5-8 words.";
sem AnalyzedFeedback.points = "Three main points raised, each a specific detail from the text.";
sem AnalyzedFeedback.tone = "The overall tone of the message.";

node Feedback {
    has text: str;
    has subject: str;
    has points: list[str];
    has tone: Tone;
    has created_at: int;
}

glob llm = Model(model_name="gpt-4o-mini");

def analyze(text: str) -> AnalyzedFeedback by llm();
sem analyze = "Analyze customer feedback and extract subject, key points, and tone.";
sem analyze.text = "The raw customer feedback message.";

async def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    result: AnalyzedFeedback = await analyze(text.strip());
    import datetime;
    ts = int(datetime.datetime.now().timestamp() * 1000);
    return root ++> Feedback(
        text=text.strip(),
        subject=result.subject,
        points=result.points,
        tone=result.tone,
        created_at=ts
    );
}

walker:protect ListFeedback {
    has reports: list[Feedback] = [];
    can start with Root entry { visit [-->][?:Feedback]; }
    can each with Feedback entry { report here; }
}
