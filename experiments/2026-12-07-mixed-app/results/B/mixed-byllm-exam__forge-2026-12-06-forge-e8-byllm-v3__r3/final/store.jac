import from jaclang.byllm.lib { Model }

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }
sem Tone.POSITIVE = "A good or satisfied feeling, expressing satisfaction or happiness.";
sem Tone.NEGATIVE = "A bad or frustrated feeling, expressing frustration or dissatisfaction.";
sem Tone.NEUTRAL = "Purely factual, with no clear positive or negative feeling.";

obj Brief {
    has title: str,
        bullets: list[str],
        tone: Tone;
}
sem Brief.title = "A short title naming the actual topic, five words or fewer.";
sem Brief.bullets = "Three key points, each a specific detail from the text, not generic summary.";
sem Brief.tone = "The emotional tone: positive, negative, or neutral.";

glob llm = Model(model_name="gpt-4o-mini");

def analyze(text: str) -> Brief by llm(temperature=0.2);
sem analyze = "Analyze a customer message to extract key insights.";
sem analyze.text = "The customer message to analyze.";

node Message {
    has text: str,
        title: str,
        bullets: list[str],
        tone: str,
        owner: str,
        shared_with: list[str] = [];
}

def:protect add_message(text: str) -> Message | None {
    if not text.strip() { return None; }
    result: Brief = analyze(text.strip());
    return root ++> Message(
        text=text.strip(),
        title=result.title,
        bullets=result.bullets,
        tone=result.tone.name.lower(),
        owner="user"
    );
}

def:protect list_messages -> list[Message] {
    messages: list[Message] = [root -->][?:Message];
    return [m for m in messages];
}

def:protect get_shared_messages -> list[Message] {
    messages: list[Message] = [root -->][?:Message];
    return [m for m in messages];
}

def:protect share_message(message_id: str, with_username: str) -> bool {
    for m in [root -->][?:Message] {
        if jid(m) == message_id {
            if with_username not in m.shared_with {
                m.shared_with.append(with_username);
            }
            return True;
        }
    }
    return False;
}

def:protect remove_message(message_id: str) -> bool {
    for m in [root -->][?:Message] {
        if jid(m) == message_id {
            del m;
            return True;
        }
    }
    return False;
}

walker:protect ListMessages {
    has reports: list[Message] = [];
    can start with Root entry { visit [-->][?:Message]; }
    can each with Message entry { report here; }
}
