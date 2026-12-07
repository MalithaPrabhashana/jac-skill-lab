import from analyzer { Sentiment }

node Feedback {
    has text: str;
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
    has timestamp: float;
}

async def:protect add_feedback(text: str, timestamp: float) -> Feedback | None {
    if not text.strip() { return None; }

    import json;
    import urllib.request;
    import os;

    api_key = os.getenv("OPENAI_API_KEY");
    base_url = os.getenv("OPENAI_BASE_URL", "https://api.openai.com/v1");
    url = f"{base_url}/chat/completions";

    prompt = f"""Analyze this customer feedback and respond with ONLY a JSON object (no markdown, no explanation) with these fields:
- subject: A short subject line (under 10 words)
- points: A list of 1-3 main points raised
- sentiment: POSITIVE, NEGATIVE, or NEUTRAL

Feedback: {text}""";

    auth_header: str = f"Bearer {api_key}";
    headers = {
        "Content-Type": "application/json",
        "Authorization": auth_header
    };

    data = {
        "model": "gpt-4o-mini",
        "messages": [{"role": "user", "content": prompt}],
        "temperature": 0.3
    };

    req = urllib.request.Request(
        url,
        data=json.dumps(data).encode('utf-8'),
        headers=headers,
        method="POST"
    );

    response = urllib.request.urlopen(req);
    response_data = json.loads(response.read().decode('utf-8'));
    content = response_data["choices"][0]["message"]["content"];
    analysis_data = json.loads(content);

    sentiment_str: str = analysis_data.get("sentiment", "NEUTRAL");
    if sentiment_str == "POSITIVE" {
        sentiment = Sentiment.POSITIVE;
    } elif sentiment_str == "NEGATIVE" {
        sentiment = Sentiment.NEGATIVE;
    } else {
        sentiment = Sentiment.NEUTRAL;
    }

    feedback = root ++> Feedback(
        text=text.strip(),
        subject=analysis_data.get("subject", "No subject"),
        points=analysis_data.get("points", []),
        sentiment=sentiment,
        timestamp=timestamp
    );
    return feedback;
}

walker:protect ListFeedback {
    has reports: list[Feedback] = [];
    can start with Root entry { visit [-->][?:Feedback]; }
    can each with Feedback entry { report here; }
}
