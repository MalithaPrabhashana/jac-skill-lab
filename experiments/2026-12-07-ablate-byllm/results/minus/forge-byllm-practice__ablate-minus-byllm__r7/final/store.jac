import os;
import json;

node Summary {
    has text: str,
        title: str,
        points: list[str],
        sentiment: str;
}

def call_api(prompt: str) -> dict[str, any] | None {
    import requests;
    api_key: str = os.getenv("OPENAI_API_KEY", "");
    api_base: str = os.getenv("OPENAI_BASE_URL", os.getenv("OPENAI_API_BASE", ""));

    if not api_key or not api_base {
        return None;
    }

    headers: dict[str, str] = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json"
    };

    payload: dict[str, any] = {
        "model": "gpt-4o-mini",
        "messages": [{"role": "user", "content": prompt}],
        "temperature": 0.3
    };

    resp = requests.post(f"{api_base}/chat/completions", headers=headers, json=payload);

    if resp.status_code != 200 {
        return None;
    }

    result: dict[str, any] = resp.json();
    return result;
}

def:protect summarize(text: str) -> Summary | None {
    if not text.strip() {
        return None;
    }

    prompt: str = f"""Analyze this text and respond ONLY with valid JSON (no markdown, no extra text):
{{
  "title": "A short title (max 10 words)",
  "points": ["point 1", "point 2", "point 3"],
  "sentiment": "positive" or "negative" or "neutral"
}}

Text: {text}""";

    result: dict[str, any] | None = None;
    result = call_api(prompt);

    if result is None {
        return None;
    }

    choices: list[any] = result.get("choices", []);
    if len(choices) == 0 {
        return None;
    }

    message: dict[str, any] = choices[0].get("message", {});
    content: str = message.get("content", "");

    if not content {
        return None;
    }

    parsed: dict[str, any] = json.loads(content);

    points_list: list[str] = [];
    for p in parsed.get("points", []) {
        points_list.append(str(p));
    }

    summary: Summary = root ++> Summary(
        text=text.strip(),
        title=str(parsed.get("title", "Untitled")),
        points=points_list,
        sentiment=str(parsed.get("sentiment", "neutral"))
    );
    return summary;
}

walker:protect ListSummaries {
    has reports: list[Summary] = [];

    can start with Root entry { visit [-->][?:Summary]; }
    can each with Summary entry { report here; }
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
