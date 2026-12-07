enum Sentiment { POSITIVE, NEUTRAL, NEGATIVE }

obj MessageAnalysis {
    has title: str;
    has key_points: list[str];
    has sentiment: Sentiment;
}

node Message {
    has text: str;
    has title: str = "";
    has key_points: list[str] = [];
    has sentiment: Sentiment = Sentiment.NEUTRAL;
    has handoff_to: str | None = None;
}

def:protect add_message(text: str) -> Message | None {
    if not text.strip() { return None; }
    msg: Message = Message(text=text.strip());
    root ++> msg;
    return msg;
}

def:protect list_messages -> list[Message] {
    return [root -->][?:Message];
}

def:protect get_message(text_id: str) -> Message | None {
    for msg in [root -->][?:Message] {
        if msg.text == text_id { return msg; }
    }
    return None;
}

def:protect handoff_message(text_id: str, to_username: str) -> bool {
    for msg in [root -->][?:Message] {
        if msg.text == text_id {
            msg.handoff_to = to_username;
            return True;
        }
    }
    return False;
}


walker:protect ListSharedMessages {
    has reports: list[Message] = [];

    can start with Root entry {
        visit [root -->][?:Message];
    }

    can each with Message entry {
        if here.handoff_to and here.handoff_to == "current_user_placeholder" {
            report here;
        }
    }
}
