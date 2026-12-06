enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj TriageResult {
    has title: str;
    has points: list[str];
    has sentiment: Sentiment;
}

node Message {
    has text: str;
    has title: str;
    has points: list[str];
    has sentiment: Sentiment;
}

def triage(msg: str) -> TriageResult by llm(model="gpt-4o-mini");

sem triage = "You are a helpful assistant for vacation rental hosts. Analyze a guest message and return: a short title (max 7 words), key points (3-5 bullet points as a list of strings), and sentiment (POSITIVE, NEGATIVE, or NEUTRAL).";
sem triage.msg = "The guest message text to analyze.";

async def:pub add_message(text: str) -> Message | None {
    if not text.strip() { return None; }
    try {
        result = await triage(text);
        msg = root ++> Message(
            text=text.strip(),
            title=result.title,
            points=result.points,
            sentiment=result.sentiment
        );
        return msg;
    } except Exception as e {
        return None;
    }
}

def:pub list_messages -> list[Message] {
    return [root -->][?:Message];
}

def:pub get_message(msg_id: str) -> Message | None {
    for m in [root -->][?:Message] {
        if jid(m) == msg_id {
            return m;
        }
    }
    return None;
}

def:pub delete_message(msg_id: str) -> bool {
    for m in [root -->][?:Message] {
        if jid(m) == msg_id {
            del m;
            return True;
        }
    }
    return False;
}
