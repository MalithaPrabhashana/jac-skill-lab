import from typing { Generator }

node Conversation {
    has name: str = "New Chat",
        created_at: float = 0.0;
}

node Message {
    has role: str,
        content: str;
}

glob reply_llm = Model(model_name="gpt-4o-mini");

def:pub create_conversation -> Conversation {
    return root ++> Conversation();
}

def:pub list_conversations -> list[Conversation] {
    return [root -->][?:Conversation];
}

def:pub get_conversation(conv_id: str) -> Conversation | None {
    for c in [root -->][?:Conversation] {
        if jid(c) == conv_id {
            return c;
        }
    }
    return None;
}

def:pub list_messages(conv_id: str) -> list[Message] {
    c = get_conversation(conv_id);
    if c is None { return []; }
    return [c -->][?:Message];
}

def:pub add_message(conv_id: str, role: str, content: str) -> Message | None {
    c = get_conversation(conv_id);
    if c is None { return None; }
    return c ++> Message(role=role, content=content);
}

def generate_reply(messages: list[dict[str, str]]) -> str by reply_llm(
    system_prompt="You are a helpful assistant.",
    messages=messages
);
sem generate_reply = "Generate a reply based on the conversation history.";
sem generate_reply.messages = "List of messages with role and content.";

def:pub ask(conv_id: str, question: str) -> None {
    c = get_conversation(conv_id);
    if c is None { return; }

    add_message(conv_id, "user", question);

    messages = [];
    for m in list_messages(conv_id) {
        messages.append({
            "role": m.role,
            "content": m.content
        });
    }

    def stream -> Generator[str, None, None] {
        full = generate_reply(messages);
        for w in full.split(" ") {
            yield w + " ";
        }
    }
    report stream();
}

def:pub save_assistant_message(conv_id: str, content: str) -> Message | None {
    return add_message(conv_id, "assistant", content);
}
