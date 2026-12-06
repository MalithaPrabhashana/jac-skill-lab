import from jaclang.byllm.lib { Model, OutputConversionError }

node Message {
    has text: str,
        title: str,
        key_points: list[str],
        sentiment: str,
        created: int;
}

obj TriageResult {
    has title: str,
        key_points: list[str],
        sentiment: str;
}

glob llm = Model(model_name="gpt-4o-mini");

def:pub analyze_message(message: str) -> TriageResult by llm();
sem analyze_message = "Analyze a guest message from a short-term rental listing.";
sem analyze_message.message = "The guest message.";
sem TriageResult.title = "A short, descriptive title (under 10 words).";
sem TriageResult.key_points = "List of 2-4 key points from the message.";
sem TriageResult.sentiment = "One of: positive, negative, or neutral.";

def:protect add_message(text: str, title: str, key_points: list[str], sentiment: str) -> Message {
    import time;
    return root ++> Message(
        text=text,
        title=title,
        key_points=key_points,
        sentiment=sentiment,
        created=int(time.time())
    );
}

walker:protect ListMessages {
    has reports: list[Message] = [];
    can start with Root entry { visit [-->][?:Message]; }
    can each with Message entry { report here; }
}
