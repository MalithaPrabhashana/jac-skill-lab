import from jaclang.byllm.lib { Model }

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }

obj TriageResult {
    has title: str;
    has bullets: list[str];
    has tone: Tone;
}

node Message {
    has title: str;
    has bullets: list[str];
    has tone: str;
    has original: str;
    has created_at: int;
}

sem Tone.POSITIVE = "Guest is happy, satisfied, or complimentary.";
sem Tone.NEGATIVE = "Guest is upset, frustrated, or complaining.";
sem Tone.NEUTRAL = "Guest is factual or asking a straightforward question with no clear emotion.";

sem TriageResult.title = "A short, specific title about the topic, 5-8 words.";
sem TriageResult.bullets = "Three key points, each one specific detail from the message, not generic.";
sem TriageResult.tone = "The overall emotional tone: POSITIVE if satisfied, NEGATIVE if upset, NEUTRAL if factual.";

glob llm = Model(model_name="gpt-4o-mini");

def triage(message: str) -> TriageResult by llm(temperature=0.3);
sem triage = "Read a guest message about their rental stay and produce a triage analysis.";
sem triage.message = "The raw guest message text.";

def:protect add_message(text: str) -> Message | None {
    text = text.strip();
    if not text { return None; }
    result: TriageResult = triage(text);
    created_at: int = int(__import__("time").time());
    return root ++> Message(
        title=result.title,
        bullets=result.bullets,
        tone=result.tone.name.lower(),
        original=text,
        created_at=created_at
    );
}

def:protect list_messages -> list[Message] {
    return [root -->][?:Message];
}

def:protect remove_message(msg_id: str) -> bool {
    for m in [root -->][?:Message] {
        if jid(m) == msg_id {
            del m;
            return True;
        }
    }
    return False;
}
