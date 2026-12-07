"""Customer messages kept on each team member's own root; title, key points and tone come from
the model, and one message at a time can be shared with a specific teammate by username."""

import from ai { brief }
import from jaclang { JacRuntime as Jac }
import from uuid { UUID }

node Message {
    has raw: str,
        title: str,
        bullets: list[str],
        tone: str;
}

node Profile {
    has username: str;
}

obj MessageCard {
    has id: str = "",
        title: str = "",
        tone: str = "";
}

obj MessageView {
    has id: str = "",
        title: str = "",
        raw: str = "",
        bullets: list[str] = [],
        tone: str = "";
}

def find_own_message(message_id: str) -> Message | None {
    for m in [root -->][?:Message] {
        if jid(m) == message_id {
            return m;
        }
    }
    return None;
}

def find_shared_message(message_id: str) -> Message | None {
    for r in allroots() {
        if jid(r) == jid(root) {
            continue;
        }
        for m in [r -->][?:Message] {
            if jid(m) == message_id {
                return m;
            }
        }
    }
    return None;
}

def find_root_by_username(username: str) -> Root | None {
    for r in allroots() {
        for p in [r -->][?:Profile] {
            if p.username == username {
                return r;
            }
        }
    }
    return None;
}

def:protect ensure_profile(username: str) -> None {
    profiles = [root -->][?:Profile];
    if len(profiles) > 0 {
        return;
    }
    made = root ++> Profile(username=username.strip());
    grant(made, level=AccessLevel.READ);
}

def:protect add_message(text: str) -> MessageCard | None {
    clean = text.strip();
    if clean == "" {
        return None;
    }
    b = brief(clean);
    made = root ++> Message(raw=clean, title=b.title, bullets=b.bullets, tone=b.tone.name.lower());
    return MessageCard(id=jid(made), title=made.title, tone=made.tone);
}

def:protect list_messages -> list[MessageCard] {
    return [MessageCard(id=jid(m), title=m.title, tone=m.tone) for m in [root -->][?:Message]];
}

def:protect get_message(message_id: str) -> MessageView | None {
    m = find_own_message(message_id);
    if m is None {
        return None;
    }
    return MessageView(id=message_id, title=m.title, raw=m.raw, bullets=m.bullets, tone=m.tone);
}

def:protect get_shared_message(message_id: str) -> MessageView | None {
    m = find_shared_message(message_id);
    if m is None {
        return None;
    }
    return MessageView(id=message_id, title=m.title, raw=m.raw, bullets=m.bullets, tone=m.tone);
}

def:protect share_message(message_id: str, username: str) -> bool {
    m = find_own_message(message_id);
    if m is None {
        return False;
    }
    target = find_root_by_username(username.strip());
    if target is None or jid(target) == jid(root) {
        return False;
    }
    for msg in [root -->][?:Message] {
        Jac.allow_root(msg, UUID(jid(target)), AccessLevel.READ);  # jac:ignore[E1053]
    }
    return True;
}

def:protect shared_with_me -> list[MessageCard] {
    result: list[MessageCard] = [];
    for r in allroots() {
        if jid(r) == jid(root) {
            continue;
        }
        for m in [r -->][?:Message] {
            result.append(MessageCard(id=jid(m), title=m.title, tone=m.tone));
        }
    }
    return result;
}
