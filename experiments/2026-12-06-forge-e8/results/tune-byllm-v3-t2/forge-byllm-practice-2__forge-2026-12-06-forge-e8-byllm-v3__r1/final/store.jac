import from jaclang.byllm.lib { Model }

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }
sem Tone.POSITIVE = "Guest is happy, satisfied, or complimentary.";
sem Tone.NEGATIVE = "Guest is unhappy, frustrated, angry, or complaining, even if polite.";
sem Tone.NEUTRAL = "Guest is purely factual or asking a straightforward question with no clear emotion.";

obj Triage {
    has title: str;
    has bullets: list[str];
    has tone: Tone;
}
sem Triage.title = "A short title naming the main topic or issue, five words or fewer.";
sem Triage.bullets = "Three bullet points with specific details from the message, not generic summaries.";

glob llm = Model(model_name="gpt-4o-mini");

def triage(message: str) -> Triage by llm();
sem triage = "Read a guest message and produce a triage summary.";
sem triage.message = "The full guest message.";

node Message {
    has original_text: str;
    has title: str;
    has bullets: list[str];
    has tone: str;
    has timestamp: int;
}

def:pub add_message(text: str) -> Message | None {
    if not text.strip() { return None; }
    result: Triage = triage(text.strip());
    ts: int = 0;
    return root ++> Message(
        original_text=text.strip(),
        title=result.title,
        bullets=result.bullets,
        tone=result.tone.name.lower(),
        timestamp=ts
    );
}

walker:pub ListMessages {
    has reports: list[Message] = [];
    can start with Root entry { visit [-->][?:Message]; }
    can each with Message entry { report here; }
}
