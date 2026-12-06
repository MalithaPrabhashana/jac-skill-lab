import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj Triage {
    has title: str;
    has bullets: list[str];
    has sentiment: Sentiment;
}

sem Triage.title = "A short, specific title naming the actual topic or issue, five words or fewer.";
sem Triage.bullets = "Three key points, each a specific detail from the message, not generic summaries.";
sem Triage.sentiment = "The overall emotional tone: POSITIVE if satisfied/happy, NEGATIVE if frustrated/upset, NEUTRAL if factual/informational.";
sem Sentiment.POSITIVE = "Guest sounds satisfied, happy, or appreciative.";
sem Sentiment.NEGATIVE = "Guest sounds frustrated, upset, or complaining.";
sem Sentiment.NEUTRAL = "Guest is purely stating facts or logistics, no clear emotion.";

glob llm = Model(model_name="gpt-4o-mini");

def triage(message: str) -> Triage by llm(temperature=0.3);
sem triage = "Analyze a guest message about a rental property: extract a brief title, three key points, and overall sentiment.";
sem triage.message = "The guest's full message.";

node Entry {
    has message: str;
    has title: str;
    has bullets: list[str];
    has sentiment: str;
    has created: int = 0;
}

def:protect add_entry(message: str) -> Entry | None {
    if not message.strip() { return None; }
    result: Triage = triage(message.strip());
    return root ++> Entry(
        message=message.strip(),
        title=result.title,
        bullets=result.bullets,
        sentiment=result.sentiment.name.lower(),
        created=0
    );
}

walker:protect ListEntries {
    has reports: list[Entry] = [];
    can start with Root entry { visit [-->][?:Entry]; }
    can each with Entry entry { report here; }
}

def:protect list_entries -> list[Entry] {
    res = root spawn ListEntries();
    return res.reports;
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
