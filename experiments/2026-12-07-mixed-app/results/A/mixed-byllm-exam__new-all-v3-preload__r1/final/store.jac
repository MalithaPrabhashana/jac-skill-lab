import from jaclang.byllm.lib { MockLLM, OutputConversionError }

node Message {
    has text: str,
        title: str,
        key_points: list[str],
        sentiment: str,
        owner: str,
        assigned_to: str | None = None,
        created_at: int = 0;
}

obj Analysis {
    has title: str,
        key_points: list[str],
        sentiment: str;
}

glob llm = MockLLM(outputs=[
    Analysis(
        title="Demo Title",
        key_points=["Point 1", "Point 2"],
        sentiment="neutral"
    ) for _ in range(100)
]);

def analyze_message(text: str) -> Analysis by llm();
sem analyze_message = "Analyze a customer message. Extract a short title (under 10 words), 2-3 key points, and sentiment.";
sem analyze_message.text = "The customer message to analyze.";

def:pub save_message(text: str, owner: str) -> Message | None {
    if not text.strip() { return None; }
    analysis = analyze_message(text);
    msg = root ++> Message(
        text=text.strip(),
        title=analysis.title,
        key_points=analysis.key_points,
        sentiment=analysis.sentiment,
        owner=owner
    );
    return msg;
}

def:pub list_my_messages(username: str) -> list[Message] {
    messages: list[Message] = [];
    for msg in [root -->][?:Message] {
        if msg.owner == username or msg.assigned_to == username {
            messages.append(msg);
        }
    }
    return messages;
}

def:pub get_message(msg_id: str, username: str) -> Message | None {
    for msg in [root -->][?:Message] {
        if jid(msg) == msg_id {
            if msg.owner == username or msg.assigned_to == username {
                return msg;
            }
        }
    }
    return None;
}

def:pub assign_message(msg_id: str, assign_to: str, owner: str) -> bool {
    for msg in [root -->][?:Message] {
        if jid(msg) == msg_id and msg.owner == owner {
            msg.assigned_to = assign_to;
            return True;
        }
    }
    return False;
}
