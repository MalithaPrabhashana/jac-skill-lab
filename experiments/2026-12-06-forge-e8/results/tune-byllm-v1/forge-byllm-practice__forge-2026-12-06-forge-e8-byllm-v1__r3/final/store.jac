import from jaclang.byllm.lib { Model }

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }

obj Brief {
    has title: str;
    has bullets: list[str];
    has tone: Tone;
}

node Entry {
    has title: str;
    has bullets: list[str];
    has tone: str;
    has created_at: int;
}

glob llm = Model(model_name="gpt-4o-mini");

def analyze_text(text: str) -> Brief by llm(temperature=0.2);
sem analyze_text = "Analyze the pasted text and produce a brief summary.";
sem analyze_text.text = "The text to summarize.";
sem Brief.title = "A short title naming the actual topic, five words or fewer.";
sem Brief.bullets = "Three key points, each a specific detail from the text.";
sem Brief.tone = "One of: POSITIVE (good or hopeful feeling), NEGATIVE (bad or frustrated feeling), or NEUTRAL (purely factual with no clear sentiment).";

def:protect add_entry(text: str) -> Entry | None {
    if not text.strip() { return None; }
    result: Brief = analyze_text(text.strip());
    return root ++> Entry(
        title=result.title,
        bullets=result.bullets,
        tone=result.tone.name.lower(),
        created_at=0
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
