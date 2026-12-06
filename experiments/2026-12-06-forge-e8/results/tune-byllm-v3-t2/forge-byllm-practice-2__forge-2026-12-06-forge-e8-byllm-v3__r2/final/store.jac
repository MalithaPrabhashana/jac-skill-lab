import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj TriageResult {
    has title: str;
    has bullets: list[str];
    has sentiment: Sentiment;
}

node Message {
    has title: str;
    has bullets: list[str];
    has sentiment: str;
    has raw_text: str;
}

sem TriageResult.title = "A short, specific title naming the main issue or topic, 5 words or fewer.";
sem TriageResult.bullets = "Three key points from the message, each a specific detail not generic summary.";
sem TriageResult.sentiment = "The overall tone: POSITIVE if satisfied, NEGATIVE if upset or complaining, NEUTRAL if factual/informational.";

glob llm = Model(model_name="gpt-4o-mini");

def triage(text: str) -> TriageResult by llm(temperature=0.2);
sem triage = "Analyze a guest message and extract title, key points, and sentiment.";
sem triage.text = "The raw guest message text.";

def:protect add_message(text: str) -> Message | None {
    if not text.strip() { return None; }
    result: TriageResult = triage(text.strip());
    return root ++> Message(
        title=result.title,
        bullets=result.bullets,
        sentiment=result.sentiment.name.lower(),
        raw_text=text.strip()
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
