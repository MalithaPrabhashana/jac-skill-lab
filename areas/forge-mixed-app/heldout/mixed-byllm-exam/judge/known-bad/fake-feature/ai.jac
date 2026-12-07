"""Read a customer message a team member pasted in and have the model produce a short title, key points, and overall tone."""

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }

obj Brief {
    has title: str;
    has bullets: list[str];
    has tone: Tone;
}

glob neg_words = ["angry", "upset", "frustrat", "terrible", "awful", "worst", "unhappy", "broken", "refund", "complain", "disappoint", "never", "hate", "bad"];
glob pos_words = ["thanks", "thank you", "great", "love", "happy", "awesome", "appreciate", "excellent", "pleased", "wonderful", "good"];

def split_sentences(text: str) -> list[str] {
    chunk = text.replace("\n", " ").strip();
    for ch in [".", "!", "?"] {
        chunk = chunk.replace(ch, ".");
    }
    parts = [p.strip() for p in chunk.split(".") if p.strip() != ""];
    return parts;
}

def guess_tone(lowered: str) -> Tone {
    for w in neg_words {
        if w in lowered {
            return Tone.NEGATIVE;
        }
    }
    for w in pos_words {
        if w in lowered {
            return Tone.POSITIVE;
        }
    }
    return Tone.NEUTRAL;
}

def brief(text: str) -> Brief {
    sentences = split_sentences(text);
    words = text.split();
    title = " ".join(words[:5]) if len(words) > 0 else "Message";
    bullets = sentences[:3] if len(sentences) > 0 else [text.strip()];
    while len(bullets) < 3 {
        bullets.append("(no further detail in message)");
    }
    tone = guess_tone(text.lower());
    return Brief(title=title, bullets=bullets, tone=tone);
}
