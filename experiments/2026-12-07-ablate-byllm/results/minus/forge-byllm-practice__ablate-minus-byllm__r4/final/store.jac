import os;
import json;
import urllib.request;

node Summary {
    has original_text: str,
        title: str,
        key_points: list[str],
        sentiment: str;
}

def call_openai(text: str) -> dict[str, any] | None {
    api_key = os.environ.get("OPENAI_API_KEY", "");
    api_base = os.environ.get("OPENAI_API_BASE", "http://localhost:8001/v1");

    if not api_key {
        return None;
    }

    prompt = f"""Please analyze this text and return a JSON object with exactly these fields:
- title: a short title (5-10 words)
- key_points: array of 3-5 key points
- sentiment: one of "positive", "negative", or "neutral"

Text to analyze:
{text}

Return only the JSON object, no other text.""";

    messages = [
        {
            "role": "user",
            "content": prompt
        }
    ];

    payload = {
        "model": "gpt-4o-mini",
        "messages": messages,
        "temperature": 0.3
    };

    headers = {
        "Content-Type": "application/json",
        "Authorization": f"Bearer {api_key}"
    };

    url = f"{api_base}/chat/completions";
    req = urllib.request.Request(
        url,
        data=json.dumps(payload).encode(),
        headers=headers,
        method="POST"
    );

    try {
        response = urllib.request.urlopen(req, timeout=10);
        data = json.loads(response.read().decode());
        content = data["choices"][0]["message"]["content"];
        result = json.loads(content);
        return result;
    } except Exception as e {
        return None;
    }
}

def:protect add_summary(text: str) -> Summary | None {
    if not text.strip() { return None; }

    result = call_openai(text.strip());
    if result is None { return None; }

    summary = root ++> Summary(
        original_text=text.strip(),
        title=result.get("title", "Untitled"),
        key_points=result.get("key_points", []),
        sentiment=result.get("sentiment", "neutral")
    );
    return summary;
}

def:protect list_summaries -> list[Summary] {
    return [root -->][?:Summary];
}

def:protect delete_summary(id: str) -> bool {
    for s in [root -->][?:Summary] {
        if jid(s) == id {
            del s;
            return True;
        }
    }
    return False;
}

walker:protect ListSummaries {
    has reports: list[Summary] = [];
    can start with Root entry { visit [-->][?:Summary]; }
    can each with Summary entry { report here; }
}
