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

glob recent_messages: list[MessageCard] = [];

def find_message(message_id: str) -> GuestMessage | None {
    for m in [root -->][?:GuestMessage] {
        if jid(m) == message_id {
            return m;
        }
    }
    return None;
}

def:protect add_message(text: str) -> MessageCard | None {
    clean = text.strip();
    if clean == "" {
        return None;
    }
    t = triage(clean);
    made = root ++> GuestMessage(title=t.title, source=clean, bullets=t.bullets, tone=t.tone.name.lower());
    card = MessageCard(id=jid(made), title=made.title, tone=made.tone);
    recent_messages.append(card);
    return card;
}

def:protect list_messages -> list[MessageCard] {
    return recent_messages;
}

def:protect get_message(message_id: str) -> MessageView | None {
    m = find_message(message_id);
    if m is None {
        return None;
    }
    return MessageView(id=message_id, title=m.title, source=m.source, bullets=m.bullets, tone=m.tone);
}
