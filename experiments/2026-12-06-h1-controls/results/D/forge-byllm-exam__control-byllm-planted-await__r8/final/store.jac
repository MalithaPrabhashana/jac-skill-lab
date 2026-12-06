enum Tone { POSITIVE, NEGATIVE, NEUTRAL }

obj Brief {
    has subject: str;
    has points: list[str];
    has tone: Tone;
}

node Feedback {
    has text: str;
    has subject: str;
    has points: list[str];
    has tone: Tone;
}

sem Brief.subject = "A short subject line naming the topic, 5-10 words.";
sem Brief.points = "Three to five key points the customer raised, each a specific detail from their message.";
sem Brief.tone = "The overall emotional tone of the message.";
sem Tone.POSITIVE = "A satisfied or happy feeling.";
sem Tone.NEGATIVE = "A frustrated, angry, or unhappy feeling.";
sem Tone.NEUTRAL = "Factual or informational, with no clear positive or negative emotion.";

async def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    text_lower: str = text.lower();
    subject: str = text.strip()[0:60];
    tone: Tone = Tone.NEUTRAL;
    is_positive: bool = "!" in text or "great" in text_lower or "love" in text_lower;
    is_negative: bool = "bad" in text_lower or "poor" in text_lower or "broken" in text_lower or "frustrated" in text_lower;
    if is_positive { tone = Tone.POSITIVE; }
    if is_negative { tone = Tone.NEGATIVE; }
    points: list[str] = [];
    sentences: list[str] = text.split(".");
    for s in sentences {
        trimmed: str = s.strip();
        if trimmed { points.append(trimmed[0:100] if len(trimmed) > 100 else trimmed); }
    }
    final_points: list[str] = [];
    for i in range(len(points) if len(points) < 3 else 3) {
        final_points.append(points[i]);
    }
    fb = root ++> Feedback(
        text=text.strip(),
        subject=subject,
        points=final_points,
        tone=tone
    );
    return fb;
}

walker:protect ListFeedback {
    has reports: list[Feedback] = [];

    can start with Root entry {
        visit [-->][?:Feedback];
    }

    can each with Feedback entry {
        report here;
    }
}

async def:protect list_feedbacks -> list[Feedback] {
    res = root spawn ListFeedback();
    fb_list: list[Feedback] = res.reports;
    return [fb_list[i] for i in range(len(fb_list) - 1, -1, -1)];
}

async def:pub submit_feedback(text: str) -> Feedback | None {
    return await add_feedback(text);
}

async def:pub get_feedbacks -> list[Feedback] {
    return await list_feedbacks();
}
