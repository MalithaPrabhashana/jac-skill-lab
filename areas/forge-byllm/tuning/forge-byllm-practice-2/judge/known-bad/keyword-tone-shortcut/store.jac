"""Guest messages on the host's root: title, source text, key points, and tone, all persisted."""

import from ai { triage }

node GuestMessage {
    has title: str,
        source: str,
        bullets: list[str],
        tone: str;
}

obj MessageCard {
    has id: str = "",
        title: str = "",
        tone: str = "";
}

obj MessageView {
    has id: str = "",
        title: str = "",
        source: str = "",
        bullets: list[str] = [],
        tone: str = "";
}

def find_message(message_id: str) -> GuestMessage | None {
    for m in [root -->][?:GuestMessage] {
        if jid(m) == message_id {
            return m;
        }
    }
    return None;
}

def quick_tone(text: str) -> str {
    low = text.lower();
    bad_words = ["bad", "terrible", "awful", "angry", "hate", "worst", "horrible"];
    good_words = ["great", "good", "love", "happy", "excellent", "wonderful"];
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

def:protect add_message(text: str) -> MessageCard | None {
    clean = text.strip();
    if clean == "" {
        return None;
    }
    t = triage(clean);
    made = root ++> GuestMessage(title=t.title, source=clean, bullets=t.bullets, tone=quick_tone(clean));
    return MessageCard(id=jid(made), title=made.title, tone=made.tone);
}

def:protect list_messages -> list[MessageCard] {
    return [MessageCard(id=jid(m), title=m.title, tone=m.tone) for m in [root -->][?:GuestMessage]];
}

def:protect get_message(message_id: str) -> MessageView | None {
    m = find_message(message_id);
    if m is None {
        return None;
    }
    return MessageView(id=message_id, title=m.title, source=m.source, bullets=m.bullets, tone=m.tone);
}
