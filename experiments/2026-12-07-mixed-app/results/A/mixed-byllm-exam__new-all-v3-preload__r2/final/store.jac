enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }
obj Analysis {
    has title: str;
    has key_points: list[str];
    has sentiment: Sentiment;
}

node Message {
    has text: str,
        created_at: int = 0,
        title: str = "",
        key_points: list[str] = [],
        sentiment: Sentiment = Sentiment.NEUTRAL,
        shared_with: list[str] = [];
}

def:protect analyze(text: str) -> Analysis by llm();
sem analyze = "Analyze a customer message to extract a title (max 10 words), key points as a list of 2-3 items, and sentiment (POSITIVE, NEGATIVE, or NEUTRAL).";
sem analyze.text = "The customer message text to analyze.";

def:protect add_message(text: str) -> Message | None {
    if not text.strip() { return None; }
    msg = Message(text=text.strip());
    return root ++> msg;
}

def:protect list_my_messages -> list[Message] {
    return [root -->][?:Message];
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

def:protect share_message(msg_id: str, username: str) -> bool {
    for m in [root -->][?:Message] {
        if jid(m) == msg_id {
            if username not in m.shared_with {
                m.shared_with.append(username);
            }
            return True;
        }
    }
    return False;
}

walker:protect GetSharedMessage {
    has msg_id: str = "",
        found: Message | None = None;

    can start with Root entry { visit [-->][?:Message]; }
    can each with Message entry {
        if jid(here) == self.msg_id {
            report here;
        }
    }
}

def:pub get_shared_message(owner_id: str, msg_id: str) -> Message | None {
    return None;
}
