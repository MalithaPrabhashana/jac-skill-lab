import from jaclang.byllm.lib { Model }

node SharedInbox {
    has initialized: bool = False;
}

node Message {
    has owner: str;
    has text: str;
    has title: str;
    has bullets: list[str];
    has tone: str;
    has shared_with: list[str] = [];
}

edge Has: SharedInbox --> Message {}

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }
sem Tone.POSITIVE = "The customer sounds happy, satisfied, or pleased.";
sem Tone.NEGATIVE = "The customer sounds frustrated, angry, or upset.";
sem Tone.NEUTRAL = "The customer sounds factual and professional with no clear emotion.";

obj MessageBrief {
    has title: str;
    has bullets: list[str];
    has tone: Tone;
}
sem MessageBrief.title = "A short, specific title naming the actual topic or issue, 5 words or fewer.";
sem MessageBrief.bullets = "Three key points, each a specific detail from the message, not a generic summary.";

glob llm = Model(model_name="gpt-4o-mini");

def analyze_message(text: str) -> MessageBrief by llm(temperature=0.2);
sem analyze_message = "Analyze a customer message and extract the topic, key points, and emotional tone.";
sem analyze_message.text = "The customer message to analyze.";

def get_or_create_inbox -> SharedInbox {
    inboxes: list[SharedInbox] = [root -->][?:SharedInbox];
    if len(inboxes) == 0 {
        inbox = SharedInbox();
        root ++> inbox;
        return inbox;
    }
    return inboxes[0];
}

def:pub add_message(owner: str, text: str) -> Message | None {
    if not text.strip() { return None; }
    result: MessageBrief = analyze_message(text.strip());
    msg = Message(
        owner=owner,
        text=text.strip(),
        title=result.title,
        bullets=result.bullets,
        tone=result.tone.name.lower()
    );
    inbox = get_or_create_inbox();
    inbox +>:Has:+> msg;
    return msg;
}

def:pub list_messages(username: str) -> list[Message] {
    inbox = get_or_create_inbox();
    messages: list[Message] = [inbox ->:Has:->];
    result: list[Message] = [];
    for msg in messages {
        if msg.owner == username or username in msg.shared_with {
            result.append(msg);
        }
    }
    return result;
}

def:pub share_message(message_id: str, with_username: str) -> bool {
    inbox = get_or_create_inbox();
    messages: list[Message] = [inbox ->:Has:->];
    for msg in messages {
        if jid(msg) == message_id {
            if with_username not in msg.shared_with {
                msg.shared_with.append(with_username);
            }
            return True;
        }
    }
    return False;
}

def:pub delete_message(message_id: str, owner: str) -> bool {
    inbox = get_or_create_inbox();
    messages: list[Message] = [inbox ->:Has:->];
    for msg in messages {
        if jid(msg) == message_id and msg.owner == owner {
            del msg;
            return True;
        }
    }
    return False;
}

def:pub get_message(message_id: str) -> Message | None {
    inbox = get_or_create_inbox();
    messages: list[Message] = [inbox ->:Has:->];
    for msg in messages {
        if jid(msg) == message_id {
            return msg;
        }
    }
    return None;
}
