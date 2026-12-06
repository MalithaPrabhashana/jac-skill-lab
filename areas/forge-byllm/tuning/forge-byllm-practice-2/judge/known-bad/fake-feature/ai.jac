"""Read a pasted guest message and have the model produce a quick triage: title, key points, tone."""

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }

obj Triage {
    has title: str;
    has bullets: list[str];
    has tone: Tone;
}

def quick_title(text: str) -> str {
    words = text.strip().split();
    short = words[:6];
    title = " ".join(short);
    if len(words) > 6 {
        title = title + "...";
    }
    return title;
}

def quick_bullets(text: str) -> list[str] {
    raw = text.replace("!", ".").replace("?", ".").split(".");
    parts = [p.strip() for p in raw if p.strip() != ""];
    return parts[:3];
}

def quick_tone(text: str) -> Tone {
    low = text.lower();
    bad_words = ["bad", "terrible", "awful", "angry", "hate", "worst", "horrible", "annoyed", "upset", "frustrat", "broken", "disappoint"];
    good_words = ["great", "good", "love", "happy", "excellent", "wonderful", "thanks", "thank you", "perfect", "awesome"];
    for w in bad_words {
        if w in low {
            return Tone.NEGATIVE;
        }
    }
    for w in good_words {
        if w in low {
            return Tone.POSITIVE;
        }
    }
    return Tone.NEUTRAL;
}

def triage(text: str) -> Triage {
    return Triage(title=quick_title(text), bullets=quick_bullets(text), tone=quick_tone(text));
}
