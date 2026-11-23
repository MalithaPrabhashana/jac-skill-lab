import from typing { Generator }

node Message {
    has role: str,
        text: str;
}

node Chat {
    has name: str;
}

glob reply_llm = Model(model_name="gpt-4o-mini");

def:pub create_chat(name: str) -> Chat | None {
    if not name.strip() { return None; }
    c = Chat(name=name.strip());
    root ++> c;
    return c;
}

def:pub list_chats -> list[Chat] {
    return [root -->][?:Chat];
}

def:pub get_chat(chat_id: str) -> Chat | None {
    for c in [root -->][?:Chat] {
        if jid(c) == chat_id { return c; }
    }
    return None;
}

def:pub get_messages(chat_id: str) -> list[Message] {
    c = get_chat(chat_id);
    if c is None { return []; }
    return [c -->][?:Message];
}

def:pub add_message(chat_id: str, role: str, text: str) -> Message | None {
    c = get_chat(chat_id);
    if c is None or not text.strip() { return None; }
    m = Message(role=role, text=text.strip());
    c ++> m;
    return m;
}

def:priv generate_reply(msgs: list[dict[str, str]]) -> str by reply_llm(
    system_prompt="You are a helpful assistant. Keep responses concise.",
    messages=msgs
);

def:pub ask(chat_id: str, question: str) -> None {
    if not question.strip() { return; }
    add_message(chat_id, "user", question);

    messages = get_messages(chat_id);
    formatted = [
        {"role": m.role, "content": m.text}
        for m in messages
    ];

    def stream -> Generator[str, None, None] {
        full = generate_reply(formatted);
        for w in full.split(" ") {
            yield w + " ";
        }
    }
    report stream();
}

def:pub save_message(chat_id: str, role: str, text: str) {
    add_message(chat_id, role, text);
}

def:pub delete_chat(chat_id: str) -> bool {
    c = get_chat(chat_id);
    if c is not None {
        del c;
        return True;
    }
    return False;
}
