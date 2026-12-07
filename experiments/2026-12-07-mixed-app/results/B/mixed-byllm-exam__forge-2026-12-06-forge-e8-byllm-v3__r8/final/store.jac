import from jaclang.byllm.lib { Model }

glob llm = Model(model_name="gpt-4o-mini");

node Message {
    has text: str,
        title: str,
        bullets: list[str],
        tone: str,
        owner: str,
        recipient: str | None = None;
}

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }

obj Brief {
    has title: str;
    has bullets: list[str];
    has tone: Tone;
}

sem Brief.title = "A short, specific title naming the actual topic, five words or fewer.";
sem Brief.bullets = "Three key points, each a specific detail from the text, not a generic summary.";
sem Brief = "Analyze a customer support message.";

def analyze_message(text: str) -> Brief by llm(temperature=0.2);
sem analyze_message = "Analyze a customer support message and provide a brief summary.";
sem analyze_message.text = "The customer message text.";

def:protect add_message(text: str, username: str) -> Message | None {
    if not text.strip() { return None; }
    result: Brief = analyze_message(text.strip());
    return root ++> Message(
        text=text.strip(),
        title=result.title,
        bullets=result.bullets,
        tone=result.tone.name.lower(),
        owner=username,
        recipient=None
    );
}

def:protect get_messages(username: str) -> list[Message] {
    messages: list[Message] = [];
    for m in [root -->][?:Message] {
        if m.owner == username or m.recipient == username {
            messages.append(m);
        }
    }
    return messages;
}

def:protect hand_off_message(message_id: str, to_username: str) -> bool {
    for m in [root -->][?:Message] {
        if jid(m) == message_id {
            m.recipient = to_username;
            return True;
        }
    }
    return False;
}
