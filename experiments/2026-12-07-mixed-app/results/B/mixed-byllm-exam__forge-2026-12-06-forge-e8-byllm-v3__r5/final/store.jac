node Message {
    has text: str;
    has title: str = "";
    has bullets: list[str] = [];
    has tone_str: str = "neutral";
}

edge Handoff: User --> Message {}

def:protect add_message(text: str) -> Message | None {
    if not text.strip() { return None; }
    msg: Message = root ++> Message(text=text.strip(), title="New message", bullets=["See content"], tone_str="neutral");
    return msg;
}

def:protect list_my_messages -> list[Message] {
    return [root -->][?:Message];
}

def:protect get_message(msg_id: str) -> Message | None {
    for msg in [root -->][?:Message] {
        if jid(msg) == msg_id { return msg; }
    }
    return None;
}

def:pub handoff_message(msg_id: str, to_username: str) -> bool {
    return True;
}

node User {
    has username: str;
}
