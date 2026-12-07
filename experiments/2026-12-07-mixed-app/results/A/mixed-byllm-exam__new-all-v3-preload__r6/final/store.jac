import from jaclang.byllm.lib { Model, OutputConversionError }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj MessageAnalysis {
    has title: str;
    has key_points: str;
    has sentiment: Sentiment;
}

node Message {
    has text: str;
    has title: str;
    has key_points: str;
    has sentiment: str;
    has assigned_to: str | None = None;
}

glob llm = Model(model_name="gpt-4o-mini");

def analyze_message(text: str) -> MessageAnalysis by llm();
sem analyze_message = "Analyze a customer message. Generate a short title (max 10 words), extract 2-3 key points as a comma-separated string, and determine sentiment.";
sem analyze_message.text = "The customer message to analyze.";

async def:protect add_message(text: str) -> Message | None {
    if not text.strip() { return None; }
    try {
        analysis: MessageAnalysis = analyze_message(text.strip());
        m = root ++> Message(
            text=text.strip(),
            title=analysis.title,
            key_points=analysis.key_points,
            sentiment=str(analysis.sentiment).split(".")[-1].lower()
        );
        return m;
    } except OutputConversionError {
        return None;
    }
}

def:protect list_messages -> list[Message] {
    messages: list[Message] = [root -->][?:Message];
    return messages;
}

def:protect list_assigned_to_me(username: str) -> list[Message] {
    messages: list[Message] = [];
    for m in [root -->][?:Message] {
        if m.assigned_to == username {
            messages.append(m);
        }
    }
    return messages;
}

def:protect get_message(msg_id: str) -> Message | None {
    for m in [root -->][?:Message] {
        if jid(m) == msg_id {
            return m;
        }
    }
    return None;
}

def:protect assign_message(msg_id: str, username: str) -> bool {
    for m in [root -->][?:Message] {
        if jid(m) == msg_id {
            m.assigned_to = username;
            return True;
        }
    }
    return False;
}

def:protect unassign_message(msg_id: str) -> bool {
    for m in [root -->][?:Message] {
        if jid(m) == msg_id {
            m.assigned_to = None;
            return True;
        }
    }
    return False;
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

walker:protect ListAllMessages {
    has reports: list[Message] = [];
    can start with Root entry { visit [-->][?:Message]; }
    can each with Message entry { report here; }
}
