import from jaclang.byllm.lib { Model }

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }
sem Tone.POSITIVE = "A good or satisfied feeling in the customer's message.";
sem Tone.NEGATIVE = "A bad or frustrated feeling, even if the text uses no negative words.";
sem Tone.NEUTRAL = "Purely factual, with no clear positive or negative feeling.";

obj Brief {
    has title: str,
        bullets: list[str],
        tone: Tone;
}

sem Brief.title = "A short, specific title naming the actual topic, five words or fewer.";
sem Brief.bullets = "Three key points, each a specific detail from the text, not a generic summary.";
sem Brief.tone = "The customer's sentiment based on the message content.";

node Message {
    has text: str,
        title: str,
        bullets: list[str],
        tone: str,
        owner: str,
        assigned_to: str | None = None;
}

glob llm = Model(model_name="gpt-4o-mini");

def brief(text: str) -> Brief by llm();
sem brief = "Analyze a customer message and extract a brief title, key points, and sentiment tone.";
sem brief.text = "The customer message to analyze.";

def:protect add_message(text: str, username: str) -> Message | None {
    if not text.strip() { return None; }
    result: Brief = brief(text.strip());
    return root ++> Message(
        text=text,
        title=result.title,
        bullets=result.bullets,
        tone=result.tone.name.lower(),
        owner=username
    );
}

def:protect list_messages(username: str) -> list[Message] {
    messages: list[Message] = [];
    for m in [root -->][?:Message] {
        if m.owner == username or m.assigned_to == username {
            messages.append(m);
        }
    }
    return messages;
}

def:protect assign_message(message_id: str, assigned_to: str, username: str) -> bool {
    for m in [root -->][?:Message] {
        if jid(m) == message_id and m.owner == username {
            m.assigned_to = assigned_to;
            return True;
        }
    }
    return False;
}
