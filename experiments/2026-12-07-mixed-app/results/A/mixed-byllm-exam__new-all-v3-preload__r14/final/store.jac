node Message {
    has text: str,
        title: str = "",
        key_points: list[str] = [],
        sentiment: str = "neutral",
        delegated_to: str = "";
}

async def:protect add_message(text: str) -> Message | None {
    if not text.strip() { return None; }

    analysis: dict[str, any] = await analyze_message(text.strip());

    msg = Message(
        text=text.strip(),
        title=analysis.get("title", "Message"),
        key_points=analysis.get("key_points", []),
        sentiment=analysis.get("sentiment", "neutral"),
        delegated_to=""
    );
    return root ++> msg;
}

def:protect list_messages -> list[Message] {
    return [root -->][?:Message];
}

def:protect get_message(msg_id: str) -> Message | None {
    for m in [root -->][?:Message] {
        if jid(m) == msg_id {
            return m;
        }
    }
    return None;
}

async def:protect set_delegation(msg_id: str, to_username: str) -> bool {
    msg: Message | None = None;
    msg = await get_message(msg_id);
    if msg is None {
        return False;
    }
    msg.delegated_to = to_username;
    return True;
}

async def analyze_message(text: str) -> dict[str, any] {
    import json;
    import os;

    api_key: str = os.getenv("OPENAI_API_KEY", "");

    if not api_key {
        return {"title": "Message", "key_points": [], "sentiment": "neutral"};
    }

    import http.client;

    prompt: str = "Analyze: " + text + " Return JSON with title (string), key_points (list), sentiment (pos/neg/neutral).";

    payload: dict[str, any] = {
        "model": "gpt-4o-mini",
        "messages": [{"role": "user", "content": prompt}],
        "temperature": 0.3,
        "max_tokens": 100
    };

    body: str = json.dumps(payload);

    headers: dict[str, str] = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json"
    };

    conn = http.client.HTTPSConnection("api.openai.com");
    conn.request("POST", "/v1/chat/completions", body, headers);
    response = conn.getresponse();
    data: str = response.read().decode();
    conn.close();

    response_json: dict[str, any] = json.loads(data);
    content: str = response_json.get("choices", [{}])[0].get("message", {}).get("content", "");

    if content {
        result: dict[str, any] = json.loads(content);
        if result.get("title") and result.get("key_points") and result.get("sentiment") {
            return result;
        }
    }

    return {"title": "Message", "key_points": [], "sentiment": "neutral"};
}
