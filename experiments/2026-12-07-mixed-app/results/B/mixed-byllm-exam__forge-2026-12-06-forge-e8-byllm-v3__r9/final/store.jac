import from jaclang.byllm.lib { Model }

node Message {
    has text: str;
    has title: str = "";
    has key_points: list[str] = [];
    has tone: str = "";
    has shared_with: list[str] = [];
}

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }

obj Analysis {
    has title: str;
    has key_points: list[str];
    has tone: Tone;
}

glob llm = Model(model_name="gpt-4o-mini");

def analyze(text: str) -> Analysis by llm();
sem analyze = "Analyze a customer message to extract a brief title, key points, and sentiment.";
sem analyze.text = "The customer message to analyze.";
sem Analysis.title = "Brief title summarizing the message, 5 words or fewer.";
sem Analysis.key_points = "Three specific key points from the message.";
sem Analysis.tone = "Whether customer sounds positive, negative, or neutral.";

def:protect add_message(text: str) -> Message | None {
    if not text.strip() { return None; }
    result: Analysis = analyze(text.strip());
    return root ++> Message(
        text=text.strip(),
        title=result.title,
        key_points=result.key_points,
        tone=result.tone.name.lower()
    );
}

def:protect list_messages -> list[Message] {
    return [root -->][?:Message];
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

def:protect share_message(message_id: str, username: str) -> bool {
    for msg in [root -->][?:Message] {
        if jid(msg) == message_id {
            if username not in msg.shared_with {
                msg.shared_with.append(username);
            }
            return True;
        }
    }
    return False;
}

walker:protect MyMessages {
    has reports: list[Message] = [];
    can start with Root entry { visit [-->][?:Message]; }
    can each with Message entry { report here; }
}
