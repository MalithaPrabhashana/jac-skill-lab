node Message {
    has role: str,
        content: str;
}

node Conversation {
    has title: str = "New Chat";
}

def:pub create_conversation() -> str {
    c = root ++> Conversation();
    return jid(c);
}

def:pub list_conversations() -> list[Conversation] {
    return [root -->][?:Conversation];
}

def:pub delete_conversation(id: str) -> bool {
    for c in [root -->][?:Conversation] {
        if jid(c) == id {
            del c;
            return True;
        }
    }
    return False;
}

def:pub add_message(conversation_id: str, role: str, content: str) -> str {
    for c in [root -->][?:Conversation] {
        if jid(c) == conversation_id {
            msg = c ++> Message(role=role, content=content);
            return jid(msg);
        }
    }
    return "";
}

def:pub get_messages(conversation_id: str) -> list[Message] {
    for c in [root -->][?:Conversation] {
        if jid(c) == conversation_id {
            return [c -->][?:Message];
        }
    }
    return [];
}
