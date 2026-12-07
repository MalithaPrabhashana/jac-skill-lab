import from jaclang.byllm.lib { Model }

node Message {
    has text: str;
    has title: str;
    has bullets: list[str];
    has tone: str;
    has owner: str;
    has shared_with: list[str] = [];
}

glob llm = Model(model_name="gpt-4o-mini");

obj Analysis {
    has title: str;
    has bullets: list[str];
    has tone: str;
}
sem Analysis.title = "A short, specific title of the message topic, five words or fewer.";
sem Analysis.bullets = "Three to five key points or facts from the message, as a list of concise phrases.";
sem Analysis.tone = "The sentiment as one word: 'positive', 'negative', or 'neutral'.";

def analyze_message(text: str) -> Analysis by llm(temperature=0.3);
sem analyze_message = "Extract a title, key points, and tone from a customer message.";
sem analyze_message.text = "The customer message text.";

def:pub add_message(owner: str, text: str) -> Message | None {
    if not text.strip() { return None; }
    analyzed: Analysis = analyze_message(text.strip());
    return root ++> Message(
        text=text.strip(),
        title=analyzed.title,
        bullets=analyzed.bullets,
        tone=analyzed.tone,
        owner=owner
    );
}

def:pub get_my_messages(username: str) -> list[Message] {
    messages = [root -->][?:Message];
    return [m for m in messages if m.owner == username or username in m.shared_with];
}

def:pub share_message(message_id: str, owner: str, recipient: str) -> bool {
    for m in [root -->][?:Message] {
        if jid(m) == message_id and m.owner == owner {
            if recipient not in m.shared_with {
                m.shared_with.append(recipient);
            }
            return True;
        }
    }
    return False;
}

def:pub remove_message(message_id: str, owner: str) -> bool {
    for m in [root -->][?:Message] {
        if jid(m) == message_id and m.owner == owner {
            del m;
            return True;
        }
    }
    return False;
}
