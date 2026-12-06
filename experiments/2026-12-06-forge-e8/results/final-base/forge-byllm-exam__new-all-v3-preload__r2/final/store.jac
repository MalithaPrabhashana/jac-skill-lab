node Feedback {
    has text: str,
        subject: str = "",
        points: list[str] = [],
        sentiment: str = "";
}

def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }

    fb: Feedback = Feedback(text=text.strip());

    result: dict[str, str] = analyze_feedback(text);

    fb.subject = result.get("subject", "");
    fb.points = parse_points(result.get("points", ""));
    fb.sentiment = result.get("sentiment", "neutral");

    return root ++> fb;
}

walker:protect ListFeedback {
    has reports: list[Feedback] = [];
    can start with Root entry { visit [-->][?:Feedback]; }
    can each with Feedback entry { report here; }
}

def analyze_feedback(text: str) -> dict[str, str] {
    result: dict[str, str] = {
        "subject": extract_subject(text),
        "points": extract_points(text),
        "sentiment": detect_sentiment(text)
    };
    return result;
}

def extract_subject(text: str) -> str {
    sentences: list[str] = text.split(".");
    if len(sentences) > 0 {
        first: str = sentences[0].strip();
        if len(first) > 0 {
            if len(first) > 60 {
                return first[:57] + "...";
            }
            return first;
        }
    }
    return "Feedback";
}

def extract_points(text: str) -> str {
    text_lower: str = text.lower();
    points: list[str] = [];

    if ("issue" in text_lower or "problem" in text_lower or "broken" in text_lower) {
        points.append("Product issue");
    }
    if ("quality" in text_lower or "poor" in text_lower or "bad" in text_lower) {
        points.append("Quality concern");
    }
    if ("price" in text_lower or "expensive" in text_lower or "cost" in text_lower) {
        points.append("Pricing");
    }
    if ("delivery" in text_lower or "shipping" in text_lower or "fast" in text_lower) {
        points.append("Delivery");
    }
    if ("customer service" in text_lower or "support" in text_lower or "help" in text_lower) {
        points.append("Service");
    }
    if ("recommend" in text_lower or "great" in text_lower or "love" in text_lower or "excellent" in text_lower) {
        points.append("Recommendation");
    }

    if len(points) == 0 {
        points.append("General");
    }

    return " | ".join(points);
}

def detect_sentiment(text: str) -> str {
    text_lower: str = text.lower();

    positive_words: list[str] = ["great", "excellent", "amazing", "love", "awesome", "perfect", "fantastic", "wonderful", "happy", "satisfied", "glad", "impressed", "recommend", "best", "good"];
    negative_words: list[str] = ["terrible", "awful", "horrible", "hate", "bad", "broken", "useless", "waste", "disappointed", "angry", "furious", "poor", "worst", "never"];

    positive_count: int = 0;
    negative_count: int = 0;

    for word in positive_words {
        if word in text_lower {
            positive_count = positive_count + 1;
        }
    }

    for word in negative_words {
        if word in text_lower {
            negative_count = negative_count + 1;
        }
    }

    if negative_count > positive_count {
        return "negative";
    } elif positive_count > negative_count {
        return "positive";
    }

    return "neutral";
}

def parse_points(points_str: str) -> list[str] {
    if not points_str.strip() { return []; }
    return [p.strip() for p in points_str.split("|") if p.strip()];
}
