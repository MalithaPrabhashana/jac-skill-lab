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
    has sentiment: Sentiment;
    has owner: str;
    has shared_with: list[str] = [];
}

def analyze_message(text: str) -> MessageAnalysis by llm();
sem analyze_message = "Analyze a customer message to extract a title, key points, and sentiment.";
sem analyze_message.text = "The customer message text.";

glob llm = Model(model_name="gpt-4o-mini");

def:protect add_message(text: str) -> Message | None {
    if not text.strip() { return None; }
    analysis: MessageAnalysis = analyze_message(text);
    msg: Message = Message(
        text=text.strip(),
        title=analysis.title,
        key_points=analysis.key_points,
        sentiment=analysis.sentiment,
        owner=""
    );
    return root ++> msg;
}

walker:protect ListOwnMessages {
    has reports: list[Message] = [];
    can start with Root entry { visit [-->][?:Message]; }
    can each with Message entry { report here; }
}

def:protect get_message(message_id: str) -> Message | None {
    for msg in [root -->][?:Message] {
        if jid(msg) == message_id {
            return msg;
        }
    }
    return None;
}

def:protect remove_message(message_id: str) -> bool {
    for msg in [root -->][?:Message] {
        if jid(msg) == message_id {
            del msg;
            return True;
        }
    }
    return False;
}

def:protect share_message(message_id: str, recipient: str) -> bool {
    for msg in [root -->][?:Message] {
        if jid(msg) == message_id {
            if recipient not in msg.shared_with {
                msg.shared_with.append(recipient);
            }
            return True;
        }
    }
    return False;
}
