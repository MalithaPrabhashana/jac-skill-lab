import from jaclang.byllm.lib { Model }

glob llm = Model(model_name="gpt-4o-mini");

enum Tone {
    POSITIVE,
    NEUTRAL,
    NEGATIVE
}

obj Brief {
    has title: str;
    has bullets: list[str];
    has tone: Tone;
}

sem Brief.title = "A short, specific title naming the actual topic, five words or fewer.";
sem Brief.bullets = "Three key points, each a specific detail from the text, not a generic summary.";
sem Brief.tone = "The customer's sentiment: POSITIVE if happy/satisfied, NEGATIVE if frustrated/angry, NEUTRAL if factual.";

def brief(text: str) -> Brief by llm(temperature=0.2);
sem brief = "Analyze a customer message and extract a brief title, three key points, and sentiment.";

node Message {
    has customer_text: str;
    has title: str;
    has bullets: list[str];
    has tone: str;
    has handed_to: str | None = None;
}

def:protect add_message(text: str) -> Message | None {
    if not text.strip() { return None; }
    b: Brief = brief(text.strip());
    return root ++> Message(
        customer_text=text.strip(),
        title=b.title,
        bullets=b.bullets,
        tone=b.tone.name.lower()
    );
}

def:protect list_messages -> list[Message] {
    return [root -->][?:Message];
}

def:protect hand_off_message(message_id: str, recipient_username: str) -> bool {
    if not recipient_username.strip() { return False; }
    for msg in [root -->][?:Message] {
        if jid(msg) == message_id {
            msg.handed_to = recipient_username.strip().lower();
            return True;
        }
    }
    return False;
}

walker:protect CollectMessages {
    has reports: list[Message] = [];

    can start with Root entry { visit [-->][?:Message]; }
    can each with Message entry { report here; }
}
