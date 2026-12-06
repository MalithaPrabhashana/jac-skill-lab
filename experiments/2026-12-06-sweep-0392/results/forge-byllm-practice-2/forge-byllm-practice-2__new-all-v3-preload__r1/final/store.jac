import from jaclang.byllm.lib { Model, OutputConversionError }

node Message {
    has text: str,
        title: str,
        points: list[str],
        sentiment: str;
}

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj TriageResult {
    has title: str,
        points: list[str],
        sentiment: Sentiment;
}

sem TriageResult.title = "Brief title summarizing the guest message, 5 words maximum.";
sem TriageResult.points = "List of 2-3 key points from the guest's message.";
sem TriageResult.sentiment = "Overall sentiment of the guest: POSITIVE, NEGATIVE, or NEUTRAL.";

glob llm = Model(model_name="gpt-4o-mini");

def:protect triage_message(text: str) -> TriageResult by llm();
sem triage_message = "Analyze a guest message about a rental (check-in, complaints, requests, etc). Extract the title, key points, and sentiment.";
sem triage_message.text = "The guest's message text.";

def:protect add_message(title: str, points: list[str], sentiment: str, text: str) -> Message | None {
    if not text.strip() { return None; }
    return root ++> Message(text=text, title=title, points=points, sentiment=sentiment);
}

def:protect list_messages -> list[Message] {
    return [root -->][?:Message];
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
