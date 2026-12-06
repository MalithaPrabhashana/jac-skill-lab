import from jaclang.byllm.lib { Model }

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }

obj Brief {
    has title: str;
    has bullets: list[str];
    has tone: Tone;
}

node Message {
    has original_text: str;
    has title: str;
    has bullets: list[str];
    has tone: str;
    has created_at: int;
}

glob llm = Model(model_name="gpt-4o-mini");

def triage(text: str) -> Brief by llm(temperature=0.3);
sem triage = "Analyze a guest message about a short-term rental and produce a brief summary.";
sem triage.text = "The guest's message, which may contain a complaint, question, or request about their stay.";
sem Brief.title = "A concise title (5 words or fewer) that captures the main topic or issue.";
sem Brief.bullets = "Three key points from the message. Each should be a specific detail, not generic.";
sem Brief.tone = "POSITIVE if the guest sounds happy or satisfied, NEGATIVE if frustrated or unhappy, NEUTRAL if factual without clear emotion.";

def:pub triage_message(text: str) -> Brief {
    return triage(text);
}

def:protect add_message(original_text: str, title: str, bullets: list[str], tone: str) -> Message {
    return root ++> Message(
        original_text=original_text,
        title=title,
        bullets=bullets,
        tone=tone,
        created_at=0
    );
}

def:protect list_messages -> list[Message] {
    return [root -->][?:Message];
}

def:protect delete_message(msg_id: str) -> bool {
    for m in [root -->][?:Message] {
        if jid(m) == msg_id {
            del m;
            return True;
        }
    }
    return False;
}
