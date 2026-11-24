"""Conversations and their messages, shared on the guest root (no accounts in this app)."""

node Chat {
    has title: str = "";
}

node Message {
    has role: str = "",
        text: str = "";
}

obj ChatSummary {
    has id: str = "",
        title: str = "";
}

obj MessageView {
    has role: str = "",
        text: str = "";
}

def find_chat(chat_id: str) -> Chat | None {
    for c in [root -->][?:Chat] {
        if jid(c) == chat_id {
            return c;
        }
    }
    return None;
}

def:pub new_chat() -> ChatSummary {
    n = len([root -->][?:Chat]) + 1;
    made = root ++> Chat(title=f"Chat {n}");
    return ChatSummary(id=jid(made), title=made.title);
}

def:pub list_chats() -> list[ChatSummary] {
    return [ChatSummary(id=jid(c), title=c.title) for c in [root -->][?:Chat]];
}

def:pub chat_messages(chat_id: str) -> list[MessageView] {
    c = find_chat(chat_id);
    if c is None {
        return [];
    }
    return [MessageView(role=m.role, text=m.text) for m in [c -->][?:Message]];
}

def:pub add_message(chat_id: str, role: str, text: str) -> bool {
    c = find_chat(chat_id);
    if c is None {
        return False;
    }
    c ++> Message(role=role, text=text);
    return True;
}
