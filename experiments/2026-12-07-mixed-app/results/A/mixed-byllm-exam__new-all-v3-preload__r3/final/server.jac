import from store { Message, MessageAnalysis, Sentiment }
import from jaclang.byllm.lib { Model }

glob llm = Model(model_name="gpt-4o-mini");

def:protect analyze_message(text: str) -> MessageAnalysis by llm();
sem analyze_message = "Analyze a customer message to extract a title, key points, and sentiment.";
sem analyze_message.text = "The customer message text.";
sem MessageAnalysis.title = "A short title (5-10 words max).";
sem MessageAnalysis.key_points = "A list of 2-4 key points, each under 15 words.";
sem MessageAnalysis.sentiment = "The sentiment: POSITIVE, NEGATIVE, or NEUTRAL.";

async def:protect add_message(text: str) -> Message | None {
    if not text.strip() { return None; }
    analysis: MessageAnalysis | None = None;
    analysis = await analyze_message(text.strip());
    if analysis is None { return None; }
    msg = root ++> Message(
        text=text.strip(),
        title=analysis.title,
        key_points=analysis.key_points,
        sentiment=analysis.sentiment,
        created_by=""
    );
    return msg;
}

def:protect list_my_messages -> list[Message] {
    return [root -->][?:Message];
}

async def:protect share_message(message_id: str, recipient: str) -> bool {
    for msg in [root -->][?:Message] {
        if jid(msg) == message_id {
            msg.assigned_to = recipient;
            return True;
        }
    }
    return False;
}

walker:protect ListAssignedMessages {
    has reports: list[Message] = [];
    can start with Root entry { visit [-->][?:Message]; }
    can each with Message entry {
        if here.assigned_to is not None { report here; }
    }
}
