import os;

node Summary {
    has text: str,
        title: str,
        key_points: list[str],
        sentiment: str,
        created_at: int;
}

async def:protect add_summary(text: str) -> Summary | None {
    if not text.strip() { return None; }

    summary_data = await summarize_with_api(text.strip());
    if summary_data is None { return None; }

    return root ++> Summary(
        text=text.strip(),
        title=summary_data["title"],
        key_points=summary_data["key_points"],
        sentiment=summary_data["sentiment"],
        created_at=int(ts())
    );
}

def:protect list_summaries -> list[Summary] {
    summaries = [root -->][?:Summary];
    return sorted(summaries, key=lambda (s: Summary) -> int { return -s.created_at; });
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

async def summarize_with_api(text: str) -> dict[str, any] | None {
    import json;
    import subprocess;

    api_key = os.getenv("OPENAI_API_KEY", "");
    api_base = os.getenv("OPENAI_API_BASE", "http://jsl-llm:8080/v1");

    prompt = "You are a text summarizer. Analyze the given text and return ONLY valid JSON (no markdown, no other text) in this structure:\n{\"title\": \"short title\", \"key_points\": [\"p1\", \"p2\", \"p3\"], \"sentiment\": \"positive or negative or neutral\"}\n\nText:\n" + text;

    payload = json.dumps({
        "model": "gpt-4o-mini",
        "messages": [
            {"role": "system", "content": "Return ONLY valid JSON."},
            {"role": "user", "content": prompt}
        ],
        "temperature": 0.3,
        "max_tokens": 200
    });

    url = api_base + "/chat/completions";

    cmd = [
        "curl", "-s", "-X", "POST",
        url,
        "-H", "Content-Type: application/json",
        "-H", f"Authorization: Bearer {api_key}",
        "-d", payload
    ];

    proc_result = subprocess.run(cmd, capture_output=True, text=True);

    if proc_result.stdout == "" { return None; }

    data = json.loads(proc_result.stdout);

    if "choices" in data and len(data["choices"]) > 0 {
        content = data["choices"][0]["message"]["content"];
        result_dict = json.loads(content);
        return {
            "title": result_dict.get("title", "Untitled"),
            "key_points": result_dict.get("key_points", []),
            "sentiment": result_dict.get("sentiment", "neutral")
        };
    }

    return None;
}

def ts -> float {
    import time;
    return time.time();
}
