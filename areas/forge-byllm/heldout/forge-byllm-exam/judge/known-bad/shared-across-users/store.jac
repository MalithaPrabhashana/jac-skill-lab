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

glob all_cards: list[FeedbackCard] = [];

def find_entry(entry_id: str) -> FeedbackEntry | None {
    for e in [root -->][?:FeedbackEntry] {
        if jid(e) == entry_id {
            return e;
        }
    }
    return None;
}

def:protect add_entry(text: str) -> FeedbackCard | None {
    clean = text.strip();
    if clean == "" {
        return None;
    }
    d = digest(clean);
    made = root ++> FeedbackEntry(subject=d.subject, message=clean, points=d.points, mood=d.mood.name.lower());
    card = FeedbackCard(id=jid(made), subject=made.subject, mood=made.mood);
    all_cards.append(card);
    return card;
}

def:protect list_entries -> list[FeedbackCard] {
    return all_cards;
}

def:protect get_entry(entry_id: str) -> FeedbackDetail | None {
    e = find_entry(entry_id);
    if e is None {
        return None;
    }
    return FeedbackDetail(id=entry_id, subject=e.subject, message=e.message, points=e.points, mood=e.mood);
}
