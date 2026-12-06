import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj TriageResult {
    has title: str;
    has key_points: list[str];
    has sentiment: Sentiment;
}

node Message {
    has original_text: str;
    has title: str;
    has key_points: list[str];
    has sentiment: str;
}

glob llm = Model(model_name="gpt-4o-mini");

def:protect triage_message(text: str) -> TriageResult by llm();
sem triage_message = "Analyze a guest message about short-term rental check-in, complaints, or requests. Extract the main topic, key issues, and guest sentiment.";
sem triage_message.text = "The guest's message text.";
sem TriageResult.title = "Short title of the main topic (5 words or fewer).";
sem TriageResult.key_points = "Three key points or issues from the message, as specific details.";
sem TriageResult.sentiment = "Overall guest sentiment about the situation.";

def:protect add_message(text: str) -> Message | None {
    if not text.strip() { return None; }
    result: TriageResult = triage_message(text.strip());
    return root ++> Message(
        original_text=text.strip(),
        title=result.title,
        key_points=result.key_points,
        sentiment=result.sentiment.name.lower()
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
