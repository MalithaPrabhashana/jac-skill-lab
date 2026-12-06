import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }
sem Sentiment.POSITIVE = "Guest sounds happy, satisfied, or complimentary.";
sem Sentiment.NEGATIVE = "Guest sounds frustrated, angry, or complaining.";
sem Sentiment.NEUTRAL = "Guest is factual or asking a straightforward question with no clear emotional tone.";

obj Brief {
    has title: str;
    has bullets: list[str];
    has sentiment: Sentiment;
}
sem Brief.title = "A short title summarizing the message topic in 5 words or less.";
sem Brief.bullets = "Three key points from the message, each one or two sentences. Extract specific details, not generic summaries.";
sem Brief.sentiment = "The overall emotional tone of the guest's message.";

node Message {
    has original_text: str;
    has title: str;
    has bullets: list[str];
    has sentiment: str;
}

glob llm = Model(model_name="gpt-4o-mini");

def triage(text: str) -> Brief by llm(temperature=0.3);
sem triage = "Analyze a guest message about a short-term rental and extract a title, key points, and sentiment.";
sem triage.text = "The guest's message text.";

def:protect add_message(text: str) -> Message | None {
    if not text.strip() { return None; }
    result: Brief = triage(text.strip());
    return root ++> Message(
        original_text=text.strip(),
        title=result.title,
        bullets=result.bullets,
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
