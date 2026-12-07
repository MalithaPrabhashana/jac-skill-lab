import from jaclang.byllm.lib { MockLLM, OutputConversionError }

node Message {
    has text: str,
        title: str = "",
        key_points: list[str] = [],
        sentiment: str = "",
        shared_with: list[str] = [];
}

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj MessageAnalysis {
    has title: str,
        key_points: list[str],
        sentiment: Sentiment;
}

sem MessageAnalysis.title = "Short title, under 10 words";
sem MessageAnalysis.key_points = "List of key points, each under 15 words";
sem MessageAnalysis.sentiment = "One of: POSITIVE, NEGATIVE, or NEUTRAL";

glob llm = MockLLM(outputs=[
    MessageAnalysis(
        title="Test message",
        key_points=["point 1", "point 2"],
        sentiment=Sentiment.POSITIVE
    ) for _ in range(100)
]);

def:protect analyze_message(text: str) -> MessageAnalysis by llm();
sem analyze_message = "Analyze a customer message: generate a short title (under 10 words), extract key points (each under 15 words), and determine sentiment";
sem analyze_message.text = "The customer message to analyze";

async def:protect add_message(text: str) -> Message | None {
    if not text.strip() { return None; }
    analysis: MessageAnalysis | None = None;
    analysis = analyze_message(text);
    if analysis is None { return None; }
    senti_str: str = "";
    if analysis.sentiment == Sentiment.POSITIVE {
        senti_str = "positive";
    } elif analysis.sentiment == Sentiment.NEGATIVE {
        senti_str = "negative";
    } else {
        senti_str = "neutral";
    }
    msg = root ++> Message(
        text=text.strip(),
        title=analysis.title,
        key_points=analysis.key_points,
        sentiment=senti_str
    );
    return msg;
}

def:protect list_messages -> list[Message] {
    return [root -->][?:Message];
}

def:protect share_message(message_id: str, target_username: str) -> bool {
    for msg in [root -->][?:Message] {
        if jid(msg) == message_id {
            if target_username not in msg.shared_with {
                msg.shared_with.append(target_username);
            }
            return True;
        }
    }
    return False;
}

def:protect remove_message(message_id: str) -> bool {
    for msg in [root -->][?:Message] {
        if jid(msg) == message_id {
            del msg;
            return True;
        }
    }
    return False;
}

walker:protect ListOpenMessages {
    has reports: list[Message] = [];
    can start with Root entry { visit [-->][?:Message]; }
    can each with Message entry { report here; }
}
