import os;
import requests;
import time;

node Message {
    has role: str,
        text: str,
        timestamp: float;
}

node Conversation {
    has title: str,
        created: float;
}

def:pub create_conversation -> str {
    conv = root ++> Conversation(
        title="New Chat",
        created=time.time()
    );
    return jid(conv);
}

def:pub list_conversations -> list[dict[str, any]] {
    result = [];
    for conv in [root -->][?:Conversation] {
        result.append({"id": jid(conv), "title": conv.title, "created": conv.created});
    }
    return result;
}

def:pub get_conversation_messages(conv_id: str) -> list[dict[str, str]] {
    for conv in [root -->][?:Conversation] {
        if jid(conv) == conv_id {
            msgs = [];
            for msg in [conv -->][?:Message] {
                msgs.append({"role": msg.role, "text": msg.text, "timestamp": str(msg.timestamp)});
            }
            return msgs;
        }
    }
    return [];
}

def add_message(conv_id: str, role: str, text: str) {
    for conv in [root -->][?:Conversation] {
        if jid(conv) == conv_id {
            conv ++> Message(role=role, text=text, timestamp=time.time());
            return;
        }
    }
}

def get_conversation(conv_id: str) -> Conversation {
    for conv in [root -->][?:Conversation] {
        if jid(conv) == conv_id {
            return conv;
        }
    }
    return root ++> Conversation(title="New Chat", created=time.time());
}

def call_llm(prompt: str) -> str {
    api_key = os.environ.get("OPENAI_API_KEY", "");
    api_base = os.environ.get("OPENAI_API_BASE", "http://localhost:8001/v1");

    headers = {
        "Authorization": "Bearer " + api_key,
        "Content-Type": "application/json"
    };

    data = {
        "model": "gpt-4o-mini",
        "messages": [{"role": "user", "content": prompt}],
        "temperature": 0.7,
        "max_tokens": 500
    };

    try {
        resp = requests.post(
            api_base + "/chat/completions",
            headers=headers,
            json=data,
            timeout=30
        );
        resp.raise_for_status();
        result = resp.json();
        return result["choices"][0]["message"]["content"];
    } except Exception as _ {
        return "Error calling API";
    }
}

def:pub ask(conv_id: str, question: str) {
    conv = get_conversation(conv_id);

    add_message(conv_id, "user", question);
    if len(question) > 50 {
        conv.title = question[:50];
    } else {
        conv.title = question;
    }

    def stream -> str {
        full = call_llm(question);
        for w in full.split(" ") {
            time.sleep(0.03);
            yield w + " ";
        }
    }

    report stream();
}

def:pub save_response(conv_id: str, text: str) {
    add_message(conv_id, "assistant", text.strip());
}
