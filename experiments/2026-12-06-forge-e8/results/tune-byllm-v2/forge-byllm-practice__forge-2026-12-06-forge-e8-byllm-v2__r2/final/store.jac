import from jaclang.byllm.lib { Model }

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }
sem Tone.POSITIVE = "A good or satisfied feeling, even if the text uses no positive words.";
sem Tone.NEGATIVE = "A bad or frustrated feeling, even if the text uses no negative words.";
sem Tone.NEUTRAL = "Purely factual, with no clear positive or negative feeling.";

obj Brief {
    has title: str;
    has bullets: list[str];
    has tone: Tone;
}
sem Brief.title = "A short, specific title naming the actual topic, five words or fewer.";
sem Brief.bullets = "Three key points, each a specific detail from the text, not a generic summary.";
sem Brief.tone = "The overall sentiment or emotional tone of the text.";

glob llm = Model(model_name="gpt-4o-mini");

def:pub summarize(text: str) -> Brief by llm(temperature=0.2);
sem summarize = "Read text and produce a brief summary with title, key points, and tone.";
sem summarize.text = "The text to summarize.";

node Entry {
    has title: str;
    has bullets: list[str];
    has tone: str;
    has created_at: int;
}

def:protect add_entry(text: str) -> Entry | None {
    if not text.strip() { return None; }
    result: Brief = summarize(text.strip());
    return root ++> Entry(
        title=result.title,
        bullets=result.bullets,
        tone=result.tone.name.lower(),
        created_at=0
    );
}

walker:pub ListEntries {
    has reports: list[Entry] = [];

    can start with Root entry { visit [-->][?:Entry]; }
    can each with Entry entry { report here; }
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
