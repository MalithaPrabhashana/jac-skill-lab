node Message {
    has role: str,
        content: str;
}

node Conversation {
    has title: str;
}

def:pub create_conversation(title: str) -> Conversation | None {
    if not title.strip() { return None; }
    return root ++> Conversation(title=title.strip());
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

def:pub add_message(conv_id: str, role: str, content: str) -> Message | None {
    c = get_conversation(conv_id);
    if c is None { return None; }
    m = c ++> Message(role=role, content=content);
    return m;
}

def:pub get_messages(conv_id: str) -> list[Message] {
    c = get_conversation(conv_id);
    if c is None { return []; }
    if c {
        return [c -->][?:Message];
    }
    return [];
}

def:pub call_llm(messages: list[dict[str, any]]) -> str {
    import json;
    import urllib.request;
    import urllib.error;
    import os;

    api_key = os.environ.get("OPENAI_API_KEY", "");
    base_url = os.environ.get("OPENAI_API_BASE", "http://jsl-llm:8080/v1");

    if not base_url.endswith("/v1") {
        base_url = base_url + "/v1";
    }

    request_data = {
        "model": "gpt-4o-mini",
        "messages": messages,
        "temperature": 0.7,
        "max_tokens": 500
    };

    try {
        request_body = json.dumps(request_data).encode('utf-8');
        url = base_url + "/chat/completions" if base_url.endswith("/v1") else base_url.rstrip("/") + "/chat/completions";
        request_obj = urllib.request.Request(
            url,
            data=request_body,
            headers={
                "Content-Type": "application/json",
                "Authorization": f"Bearer {api_key}"
            }
        );

        with urllib.request.urlopen(request_obj) as response {
            data = json.loads(response.read().decode('utf-8'));
            if "choices" in data and len(data["choices"]) > 0 {
                content = data["choices"][0]["message"]["content"];
                if content is None {
                    return "No response generated";
                }
                return content;
            }
            return "No choices returned";
        }
    } except Exception as e {
        return f"Error calling LLM: {str(e)}";
    }
}
