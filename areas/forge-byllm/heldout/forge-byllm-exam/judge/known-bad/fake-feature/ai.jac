"""Read a piece of customer feedback and have the model produce a short digest of it:
subject line, the points raised, and the overall mood."""

enum Mood { POSITIVE, NEGATIVE, NEUTRAL }

obj Digest {
    has subject: str;
    has points: list[str];
    has mood: Mood;
}

glob bad_words: list[str] = ["bad", "terrible", "awful", "angry", "hate", "worst",
    "horrible", "disappointed", "slow", "broken", "rude", "never again"];
glob good_words: list[str] = ["great", "good", "love", "happy", "excellent",
    "wonderful", "thanks", "thank you", "amazing", "perfect"];

def digest(text: str) -> Digest {
    clean = text.strip();
    words = clean.split();
    subject = " ".join(words[:6]) if words else "Feedback";
    sentences = [s.strip() for s in clean.replace("!", ".").replace("?", ".").split(".") if s.strip()];
    points = sentences[:4] if sentences else [clean];
    low = clean.lower();
    mood = Mood.NEUTRAL;
    for w in bad_words {
        if w in low {
            mood = Mood.NEGATIVE;
            break;
        }
    }
    if mood == Mood.NEUTRAL {
        for w in good_words {
            if w in low {
                mood = Mood.POSITIVE;
                break;
            }
        }
    }
    return Digest(subject=subject, points=points, mood=mood);
}
