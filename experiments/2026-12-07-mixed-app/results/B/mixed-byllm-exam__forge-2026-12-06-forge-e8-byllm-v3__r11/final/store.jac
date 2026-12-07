import from jaclang.byllm.lib { Model }

glob llm = Model(model_name="gpt-4o-mini");

node User { has username: str; }

node Message {
    has text: str,
        title: str,
        bullets: list[str],
        tone: str,
        owner_username: str,
        shared_with: list[str] = [];
}

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }

obj Brief {
    has title: str,
        bullets: list[str],
        tone: Tone;
}

sem Brief.title = "A short specific title, 5 words or fewer, naming the actual topic.";
sem Brief.bullets = "Three key points, each a specific detail from the message, not generic summary.";
sem Tone.POSITIVE = "Customer sounds happy or satisfied, even if not explicitly stated.";
sem Tone.NEGATIVE = "Customer sounds frustrated, angry, or dissatisfied.";
sem Tone.NEUTRAL = "Factual or unclear sentiment, no clear positive or negative feeling.";

def brief(text: str) -> Brief by llm(temperature=0.2);
sem brief = "Analyze a customer message: produce a title, three key points, and sentiment tone.";

def:protect ensure_user(username: str) -> bool {
    users = [root -->][?:User];
    if len(users) == 0 {
        root ++> User(username=username);
    }
    return True;
}

def:protect get_my_username() -> str | None {
    users = [root -->][?:User];
    if len(users) > 0 {
        return users[0].username;
    }
    return None;
}

def:protect add_message(text: str, username: str) -> Message | None {
    if not text.strip() { return None; }
    result: Brief = brief(text.strip());
    msg = root ++> Message(
        text=text,
        title=result.title,
        bullets=result.bullets,
        tone=result.tone.name.lower(),
        owner_username=username
    );
    return msg;
}

def:protect list_messages(username: str) -> list[Message] {
    all_msgs = [root -->][?:Message];
    return [m for m in all_msgs if m.owner_username == username or username in m.shared_with];
}

def:protect get_message(msg_id: str, viewer_username: str) -> Message | None {
    for msg in [root -->][?:Message] {
        if jid(msg) == msg_id {
            if msg.owner_username == viewer_username or viewer_username in msg.shared_with {
                return msg;
            }
            return None;
        }
    }
    return None;
}

def:protect share_message(msg_id: str, target_username: str, owner_username: str) -> bool {
    for msg in [root -->][?:Message] {
        if jid(msg) == msg_id {
            if msg.owner_username == owner_username {
                if target_username not in msg.shared_with {
                    msg.shared_with.append(target_username);
                }
                return True;
            }
            return False;
        }
    }
    return False;
}

def:protect remove_message(msg_id: str, owner_username: str) -> bool {
    for msg in [root -->][?:Message] {
        if jid(msg) == msg_id and msg.owner_username == owner_username {
            del msg;
            return True;
        }
    }
    return False;
}
