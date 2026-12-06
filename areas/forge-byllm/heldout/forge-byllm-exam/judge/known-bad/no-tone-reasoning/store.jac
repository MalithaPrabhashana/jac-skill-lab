"""Feedback entries on the shop owner's own root: subject, the raw message, points, and mood,
all persisted so the log survives a reload."""

import from ai { digest }

node FeedbackEntry {
    has subject: str,
        message: str,
        points: list[str],
        mood: str;
}

obj FeedbackCard {
    has id: str = "",
        subject: str = "",
        mood: str = "";
}

obj FeedbackDetail {
    has id: str = "",
        subject: str = "",
        message: str = "",
        points: list[str] = [],
        mood: str = "";
}

def find_entry(entry_id: str) -> FeedbackEntry | None {
    for e in [root -->][?:FeedbackEntry] {
        if jid(e) == entry_id {
            return e;
        }
    }
    return None;
}

def quick_mood(text: str) -> str {
    low = text.lower();
    bad_words = ["bad", "terrible", "awful", "angry", "hate", "worst", "horrible", "disappointed"];
    good_words = ["great", "good", "love", "happy", "excellent", "wonderful", "thanks", "thank you"];
    for w in bad_words {
        if w in low {
            return "negative";
        }
    }
    for w in good_words {
        if w in low {
            return "positive";
        }
    }
    return "neutral";
}

def:protect add_entry(text: str) -> FeedbackCard | None {
    clean = text.strip();
    if clean == "" {
        return None;
    }
    d = digest(clean);
    made = root ++> FeedbackEntry(subject=d.subject, message=clean, points=d.points, mood=quick_mood(clean));
    return FeedbackCard(id=jid(made), subject=made.subject, mood=made.mood);
}

def:protect list_entries -> list[FeedbackCard] {
    return [FeedbackCard(id=jid(e), subject=e.subject, mood=e.mood) for e in [root -->][?:FeedbackEntry]];
}

def:protect get_entry(entry_id: str) -> FeedbackDetail | None {
    e = find_entry(entry_id);
    if e is None {
        return None;
    }
    return FeedbackDetail(id=entry_id, subject=e.subject, message=e.message, points=e.points, mood=e.mood);
}
