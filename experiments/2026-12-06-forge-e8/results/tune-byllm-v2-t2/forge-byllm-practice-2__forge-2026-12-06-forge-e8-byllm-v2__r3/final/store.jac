import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }
sem Sentiment.POSITIVE = "Guest sounds happy, satisfied, or complimentary.";
sem Sentiment.NEGATIVE = "Guest sounds upset, frustrated, or complaining.";
sem Sentiment.NEUTRAL = "Guest is factual or straightforward without clear emotion.";

obj Triage {
    has title: str;
    has points: list[str];
    has sentiment: Sentiment;
}
sem Triage.title = "A short title (5 words or fewer) summarizing the message topic.";
sem Triage.points = "Three key points from the message; each should be a specific detail, not generic summary.";
sem Triage.sentiment = "The overall emotional tone of the guest's message.";

node Entry {
    has title: str;
    has points: list[str];
    has sentiment: str;
    has original: str;
    has created: int;
}

glob llm = Model(model_name="gpt-4o-mini");

def triage(text: str) -> Triage by llm(temperature=0.3);
sem triage = "Analyze a guest message about a rental and extract the topic, key points, and sentiment.";
sem triage.text = "The guest's message text.";

def:protect add_entry(text: str) -> Entry | None {
    if not text.strip() { return None; }
    result: Triage = triage(text.strip());
    return root ++> Entry(
        title=result.title,
        points=result.points,
        sentiment=result.sentiment.name.lower(),
        original=text.strip(),
        created=0
    );
}

def:protect list_entries -> list[Entry] {
    return [root -->][?:Entry];
}

def:protect remove_entry(entry_id: str) -> bool {
    for e in [root -->][?:Entry] {
        if jid(e) == entry_id {
            del e;
            return True;
        }
    }
    return False;
}
