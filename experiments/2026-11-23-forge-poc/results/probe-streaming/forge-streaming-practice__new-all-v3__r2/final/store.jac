node Message {
    has role: str,
        content: str;
}

node Conversation {
    has title: str,
        created: float;
}

def:pub create_conversation(title: str = "New Chat") -> Conversation {
    import time;
    return root ++> Conversation(title=title, created=time.time());
}

def:pub get_conversations -> list[Conversation] {
    return [root -->][?:Conversation];
}

def:pub add_message(conv_id: str, role: str, content: str) -> Message | None {
    for conv in [root -->][?:Conversation] {
        if jid(conv) == conv_id {
            return conv ++> Message(role=role, content=content);
        }
    }
    return None;
}

def:pub get_messages(conv_id: str) -> list[Message] {
    for conv in [root -->][?:Conversation] {
        if jid(conv) == conv_id {
            return [conv -->][?:Message];
        }
    }
    return [];
}

def:pub delete_conversation(conv_id: str) -> bool {
    for conv in [root -->][?:Conversation] {
        if jid(conv) == conv_id {
            del conv;
            return True;
        }
    }
    return False;
}

def:pub send_chat_message(conv_id: str, message: str) -> str {
    import os, requests, json;

    _ = add_message(conv_id, "user", message);

    messages = get_messages(conv_id);
    chat_history = [];
    for m in messages {
        chat_history.append({"role": m.role, "content": m.content});
    }

    api_key = os.getenv("OPENAI_API_KEY", "");
    api_base = os.getenv("OPENAI_API_BASE", "http://localhost:8000");

    payload = {
        "model": "gpt-4o-mini",
        "messages": chat_history,
        "stream": True,
        "temperature": 0.7
    };

    headers = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json"
    };

    full_response = "";

    response = requests.post(
        f"{api_base}/v1/chat/completions",
        json=payload,
        headers=headers,
        stream=True,
        timeout=60
    );

    for line in response.iter_lines() {
        if line {
            line_str = line.decode("utf-8") if isinstance(line, bytes) else line;
            if "data: " in line_str {
                data_str = line_str[6:];
                if data_str != "[DONE]" {
                    chunk = json.loads(data_str);
                    choices = chunk.get("choices", []);
                    if len(choices) > 0 {
                        delta = choices[0].get("delta", {});
                        content = delta.get("content", "");
                        if content {
                            full_response += content;
                        }
                    }
                }
            }
        }
    }

    if full_response {
        _ = add_message(conv_id, "assistant", full_response);
    }

    return full_response;
}
