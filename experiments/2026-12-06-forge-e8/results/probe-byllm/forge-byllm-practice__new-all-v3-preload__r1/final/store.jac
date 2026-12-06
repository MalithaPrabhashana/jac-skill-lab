import json;
import os;
import time;

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj SummaryData {
    has title: str;
    has points: list[str];
    has sentiment: Sentiment;
}

node Summary {
    has title: str,
        points: list[str],
        sentiment: Sentiment,
        created_at: int;
}

async def call_openai(text: str) -> SummaryData | None {
    api_key: str = os.getenv("OPENAI_API_KEY", "");
    base_url: str = os.getenv("OPENAI_BASE_URL", "http://jsl-llm:8080/v1");

    if not api_key.strip() { return None; }

    messages = [
        {
            "role": "system",
            "content": "You are a text summarization assistant. For any text provided, extract 2-5 key bullet points, create a concise title (under 10 words), and determine if the overall tone is POSITIVE, NEGATIVE, or NEUTRAL. Return your response as JSON with keys: title, points (list of strings), sentiment (one of POSITIVE, NEGATIVE, NEUTRAL)."
        },
        {
            "role": "user",
            "content": f"Summarize this text:\n\n{text}"
        }
    ];

    payload = {
        "model": "gpt-4o-mini",
        "messages": messages,
        "temperature": 0.3,
        "max_tokens": 500
    };

    headers = {
        "Content-Type": "application/json",
        "Authorization": f"Bearer {api_key}"
    };

    try {
        import http.client;
        import urllib.parse;

        parsed = urllib.parse.urlparse(base_url);
        host = parsed.netloc;
        path = "/chat/completions";

        is_https = parsed.scheme == "https";

        data_str: str = "";
        if is_https {
            https_conn = http.client.HTTPSConnection(host, timeout=30);
            https_conn.request("POST", path, json.dumps(payload), headers);
            response = https_conn.getresponse();
            data_str = response.read().decode("utf-8");
            https_conn.close();
        } else {
            http_conn = http.client.HTTPConnection(host, timeout=30);
            http_conn.request("POST", path, json.dumps(payload), headers);
            response = http_conn.getresponse();
            data_str = response.read().decode("utf-8");
            http_conn.close();
        }

        data = json.loads(data_str);

        if "choices" not in data or len(data["choices"]) == 0 { return None; }

        content = data["choices"][0]["message"]["content"];

        if content.startswith("```") {
            json_start = content.find("{");
            json_end = content.rfind("}") + 1;
            if json_start >= 0 and json_end > json_start {
                content = content[json_start:json_end];
            }
        }

        result = json.loads(content);

        sentiment_str = result.get("sentiment", "NEUTRAL").upper();
        sentiment: Sentiment = Sentiment.NEUTRAL;
        if sentiment_str == "POSITIVE" { sentiment = Sentiment.POSITIVE; }
        elif sentiment_str == "NEGATIVE" { sentiment = Sentiment.NEGATIVE; }

        return SummaryData(
            title=result.get("title", "Untitled"),
            points=result.get("points", []),
            sentiment=sentiment
        );
    } except Exception {
        return None;
    }
}

async def:protect add_summary(text: str) -> Summary | None {
    if not text.strip() { return None; }

    data: SummaryData | None = None;
    data = await call_openai(text);

    if data is None { return None; }

    s = root ++> Summary(
        title=data.title,
        points=data.points,
        sentiment=data.sentiment,
        created_at=int(time())
    );
    return s;
}

def:protect list_summaries -> list[Summary] {
    return sorted(
        [root -->][?:Summary],
        key=lambda (s: Summary) -> int { return -s.created_at; }
    );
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
