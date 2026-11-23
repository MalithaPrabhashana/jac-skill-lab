import time;
import os;
import json;
import requests;
import from typing { Generator }

node Conversation {
    has name: str,
        created_at: float = 0.0;
}

node Message {
    has role: str,
        content: str,
        created_at: float = 0.0;
}

def:pub create_conversation(name: str = "New Chat") -> Conversation {
    c = root ++> Conversation(name=name, created_at=time.time());
    return c;
}

def:pub list_conversations -> list[Conversation] {
    return [root -->][?:Conversation];
}

def:pub get_messages(conv_id: str) -> list[Message] {
    for c in [root -->][?:Conversation] {
        if jid(c) == conv_id {
            return [c -->][?:Message];
        }
    }
    return [];
}

def:pub add_message(conv_id: str, role: str, content: str) -> None {
    for c in [root -->][?:Conversation] {
        if jid(c) == conv_id {
            c ++> Message(role=role, content=content, created_at=time.time());
            return;
        }
    }
}

def:pub delete_conversation(conv_id: str) -> bool {
    for c in [root -->][?:Conversation] {
        if jid(c) == conv_id {
            del c;
            return True;
        }
    }
    return False;
}

def generate_reply(messages: list[dict[str, str]]) -> str {
    api_key = os.environ.get("OPENAI_API_KEY", "sandbox");
    api_base = os.environ.get("OPENAI_BASE_URL", "http://jsl-llm:8080/v1");

    resp = requests.post(
        api_base + "/chat/completions",
        headers={"Authorization": "Bearer " + api_key},
        json={
            "model": "gpt-4o-mini",
            "messages": messages,
            "temperature": 0.7,
            "max_tokens": 2000
        },
        timeout=30
    );

    data = resp.json();
    if "error" in data {
        return "Sorry, I encountered an error: " + data["error"].get("message", "Unknown error");
    }

    if "choices" in data and len(data["choices"]) > 0 {
        content = data["choices"][0].get("message", {}).get("content", "");
        return content.strip();
    }

    return "No response generated.";
}

def:pub ask(conv_id: str, question: str) {
    messages = [];
    for m in get_messages(conv_id) {
        messages.append({"role": m.role, "content": m.content});
    }

    def stream -> Generator[str, None, None] {
        full = generate_reply(messages);
        for w in full.split(" ") {
            time.sleep(0.03);
            yield w + " ";
        }
    }
    report stream();
}
