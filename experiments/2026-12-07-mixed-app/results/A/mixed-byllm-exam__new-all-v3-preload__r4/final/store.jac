enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj MessageAnalysis {
    has title: str;
    has key_points: list[str];
    has sentiment: Sentiment;
}

node Message {
    has text: str;
    has analysis: MessageAnalysis | None = None;
}

node Share {
    has sender: str;
    has recipient: str;
    has message_text: str;
    has analysis: MessageAnalysis | None = None;
}

def:protect add_message(text: str) -> Message | None {
    if not text.strip() { return None; }
    return root ++> Message(text=text.strip());
}

def:protect list_messages -> list[Message] {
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

def:protect share_message(msg_id: str, recipient: str, current_user: str) -> bool {
    for m in [root -->][?:Message] {
        if jid(m) == msg_id {
            root ++> Share(sender=current_user, recipient=recipient, message_text=m.text, analysis=m.analysis);
            return True;
        }
    }
    return False;
}

def:protect get_shared_messages(current_user: str) -> list[Share] {
    shares = [];
    for s in [root -->][?:Share] {
        if s.recipient == current_user {
            shares.append(s);
        }
    }
    return shares;
}

async def:pub analyze_and_update_message(msg_id: str, text: str) -> MessageAnalysis | None {
    return None;
}

def:pub list_all_usernames -> list[str] {
    return [];
}
