import from jaclang.byllm.lib { Model, OutputConversionError }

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
    has sentiment: Sentiment;
    has created_at: int;
}

glob llm = Model(model_name="gpt-4o-mini");

def triage_message(text: str) -> TriageResult by llm();
sem triage_message = "Analyze a guest message about a rental property. Extract the title (short summary), key points (main issues/requests), and overall sentiment.";
sem triage_message.text = "The guest's message text.";

async def:protect add_message(text: str) -> Message | None {
    if not text.strip() { return None; }
    res: TriageResult | None = None;
    res = await triage_message(text);
    if res is None { return None; }

    import time;
    msg = root ++> Message(
        original_text=text.strip(),
        title=res.title,
        key_points=res.key_points,
        sentiment=res.sentiment,
        created_at=int(time.time())
    );
    return msg;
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
