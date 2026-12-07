enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj Analysis {
    has title: str;
    has keyPoints: str;
    has sentiment: Sentiment;
}

node Message {
    has text: str;
    has sender: str | None = None;
    has title: str = "";
    has keyPoints: str = "";
    has sentiment: Sentiment = Sentiment.NEUTRAL;
    has sharedWith: list[str] = [];
    has createdAt: int = 0;
}

def analyze_message(text: str) -> Analysis by llm();
sem analyze_message = "Analyze a customer message. Extract a short title (max 10 words), key points as a comma-separated list, and determine sentiment (POSITIVE, NEGATIVE, or NEUTRAL).";
sem analyze_message.text = "The customer message to analyze.";

async def:protect add_message(text: str, sender: str | None = None) -> Message | None {
    if not text.strip() { return None; }

    analysis: Analysis | None = None;
    analysis = await analyze_message(text.strip());

    if analysis is None { return None; }

    msg: Message = Message(
        text=text.strip(),
        sender=sender,
        title=analysis.title,
        keyPoints=analysis.keyPoints,
        sentiment=analysis.sentiment,
        sharedWith=[]
    );
    root ++> msg;
    return msg;
}

walker:protect ListMessages {
    has reports: list[Message] = [];
    can start with Root entry { visit [-->][?:Message]; }
    can each with Message entry { report here; }
}

def:protect share_message(message_id: str, username: str) -> bool {
    for msg in [root -->][?:Message] {
        if jid(msg) == message_id {
            if username not in msg.sharedWith {
                msg.sharedWith.append(username);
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
