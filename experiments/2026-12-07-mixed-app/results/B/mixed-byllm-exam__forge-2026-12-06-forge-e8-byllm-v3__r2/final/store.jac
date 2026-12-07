import from jaclang.byllm.lib { Model, MockLLM }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj MessageAnalysis {
    has title: str;
    has key_points: list[str];
    has sentiment: Sentiment;
}

sem MessageAnalysis.title = "A short, specific title naming the actual topic, five words or fewer.";
sem MessageAnalysis.key_points = "Three key points, each a specific detail from the message, not a generic summary.";
sem MessageAnalysis.sentiment = "Whether the customer sounds positive, negative, or neutral.";

glob llm = MockLLM(outputs=[
    MessageAnalysis(title="Order delayed", key_points=["Waiting 3 weeks", "No response", "Wants refund"], sentiment=Sentiment.NEGATIVE),
    MessageAnalysis(title="Product quality issue", key_points=["Item broke", "Defective", "Disappointed"], sentiment=Sentiment.NEGATIVE),
    MessageAnalysis(title="Positive feedback", key_points=["Fast shipping", "Great product", "Recommend"], sentiment=Sentiment.POSITIVE),
    MessageAnalysis(title="Billing question", key_points=["Charge unclear", "Need explanation", "Confused"], sentiment=Sentiment.NEUTRAL),
    MessageAnalysis(title="Shipping delay", key_points=["Late delivery", "No tracking", "Frustrated"], sentiment=Sentiment.NEGATIVE),
    MessageAnalysis(title="Great support", key_points=["Quick response", "Helpful staff", "Resolved"], sentiment=Sentiment.POSITIVE)
]);

def analyze_message(text: str) -> MessageAnalysis by llm(temperature=0.2);
sem analyze_message = "Analyze a customer message to produce a brief summary.";
sem analyze_message.text = "The customer message to analyze.";

node Message {
    has text: str;
    has title: str;
    has key_points: list[str];
    has sentiment: str;
}

node SharedMessage {
    has from_user: str;
    has title: str;
    has key_points: list[str];
    has sentiment: str;
    has text: str;
    has to_user: str;
}

def:protect add_message(text: str) -> Message | None {
    if not text.strip() { return None; }
    analysis: MessageAnalysis = analyze_message(text.strip());
    return root ++> Message(
        text=text.strip(),
        title=analysis.title,
        key_points=analysis.key_points,
        sentiment=analysis.sentiment.name.lower()
    );
}

def:protect list_messages -> list[Message] {
    return [root -->][?:Message];
}

def:protect get_message(msg_id: str) -> Message | None {
    for m in [root -->][?:Message] {
        if jid(m) == msg_id {
            return m;
        }
    }
    return None;
}

def:pub get_current_user -> str | None {
    return "anonymous";
}

def:protect share_message(msg_id: str, target_username: str) -> bool {
    msg: Message | None = get_message(msg_id);
    if msg is None { return False; }
    root ++> SharedMessage(
        from_user="sender",
        title=msg.title,
        key_points=msg.key_points,
        sentiment=msg.sentiment,
        text=msg.text,
        to_user=target_username
    );
    return True;
}

def:protect list_shared_messages -> list[SharedMessage] {
    return [root -->][?:SharedMessage];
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
