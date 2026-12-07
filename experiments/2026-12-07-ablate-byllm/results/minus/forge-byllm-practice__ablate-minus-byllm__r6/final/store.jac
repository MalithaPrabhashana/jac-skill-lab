node Summary {
    has text: str,
        title: str,
        points: list[str],
        sentiment: str;
}

async def:protect create_summary(text: str) -> Summary | None {
    if not text.strip() { return None; }

    result_data: dict[str, any] | None = await get_summary_data(text);

    if result_data is None { return None; }

    title: str = result_data["title"];
    points: list[str] = result_data["points"];
    sentiment: str = result_data["sentiment"];

    summary = Summary(text=text, title=title, points=points, sentiment=sentiment);
    root ++> summary;
    return summary;
}

def:protect list_summaries -> list[Summary] {
    return [root -->][?:Summary];
}

def:protect delete_summary(summary_id: str) -> bool {
    for s in [root -->][?:Summary] {
        if jid(s) == summary_id {
            del s;
            return True;
        }
    }
    return False;
}

async def get_summary_data(text: str) -> dict[str, any] | None {
    import requests;
    import json;

    prompt_text: str = "Analyze this and respond with ONLY valid JSON: {\"title\": \"short\", \"points\": [\"p1\", \"p2\", \"p3\"], \"sentiment\": \"positive\"}\n\nText: " + text;

    body: dict[str, any] = {
        "model": "gpt-4o-mini",
        "messages": [{"role": "user", "content": prompt_text}],
        "temperature": 0.7
    };

    headers: dict[str, str] = {
        "Content-Type": "application/json",
        "Authorization": "Bearer sandbox"
    };

    resp = requests.post("http://jsl-llm:8080/v1/chat/completions", json=body, headers=headers, timeout=30);
    if resp.status_code != 200 { return None; }

    resp_data: dict[str, any] = resp.json();
    if "choices" not in resp_data or len(resp_data["choices"]) == 0 { return None; }

    msg_content: str = resp_data["choices"][0]["message"]["content"];
    parsed: dict[str, any] = json.loads(msg_content);

    return {
        "title": parsed.get("title", "Untitled"),
        "points": parsed.get("points", []),
        "sentiment": parsed.get("sentiment", "neutral")
    };
}
