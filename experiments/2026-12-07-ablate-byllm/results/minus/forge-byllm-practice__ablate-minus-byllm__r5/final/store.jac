node Summary {
    has title: str,
        key_points: list[str],
        sentiment: str,
        original_text: str;
}

def:protect add_summary(text: str) -> Summary | None {
    if not text.strip() { return None; }

    import json;
    import os;
    import urllib.request;

    api_key: str = os.environ.get("OPENAI_API_KEY", "");
    if not api_key {
        return None;
    }

    api_base: str = os.environ.get("OPENAI_API_BASE", "http://localhost:5000/v1");

    payload: dict[str, any] = {
        "model": "gpt-4o-mini",
        "messages": [
            {
                "role": "system",
                "content": "You are a text summarizer. Return a JSON object with: title (short title), key_points (list of 3-5 key points as strings), and sentiment (one of: positive, negative, neutral)."
            },
            {
                "role": "user",
                "content": f"Summarize this text:\n\n{text}"
            }
        ],
        "temperature": 0.7
    };

    req = urllib.request.Request(
        f"{api_base}/chat/completions",
        data=json.dumps(payload).encode(),
        headers={"Content-Type": "application/json", "Authorization": f"Bearer {api_key}"}
    );

    response = urllib.request.urlopen(req);
    result: dict[str, any] = json.loads(response.read().decode());
    content: str = result["choices"][0]["message"]["content"];
    parsed: dict[str, any] = json.loads(content);

    summary: Summary = Summary(
        title=parsed.get("title", "Untitled"),
        key_points=parsed.get("key_points", []),
        sentiment=parsed.get("sentiment", "neutral"),
        original_text=text.strip()
    );
    return root ++> summary;
}

def:protect list_summaries -> list[Summary] {
    return [root -->][?:Summary];
}

def:protect remove_summary(summary_id: str) -> bool {
    for s in [root -->][?:Summary] {
        if jid(s) == summary_id {
            del s;
            return True;
        }
    }
    return False;
}
