"""Read pasted text and produce a short brief of it: title, key points, tone."""

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }

obj Brief {
    has title: str;
    has bullets: list[str];
    has tone: Tone;
}

glob POSITIVE_WORDS = ["good", "great", "happy", "excellent", "love", "loved", "success", "glad", "pleased", "win", "thanks", "thank"];
glob NEGATIVE_WORDS = ["bad", "sad", "angry", "fail", "failure", "problem", "issue", "upset", "worse", "worst", "concern", "sorry", "delay"];

def guess_tone(text: str) -> Tone {
    lowered = text.lower();
    pos = 0;
    neg = 0;
    for w in POSITIVE_WORDS {
        if w in lowered {
            pos += 1;
        }
    }
    for w in NEGATIVE_WORDS {
        if w in lowered {
            neg += 1;
        }
    }
    if pos > neg {
        return Tone.POSITIVE;
    } elif neg > pos {
        return Tone.NEGATIVE;
    } else {
        return Tone.NEUTRAL;
    }
}

def brief(text: str) -> Brief {
    clean = text.strip().replace("\n", " ");
    sentences = [p.strip() for p in clean.split(".") if p.strip() != ""];
    bullets = sentences[:3] if sentences else [clean];
    words = clean.split();
    title = " ".join(words[:5]) if words else "Untitled";
    return Brief(title=title, bullets=bullets, tone=guess_tone(clean));
}
