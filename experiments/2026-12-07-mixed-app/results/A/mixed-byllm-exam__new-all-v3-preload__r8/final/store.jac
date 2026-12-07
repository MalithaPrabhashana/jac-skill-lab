import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj MessageAnalysis {
    has title: str;
    has key_points: list[str];
    has sentiment: Sentiment;
}

node Message {
    has text: str,
        title: str = "",
        key_points: list[str] = [],
        sentiment: str = "",
        shared_from: str | None = None;
}

glob llm = Model(model_name="gpt-4o-mini");

def analyze_message(text: str) -> MessageAnalysis by llm();
sem analyze_message = "Analyze a customer message: extract a short title (5-10 words), 2-3 bullet-point key points, and classify sentiment as POSITIVE, NEGATIVE, or NEUTRAL.";
sem analyze_message.text = "The customer's message text to analyze.";

async def:protect add_message(text: str) -> Message | None {
    if not text.strip() { return None; }
    msg = root ++> Message(text=text.strip());
    analysis: MessageAnalysis | None = None;
    analysis = await analyze_message(text);
    if analysis {
        msg.title = analysis.title;
        msg.key_points = analysis.key_points;
        msg.sentiment = analysis.sentiment.name;
    }
    return msg;
}

def:protect list_messages -> list[Message] {
    return [root -->][?:Message];
}

def:protect get_message(msg_id: str) -> Message | None {
    for m in [root -->][?:Message] {
        if jid(m) == msg_id {
            return m;
        }
    }
    return None;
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

def:protect share_message(msg_id: str, target_username: str) -> bool {
    for m in [root -->][?:Message] {
        if jid(m) == msg_id {
            root ++> Message(
                text=m.text,
                title=m.title,
                key_points=m.key_points,
                sentiment=m.sentiment,
                shared_from=target_username
            );
            return True;
        }
    }
    return False;
}
