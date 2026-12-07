import from jaclang.byllm.lib { Model }

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }

obj MessageAnalysis {
    has title: str;
    has key_points: list[str];
    has tone: Tone;
}

sem MessageAnalysis.title = "A short, specific title naming the topic, five words or fewer.";
sem MessageAnalysis.key_points = "Three to five key points, specific details from the message.";
sem MessageAnalysis.tone = "Whether the customer sounds positive, negative, or neutral.";

glob llm = Model(model_name="gpt-4o-mini");

def analyze_message(text: str) -> MessageAnalysis by llm(temperature=0.2);
sem analyze_message = "Analyze a customer message for title, key points, and tone.";
sem analyze_message.text = "The customer message to analyze.";

node Message {
    has text: str;
    has title: str;
    has key_points: list[str];
    has tone: str;
}

node SharedMessageRef {
    has message_id: str;
    has sender_username: str;
    has recipient_username: str;
    has title: str;
    has key_points: list[str];
    has tone: str;
    has text: str;
}

def:protect add_message(text: str) -> Message | None {
    if not text.strip() { return None; }
    analysis = analyze_message(text.strip());
    msg = root ++> Message(
        text=text.strip(),
        title=analysis.title,
        key_points=analysis.key_points,
        tone=analysis.tone.name.lower()
    );
    return msg;
}

def:protect list_my_messages -> list[Message] {
    return [root -->][?:Message];
}

def:pub share_message_with(sender_username: str, message_id: str, recipient_username: str, title: str, key_points: list[str], tone: str, text: str) -> bool {
    if recipient_username.strip() == "" { return False; }
    root ++> SharedMessageRef(
        message_id=message_id,
        sender_username=sender_username,
        recipient_username=recipient_username,
        title=title,
        key_points=key_points,
        tone=tone,
        text=text
    );
    return True;
}

def:pub get_shared_messages_for_user(username: str) -> list[SharedMessageRef] {
    result: list[SharedMessageRef] = [];
    for ref in [root -->][?:SharedMessageRef] {
        if ref.recipient_username == username {
            result.append(ref);
        }
    }
    return result;
}
