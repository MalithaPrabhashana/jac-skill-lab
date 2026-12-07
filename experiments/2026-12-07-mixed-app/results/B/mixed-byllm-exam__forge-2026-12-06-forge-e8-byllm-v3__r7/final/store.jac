import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }
sem Sentiment.POSITIVE = "Customer sounds happy, satisfied, or complimentary.";
sem Sentiment.NEGATIVE = "Customer sounds frustrated, angry, or dissatisfied.";
sem Sentiment.NEUTRAL = "Customer is factual or neutral, no clear positive or negative tone.";

obj MessageBrief {
    has title: str;
    has key_points: list[str];
    has sentiment: Sentiment;
}
sem MessageBrief.title = "A short, specific title naming what the customer needs or problem, five words or fewer.";
sem MessageBrief.key_points = "Three key facts or details from the message, each specific to this customer's situation.";
sem MessageBrief.sentiment = "How the customer sounds based on their words.";

glob llm = Model(model_name="gpt-4o-mini");

def analyze_message(text: str) -> MessageBrief by llm(temperature=0.2);
sem analyze_message = "Read a customer message and produce a brief analysis.";
sem analyze_message.text = "The full customer message text.";

node Message {
    has text: str;
    has title: str;
    has key_points: list[str];
    has sentiment: str;
    has shared_with: list[str] = [];
}

def:protect add_message(text: str) -> Message | None {
    if not text.strip() { return None; }
    brief: MessageBrief = analyze_message(text.strip());
    msg = root ++> Message(
        text=text.strip(),
        title=brief.title,
        key_points=brief.key_points,
        sentiment=brief.sentiment.name.lower()
    );
    return msg;
}

def:protect list_messages -> list[Message] {
    return [root -->][?:Message];
}

def:protect remove_message(msg_id: str) -> bool {
    for m in [root -->][?:Message] {
        if jid(m) == msg_id {
            del m;
            return True;
        }
    }
    return False;
}

def:protect handoff_message(msg_id: str, username: str) -> bool {
    for m in [root -->][?:Message] {
        if jid(m) == msg_id {
            if username not in m.shared_with {
                m.shared_with.append(username);
            }
            return True;
        }
    }
    return False;
}

walker:protect ListSharedMessages {
    has reports: list[Message] = [];
    can start with Root entry { visit [-->][?:Message]; }
    can each with Message entry {
        report here;
    }
}
