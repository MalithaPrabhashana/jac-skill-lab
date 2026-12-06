enum Sentiment {
    POSITIVE,
    NEGATIVE,
    NEUTRAL
}

obj MessageAnalysis {
    has title: str;
    has key_points: list[str];
    has sentiment: Sentiment;
}

node Message {
    has original_text: str;
    has title: str;
    has key_points: list[str];
    has sentiment: Sentiment;
}

def:protect analyze_guest_message(text: str) -> MessageAnalysis {
    text_lower = text.lower();

    negative_words = ["problem", "broken", "not working", "complain", "angry", "upset", "wrong", "bad", "terrible", "awful"];
    positive_words = ["thank", "love", "great", "amazing", "wonderful", "perfect", "excellent", "happy", "satisfied"];

    has_negative = False;
    has_positive = False;
    for word in negative_words {
        if word in text_lower { has_negative = True; break; }
    }
    for word in positive_words {
        if word in text_lower { has_positive = True; break; }
    }

    sentiment = Sentiment.NEUTRAL;
    if has_negative { sentiment = Sentiment.NEGATIVE; }
    if has_positive and not has_negative { sentiment = Sentiment.POSITIVE; }

    sentences = text.split(".");
    title = sentences[0][:50] if len(sentences) > 0 else "Guest message";

    key_points: list[str] = [];
    for s in sentences {
        if len(s.strip()) > 10 and len(key_points) < 3 {
            key_points.append(s.strip()[:60]);
        }
    }
    if len(key_points) == 0 {
        key_points = ["No specific details mentioned"];
    }

    return MessageAnalysis(
        title=title,
        key_points=key_points,
        sentiment=sentiment
    );
}

def:protect add_message(text: str) -> Message | None {
    if not text.strip() { return None; }
    analysis: MessageAnalysis | None = None;
    analysis = analyze_guest_message(text.strip());
    if analysis is None { return None; }

    msg: Message = root ++> Message(
        original_text=text.strip(),
        title=analysis.title,
        key_points=analysis.key_points,
        sentiment=analysis.sentiment
    );
    return msg;
}

walker:protect ListMessages {
    has reports: list[Message] = [];
    can start with Root entry { visit [-->][?:Message]; }
    can each with Message entry { report here; }
}

def:protect get_message(msg_id: str) -> Message | None {
    for msg in [root -->][?:Message] {
        if jid(msg) == msg_id {
            return msg;
        }
    }
    return None;
}
