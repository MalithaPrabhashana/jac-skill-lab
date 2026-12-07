node Message {
    has text: str;
    has title: str;
    has bullets: list[str];
    has tone: str;
    has owner: str;
    has assigned_to: str | None = None;
}

def:pub add_message(owner: str, text: str) -> Message | None {
    if not text.strip() { return None; }

    msg = Message(
        text=text.strip(),
        title="Message",
        bullets=["See full message for details"],
        tone="neutral",
        owner=owner
    );
    return root ++> msg;
}

def:pub list_messages(owner: str) -> list[Message] {
    result: list[Message] = [];
    for msg in [root -->][?:Message] {
        if msg.owner == owner {
            result.append(msg);
        }
    }
    return result;
}

def:pub get_message(msg_id: str) -> Message | None {
    for m in [root -->][?:Message] {
        if jid(m) == msg_id {
            return m;
        }
    }
    return None;
}

def:pub assign_message(msg_id: str, username: str) -> bool {
    for m in [root -->][?:Message] {
        if jid(m) == msg_id {
            m.assigned_to = username;
            return True;
        }
    }
    return False;
}

def:pub get_assigned_messages(username: str) -> list[Message] {
    result: list[Message] = [];
    for msg in [root -->][?:Message] {
        if msg.assigned_to == username {
            result.append(msg);
        }
    }
    return result;
}
