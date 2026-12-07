import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj MessageAnalysis {
    has title: str;
    has key_points: list[str];
    has sentiment: Sentiment;
}

node Message {
    has text: str;
    has title: str;
    has key_points: list[str];
    has sentiment: str;
    has owner: str;
    has created_at: int = 0;
    has shared_with: list[str] = [];
}

glob llm = Model(model_name="gpt-4o-mini");

def:pub analyze_message(text: str) -> MessageAnalysis by llm();
sem analyze_message = "Analyze a customer message. Extract a short title (under 10 words), list 2-3 key points, and determine sentiment.";
sem analyze_message.text = "The customer message to analyze.";

async def:protect add_message(text: str, username: str) -> Message | None {
    if not text.strip() { return None; }

    analysis: MessageAnalysis | None = None;
    analysis = await analyze_message(text);

    msg = root ++> Message(
        text=text.strip(),
        title=analysis.title,
        key_points=analysis.key_points,
        sentiment=analysis.sentiment.name,
        owner=username,
        created_at=1000000000 + len([root -->][?:Message])
    );
    return msg;
}

def:protect get_user_messages(username: str) -> list[Message] {
    result: list[Message] = [];
    for m in [root -->][?:Message] {
        if m.owner == username or username in m.shared_with {
            result.append(m);
        }
    }
    return result;
}

def:protect get_message(message_id: str, username: str) -> Message | None {
    for m in [root -->][?:Message] {
        if jid(m) == message_id and (m.owner == username or username in m.shared_with) {
            return m;
        }
    }
    return None;
}

def:protect share_message(message_id: str, username: str, target_username: str) -> bool {
    msg: Message | None = None;
    msg = get_message(message_id, username);
    if msg is None or msg.owner != username { return False; }

    if target_username not in msg.shared_with {
        msg.shared_with.append(target_username);
    }
    return True;
}
