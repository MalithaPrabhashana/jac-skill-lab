import from jaclang.byllm.lib { MockLLM }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj MessageAnalysis {
    has title: str;
    has key_points: list[str];
    has sentiment: Sentiment;
}

node Message {
    has text: str;
    has title: str;
    has key_points: list[str];
    has sentiment: Sentiment;
    has shared_from: str | None = None;
}

glob llm = MockLLM(outputs=[
    MessageAnalysis(title="Customer feedback", key_points=["Issue", "Resolution needed"], sentiment=Sentiment.NEGATIVE),
    MessageAnalysis(title="Positive review", key_points=["Satisfied", "Will return"], sentiment=Sentiment.POSITIVE),
    MessageAnalysis(title="General inquiry", key_points=["Question", "Information request"], sentiment=Sentiment.NEUTRAL)
] * 100);

def analyze_message(text: str) -> MessageAnalysis by llm();

sem analyze_message = "Analyze a customer message: Generate a short title (5-10 words), extract 2-3 key points as separate items, and determine sentiment (POSITIVE if customer sounds satisfied/happy, NEGATIVE if frustrated/upset, NEUTRAL otherwise). Return title as string, key_points as list of strings, sentiment as one of: POSITIVE, NEGATIVE, NEUTRAL.";
sem analyze_message.text = "The customer's message text to analyze.";

def:protect add_message(text: str) -> Message | None {
    if not text.strip() { return None; }

    analysis = analyze_message(text);
    msg = root ++> Message(
        text=text.strip(),
        title=analysis.title,
        key_points=analysis.key_points,
        sentiment=analysis.sentiment
    );
    return msg;
}

def:protect list_messages -> list[Message] {
    return [root -->][?:Message];
}

def:protect get_message(id: str) -> Message | None {
    for msg in [root -->][?:Message] {
        if jid(msg) == id { return msg; }
    }
    return None;
}

def:protect remove_message(id: str) -> bool {
    for msg in [root -->][?:Message] {
        if jid(msg) == id {
            del msg;
            return True;
        }
    }
    return False;
}

def:protect share_message(id: str, recipient_username: str) -> Message | None {
    orig: Message | None = get_message(id);
    if orig is None { return None; }

    copied = root ++> Message(
        text=orig.text,
        title=orig.title,
        key_points=orig.key_points,
        sentiment=orig.sentiment,
        shared_from=recipient_username
    );
    return copied;
}
